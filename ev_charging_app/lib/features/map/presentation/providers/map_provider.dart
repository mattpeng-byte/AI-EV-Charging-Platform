import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../shared/models/charging_station.dart';
import '../../data/repositories/station_repository.dart';

class MapState {
  final List<ChargingStation> stations;
  final Position? userLocation;
  final bool isLoading;
  final String? error;

  const MapState({
    this.stations = const [],
    this.userLocation,
    this.isLoading = false,
    this.error,
  });

  MapState copyWith({
    List<ChargingStation>? stations,
    Position? userLocation,
    bool? isLoading,
    String? error,
  }) {
    return MapState(
      stations: stations ?? this.stations,
      userLocation: userLocation ?? this.userLocation,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MapNotifier extends StateNotifier<MapState> {
  final StationRepository _repository;

  MapNotifier(this._repository) : super(const MapState());

  Future<void> init() async {
    state = state.copyWith(isLoading: true);
    try {
      final position = await _getCurrentLocation();
      final stations = await _repository.getNearbyStations(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      state = state.copyWith(
        userLocation: position,
        stations: stations,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('請開啟定位服務');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('定位權限被拒絕');
      }
    }
    return await Geolocator.getCurrentPosition();
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      await init();
      return;
    }
    state = state.copyWith(isLoading: true);
    final results = await _repository.searchStations(query);
    state = state.copyWith(stations: results, isLoading: false);
  }

  void applyFilter(StationFilter filter) async {
    state = state.copyWith(isLoading: true);
    final filtered = await _repository.getFilteredStations(
      latitude: state.userLocation?.latitude ?? 25.0330,
      longitude: state.userLocation?.longitude ?? 121.5654,
      filter: filter,
    );
    state = state.copyWith(stations: filtered, isLoading: false);
  }

  Future<void> centerOnUser(GoogleMapController? controller) async {
    final pos = await _getCurrentLocation();
    controller?.animateCamera(
      CameraUpdate.newLatLng(LatLng(pos.latitude, pos.longitude)),
    );
  }

  Future<void> navigateTo(ChargingStation station) async {
    final uri = Uri.parse(
      'google.navigation:q=${station.latitude},${station.longitude}&mode=d',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

final mapProvider = StateNotifierProvider<MapNotifier, MapState>((ref) {
  return MapNotifier(ref.read(stationRepositoryProvider));
});
