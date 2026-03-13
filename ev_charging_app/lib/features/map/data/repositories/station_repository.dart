import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/cache_service.dart';
import '../../../../core/services/tflite_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../shared/models/charging_station.dart';

class StationFilter {
  final bool availableOnly;
  final List<ConnectorType> connectorTypes;
  final double? minPowerKw;
  final double? maxPricePerKwh;

  const StationFilter({
    this.availableOnly = false,
    this.connectorTypes = const [],
    this.minPowerKw,
    this.maxPricePerKwh,
  });
}

class StationRepository {
  final Dio _dio;

  StationRepository(this._dio);

  Future<List<ChargingStation>> getNearbyStations({
    required double latitude,
    required double longitude,
    double radiusKm = AppConstants.searchRadiusKm,
  }) async {
    // Return cache if valid
    final cached = cacheService.getStations();
    if (cached != null) {
      AppLogger.info('Returning ${cached.length} stations from cache');
      return _withDistance(cached, latitude, longitude);
    }

    final response = await _dio.get(
      '/stations/nearby',
      queryParameters: {
        'lat': latitude,
        'lng': longitude,
        'radius': radiusKm,
      },
    );
    final List<dynamic> data = response.data['stations'] as List<dynamic>;
    final stations = data
        .map((j) => ChargingStation.fromJson(j as Map<String, dynamic>))
        .toList();

    await cacheService.saveStations(stations);
    return _withDistance(stations, latitude, longitude);
  }

  Future<List<ChargingStation>> searchStations(String query) async {
    final response = await _dio.get(
      '/stations/search',
      queryParameters: {'q': query},
    );
    final List<dynamic> data = response.data['stations'] as List<dynamic>;
    return data
        .map((j) => ChargingStation.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<ChargingStation>> getFilteredStations({
    required double latitude,
    required double longitude,
    required StationFilter filter,
  }) async {
    final all = await getNearbyStations(
        latitude: latitude, longitude: longitude);
    return all.where((s) {
      if (filter.availableOnly && s.availablePorts == 0) return false;
      if (filter.minPowerKw != null && s.powerKw < filter.minPowerKw!) {
        return false;
      }
      if (filter.maxPricePerKwh != null &&
          s.pricePerKwh > filter.maxPricePerKwh!) return false;
      if (filter.connectorTypes.isNotEmpty &&
          !filter.connectorTypes.contains(s.connectorType)) return false;
      return true;
    }).toList();
  }

  Future<ChargingStation> getStationDetail(String stationId) async {
    final response = await _dio.get('/stations/$stationId');
    return ChargingStation.fromJson(
        response.data as Map<String, dynamic>);
  }

  /// Fetch real-time data from API, then enhance with on-device LSTM prediction.
  Future<QueuePrediction> getQueuePrediction(String stationId) async {
    try {
      final response =
          await _dio.get('/stations/$stationId/queue-history');
      final List<dynamic> history = response.data['history'] as List<dynamic>;

      final historyMaps = history
          .map((h) => {
                'available_ports':
                    (h['available_ports'] as num).toDouble(),
                'wait_minutes':
                    (h['wait_minutes'] as num).toDouble(),
                'hour_of_day':
                    (h['hour_of_day'] as num).toDouble(),
                'day_of_week':
                    (h['day_of_week'] as num).toDouble(),
              })
          .toList();

      final predictions =
          tfliteService.predictQueueWaitMinutes(historyMaps);
      return _buildQueuePrediction(stationId, predictions);
    } catch (e) {
      AppLogger.warning(
          'Queue prediction API failed, using fallback: $e');
      return _buildQueuePrediction(
          stationId, List.generate(12, (i) => (i * 2).toDouble()));
    }
  }

  QueuePrediction _buildQueuePrediction(
      String stationId, List<double> predictions) {
    final now = DateTime.now();
    final slots = List.generate(12, (i) {
      return QueueTimeSlot(
        time: now.add(Duration(minutes: i * 5)),
        estimatedWaitMinutes: predictions[i].round(),
        predictedAvailablePorts: max(0, 4 - (predictions[i] / 8).round()),
        confidence: 0.85,
      );
    });
    return QueuePrediction(
      stationId: stationId,
      predictedAt: now,
      slots: slots,
    );
  }

  List<ChargingStation> _withDistance(
      List<ChargingStation> stations, double lat, double lng) {
    return stations.map((s) {
      final d = _haversineKm(lat, lng, s.latitude, s.longitude);
      return s.copyWith(distanceKm: d);
    }).toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_rad(lat1)) * cos(_rad(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _rad(double deg) => deg * pi / 180;
}

final stationRepositoryProvider = Provider<StationRepository>((ref) {
  return StationRepository(ref.read(dioProvider));
});
