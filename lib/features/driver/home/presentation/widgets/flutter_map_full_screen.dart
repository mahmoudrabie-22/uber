import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_cubit.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_state.dart';
import 'package:uber/features/driver/home/presentation/widgets/driver_location_marker.dart';
import 'package:uber/features/ride/presentation/widgets/osm_attribution.dart';

class FlutterMapFullScreen extends StatefulWidget {
  const FlutterMapFullScreen({super.key});

  @override
  State<FlutterMapFullScreen> createState() => _FlutterMapFullScreenState();
}

class _FlutterMapFullScreenState extends State<FlutterMapFullScreen> {
  final MapController _mapController = MapController();

  bool _isReady = false;
  LatLng? _lastCenter;

  // Keeps the driver marker on screen: the camera moves with the driver.
  void _follow(LatLng location) {
    if (!_isReady) return;
    if (_lastCenter == location) return;

    _lastCenter = location;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isReady) return;
      _mapController.move(location, _mapController.camera.zoom);
    });
  }

  // Opens the location switch or the app permission page, then retries.
  Future<void> _openSettings() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }

    if (!mounted) return;

    context.read<DriverMapCubit>().startTracking();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverMapCubit, DriverMapState>(
      builder: (context, state) {
        final position = state.position;

        if (position == null) {
          if (state.status == DriverMapStatus.error) {
            return _blocked(context, state.errorMessage);
          }
          return const Center(child: CircularProgressIndicator());
        }

        final location = LatLng(position.latitude, position.longitude);

        _follow(location);

        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: location,
            initialZoom: 16,
            onMapReady: () => _isReady = true,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.uber',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: location,
                  width: 50,
                  height: 50,
                  child: DriverLocationMarker(
                    heading: state.heading,
                    size: 45,
                  ),
                ),
              ],
            ),
            const OsmAttribution(),
          ],
        );
      },
    );
  }

  Widget _blocked(BuildContext context, String? message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_off, color: Colors.white70, size: 56),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              message ?? 'Location is not available',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _openSettings,
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }
}