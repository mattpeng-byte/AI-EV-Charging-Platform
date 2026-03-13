import 'package:flutter_test/flutter_test.dart';
import 'package:ev_charging_app/shared/models/charging_station.dart';
import 'package:ev_charging_app/shared/models/charging_session.dart';

void main() {
  group('ChargingStation', () {
    test('fromJson / toJson round-trip', () {
      final json = {
        'id': 'st_001',
        'name': '台電北門充電站',
        'operator': '台灣電力',
        'latitude': 25.0330,
        'longitude': 121.5654,
        'address': '台北市中正區北門',
        'total_ports': 4,
        'available_ports': 2,
        'status': 'available',
        'power_kw': 22.0,
        'price_per_kwh': 3.5,
        'connector_type': 'ccs2',
        'estimated_wait_minutes': 10,
      };

      final station = ChargingStation.fromJson(json);
      expect(station.id, 'st_001');
      expect(station.name, '台電北門充電站');
      expect(station.availablePorts, 2);
      expect(station.status, StationStatus.available);
      expect(station.connectorType, ConnectorType.ccs2);

      final roundTrip = ChargingStation.fromJson(station.toJson());
      expect(roundTrip.id, station.id);
      expect(roundTrip.powerKw, station.powerKw);
    });

    test('copyWith preserves unchanged fields', () {
      final s = ChargingStation(
        id: 'st_001',
        name: '充電站',
        operator: '業者',
        latitude: 25.0,
        longitude: 121.5,
        address: '台北市',
        totalPorts: 4,
        availablePorts: 2,
        status: StationStatus.available,
        powerKw: 22.0,
        pricePerKwh: 3.5,
        connectorType: ConnectorType.ccs2,
      );

      final updated = s.copyWith(availablePorts: 0, status: StationStatus.busy);
      expect(updated.id, s.id);
      expect(updated.availablePorts, 0);
      expect(updated.status, StationStatus.busy);
      expect(updated.powerKw, s.powerKw);
    });
  });

  group('ChargingEstimate', () {
    test('calculates correctly from JSON', () {
      final json = {
        'estimated_minutes': 45,
        'estimated_cost_ntd': 94.5,
        'estimated_energy_kwh': 27.0,
        'start_soc': 20,
        'target_soc': 80,
        'station_power_kw': 22.0,
      };
      final e = ChargingEstimate.fromJson(json);
      expect(e.estimatedMinutes, 45);
      expect(e.estimatedCostNtd, 94.5);
      expect(e.startSoc, 20);
    });
  });

  group('QueuePrediction', () {
    test('fromJson parses slots', () {
      final now = DateTime.now().toIso8601String();
      final json = {
        'station_id': 'st_001',
        'predicted_at': now,
        'slots': List.generate(12, (i) => {
          'time': DateTime.now()
              .add(Duration(minutes: i * 5))
              .toIso8601String(),
          'estimated_wait_minutes': i * 2,
          'predicted_available_ports': 4 - (i ~/ 4),
          'confidence': 0.85,
        }),
      };

      final pred = QueuePrediction.fromJson(json);
      expect(pred.stationId, 'st_001');
      expect(pred.slots.length, 12);
      expect(pred.slots[0].estimatedWaitMinutes, 0);
      expect(pred.slots[2].estimatedWaitMinutes, 4);
    });
  });
}
