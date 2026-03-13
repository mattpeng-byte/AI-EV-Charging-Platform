import 'dart:math';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../utils/logger.dart';

/// LSTM-based queue prediction service.
/// Model input:  [1, 12, 4] — 12 time steps × 4 features
///   features: [available_ports, wait_minutes, hour_of_day, day_of_week]
/// Model output: [1, 12] — predicted wait minutes for next 12 × 5-min slots
class TFLiteService {
  static const String _modelPath = 'assets/models/lstm_queue.tflite';
  static const int _timeSteps = 12;
  static const int _features = 4;
  static const int _outputSteps = 12;
  static const int _slotMinutes = 5;

  Interpreter? _interpreter;
  bool _isLoaded = false;

  Future<void> init() async {
    try {
      final options = InterpreterOptions()..threads = 2;
      _interpreter = await Interpreter.fromAsset(_modelPath, options: options);
      _isLoaded = true;
      AppLogger.info('TFLite LSTM model loaded successfully');
    } catch (e) {
      AppLogger.warning('TFLite model not found, using fallback: $e');
      _isLoaded = false;
    }
  }

  /// Predict queue wait times for next 60 minutes (12 × 5-min slots).
  /// [history] — list of last 12 data points, each: {ports, wait, hour, dow}
  List<double> predictQueueWaitMinutes(List<Map<String, double>> history) {
    if (!_isLoaded || _interpreter == null) {
      return _fallbackPrediction(history);
    }
    try {
      return _runInference(history);
    } catch (e) {
      AppLogger.warning('Inference failed, using fallback: $e');
      return _fallbackPrediction(history);
    }
  }

  List<double> _runInference(List<Map<String, double>> history) {
    // Build input tensor [1, 12, 4]
    final input = List.generate(
      1,
      (_) => List.generate(
        _timeSteps,
        (t) {
          final h = t < history.length ? history[t] : history.last;
          return [
            h['available_ports'] ?? 1.0,
            h['wait_minutes'] ?? 0.0,
            h['hour_of_day'] ?? 12.0,
            h['day_of_week'] ?? 1.0,
          ];
        },
      ),
    );

    // Output tensor [1, 12]
    final output = List.generate(1, (_) => List.filled(_outputSteps, 0.0));

    _interpreter!.run(input, output);

    return output[0].map((v) => max(0.0, v)).toList();
  }

  /// Fallback: simple moving-average heuristic when model unavailable.
  List<double> _fallbackPrediction(List<Map<String, double>> history) {
    final recent = history.isNotEmpty ? history : [
      {'wait_minutes': 0.0, 'available_ports': 2.0}
    ];
    final avgWait =
        recent.map((h) => h['wait_minutes'] ?? 0.0).reduce((a, b) => a + b) /
            recent.length;
    final avgPorts =
        recent.map((h) => h['available_ports'] ?? 1.0).reduce((a, b) => a + b) /
            recent.length;

    // Slight decay: queues tend to clear over time if ports available
    return List.generate(_outputSteps, (i) {
      final decay = avgPorts > 0 ? pow(0.92, i).toDouble() : 1.0;
      return max(0.0, avgWait * decay);
    });
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
  }
}

// Singleton provider
final tfliteService = TFLiteService();
