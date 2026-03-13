import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/charging_station.dart';
import '../providers/map_provider.dart';
import '../widgets/station_bottom_sheet.dart';
import '../widgets/filter_bar.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;
  ChargingStation? _selectedStation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mapProvider.notifier).init();
    });
  }

  void _onStationTapped(ChargingStation station) {
    setState(() => _selectedStation = station);
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(station.latitude, station.longitude),
        16,
      ),
    );
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StationBottomSheet(
        station: station,
        onNavigate: () => _navigateTo(station),
        onDetails: () {
          Navigator.pop(context);
          context.push('/charging/${station.id}');
        },
      ),
    );
  }

  void _navigateTo(ChargingStation station) {
    // Launch Google Maps navigation
    ref.read(mapProvider.notifier).navigateTo(station);
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapProvider);

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(
                mapState.userLocation?.latitude ??
                    AppConstants.defaultLatitude,
                mapState.userLocation?.longitude ??
                    AppConstants.defaultLongitude,
              ),
              zoom: AppConstants.defaultZoom,
            ),
            onMapCreated: (c) => _mapController = c,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            markers: mapState.stations.map((station) {
              return Marker(
                markerId: MarkerId(station.id),
                position: LatLng(station.latitude, station.longitude),
                icon: _getMarkerIcon(station.status),
                onTap: () => _onStationTapped(station),
                infoWindow: InfoWindow(
                  title: station.name,
                  snippet:
                      '${station.availablePorts}/${station.totalPorts} 可用',
                ),
              );
            }).toSet(),
          ),

          // Top search bar
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _SearchBar(
                    onSearch: (query) =>
                        ref.read(mapProvider.notifier).search(query),
                  ),
                ),
                FilterBar(
                  onFilterChanged: (filter) =>
                      ref.read(mapProvider.notifier).applyFilter(filter),
                ),
              ],
            ),
          ),

          // My location FAB
          Positioned(
            right: 16,
            bottom: 120,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () =>
                  ref.read(mapProvider.notifier).centerOnUser(_mapController),
              child: const Icon(Icons.my_location, color: Colors.black87),
            ),
          ),

          // Loading overlay
          if (mapState.isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }

  BitmapDescriptor _getMarkerIcon(StationStatus status) {
    switch (status) {
      case StationStatus.available:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case StationStatus.busy:
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange);
      case StationStatus.offline:
      case StationStatus.maintenance:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onSearch;

  const _SearchBar({required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        onChanged: onSearch,
        decoration: const InputDecoration(
          hintText: '搜尋充電站、地址...',
          prefixIcon: Icon(Icons.search),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
