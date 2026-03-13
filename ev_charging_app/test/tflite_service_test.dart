import 'package:flutter_test/flutter_test.dart';
import 'package:ev_charging_app/core/services/tflite_service.dart';

void main() {
  group('TFLiteService fallback prediction', () {
    final service = TFLiteService();

    test('returns 12 predictions', () {
      final history = List.generate(
        12,
        (i) => {
          'available_ports': 2.0,
          'wait_minutes': 10.0,
          'hour_of_day': (8 + i % 12).toDouble(),
          'day_of_week': 1.0,
        },
      );
      final result = service.predictQueueWaitMinutes(history);
      expect(result.length, 12);
    });

    test('all predictions are non-negative', () {
      final history = [
        {'available_ports': 0.0, 'wait_minutes': 30.0,
         'hour_of_day': 18.0, 'day_of_week': 5.0},
      ];
      final result = service.predictQueueWaitMinutes(history);
      for (final v in result) {
        expect(v, greaterThanOrEqualTo(0.0));
      }
    });

    test('zero wait when ports available', () {
      final history = List.generate(
        5,
        (_) => {
          'available_ports': 4.0,
          'wait_minutes': 0.0,
          'hour_of_day': 10.0,
          'day_of_week': 2.0,
        },
      );
      final result = service.predictQueueWaitMinutes(history);
      expect(result.first, closeTo(0.0, 1.0));
    });
  });
}
