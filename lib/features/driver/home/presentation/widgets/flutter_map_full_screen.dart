import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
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

  /// Keeps the driver marker on screen: the camera moves with the driver
  /// instead of letting the marker walk off the edge.
  void _follow(LatLng location) {
    if (!_isReady) return;

    if (_lastCenter == location) return;

    _lastCenter = location;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isReady) return;

      _mapController.move(location, _mapController.camera.zoom);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverMapCubit, DriverMapState>(
      builder: (context, state) {
        final position = state.position;

        if (position == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final location = LatLng(position.latitude, position.longitude);

        _follow(location);

        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: location,
            initialZoom: 16,
            onMapReady: () {
              _isReady = true;
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.mahmoudrabie.uber',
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
}
