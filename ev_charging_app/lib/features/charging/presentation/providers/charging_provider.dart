import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/charging_station.dart';
import '../../../../shared/models/charging_session.dart';
import '../../../map/data/repositories/station_repository.dart';
import '../../data/models/ad_model.dart';

class ChargingState {
  final ChargingStation? station;
  final QueuePrediction? queuePrediction;
  final ChargingEstimate? estimate;
  final ChargingSession? activeSession;
  final AdModel? ad;
  final bool isLoading;
  final String? error;

  const ChargingState({
    this.station,
    this.queuePrediction,
    this.estimate,
    this.activeSession,
    this.ad,
    this.isLoading = false,
    this.error,
  });

  ChargingState copyWith({
    ChargingStation? station,
    QueuePrediction? queuePrediction,
    ChargingEstimate? estimate,
    ChargingSession? activeSession,
    AdModel? ad,
    bool? isLoading,
    String? error,
  }) {
    return ChargingState(
      station: station ?? this.station,
      queuePrediction: queuePrediction ?? this.queuePrediction,
      estimate: estimate ?? this.estimate,
      activeSession: activeSession ?? this.activeSession,
      ad: ad ?? this.ad,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChargingNotifier extends StateNotifier<ChargingState> {
  final StationRepository _stationRepo;

  ChargingNotifier(this._stationRepo) : super(const ChargingState());

  Future<void> loadStation(String stationId) async {
    state = state.copyWith(isLoading: true);
    try {
      final station = await _stationRepo.getStationDetail(stationId);
      final prediction = await _stationRepo.getQueuePrediction(stationId);
      state = state.copyWith(
        station: station,
        queuePrediction: prediction,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> calculateEstimate({
    required String stationId,
    required int currentSoc,
    required int targetSoc,
  }) async {
    final station = state.station;
    if (station == null) return;

    // Calculate locally: estimate = (targetSoc - currentSoc) / 100 * batteryKwh / powerKw * 60 min
    // For demo, use station power and assume 60kWh battery
    const batteryKwh = 60.0;
    final energyNeeded =
        (targetSoc - currentSoc) / 100.0 * batteryKwh;
    final chargingEfficiency = 0.92;
    final minutes =
        (energyNeeded / (station.powerKw * chargingEfficiency) * 60).round();
    final cost = energyNeeded * station.pricePerKwh;

    final estimate = ChargingEstimate(
      estimatedMinutes: minutes,
      estimatedCostNtd: cost,
      estimatedEnergyKwh: energyNeeded,
      startSoc: currentSoc,
      targetSoc: targetSoc,
      stationPowerKw: station.powerKw,
    );

    // Trigger ad if charging > 30 minutes
    AdModel? ad;
    if (minutes >= 30) {
      ad = AdModel(
        id: 'ad_001',
        title: '充電時間充裕！附近美食推薦',
        description: '步行5分鐘 - 麥當勞 85折優惠，出示App享折扣',
        imageUrl: '',
        actionUrl: 'https://mcdonalds.com.tw',
        expiresAt: DateTime.now().add(Duration(minutes: minutes)),
      );
    }

    state = state.copyWith(estimate: estimate, ad: ad);
  }
}

final chargingProvider =
    StateNotifierProvider<ChargingNotifier, ChargingState>((ref) {
  return ChargingNotifier(ref.read(stationRepositoryProvider));
});
