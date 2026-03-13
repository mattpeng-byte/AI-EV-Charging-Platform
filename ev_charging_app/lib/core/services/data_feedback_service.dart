import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../utils/logger.dart';

/// Anonymously uploads user telemetry to the backend data flywheel.
/// Data is aggregated/anonymized — no PII transmitted.
/// Backend uses this to retrain LSTM models and improve predictions.
class DataFeedbackService {
  final Dio _dio;

  DataFeedbackService(this._dio);

  /// Upload location + SOC snapshot (anonymous).
  Future<void> uploadLocationSnapshot({
    required double latitude,
    required double longitude,
    required int currentSoc,
    required int? nearestStationWaitMin,
  }) async {
    try {
      await _dio.post(
        '${AppConstants.baseUrl}/feedback/location',
        data: {
          'lat': _truncate(latitude),
          'lng': _truncate(longitude),
          'soc': currentSoc,
          'wait_min': nearestStationWaitMin,
          'ts': DateTime.now().toUtc().toIso8601String(),
        },
      );
    } catch (e) {
      // Non-critical — silently fail
      AppLogger.warning('Feedback upload failed: $e');
    }
  }

  /// Upload completed charging session metrics.
  Future<void> uploadSessionMetrics({
    required String stationId,
    required int startSoc,
    required int endSoc,
    required double energyKwh,
    required int durationMinutes,
    required double costNtd,
  }) async {
    try {
      await _dio.post(
        '${AppConstants.baseUrl}/feedback/session',
        data: {
          'station_id': stationId,
          'start_soc': startSoc,
          'end_soc': endSoc,
          'energy_kwh': energyKwh,
          'duration_minutes': durationMinutes,
          'cost_ntd': costNtd,
          'ts': DateTime.now().toUtc().toIso8601String(),
        },
      );
    } catch (e) {
      AppLogger.warning('Session feedback upload failed: $e');
    }
  }

  /// Upload ad interaction (view/click) for CTR optimization.
  Future<void> uploadAdInteraction({
    required String adId,
    required String stationId,
    required bool clicked,
    required int chargingMinutesAtTrigger,
  }) async {
    try {
      await _dio.post(
        '${AppConstants.baseUrl}/feedback/ad',
        data: {
          'ad_id': adId,
          'station_id': stationId,
          'clicked': clicked,
          'charging_minutes': chargingMinutesAtTrigger,
          'ts': DateTime.now().toUtc().toIso8601String(),
        },
      );
    } catch (e) {
      AppLogger.warning('Ad feedback upload failed: $e');
    }
  }

  /// Truncate coordinates to 2 decimal places (~1km precision) for anonymity.
  double _truncate(double coord) =>
      (coord * 100).round() / 100;
}
