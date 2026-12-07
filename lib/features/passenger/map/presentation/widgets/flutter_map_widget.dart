import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class FlutterMapWidget extends StatelessWidget {
  const FlutterMapWidget({
    super.key,
    required this.mapController,
    required this.selectedLocation,
    required this.onMapReady,
    required this.onMapPositionChanged,
  });
  final VoidCallback onMapReady;
  final MapController mapController;
  final LatLng selectedLocation;
  final Function(LatLng) onMapPositionChanged;
  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: selectedLocation,
        initialZoom: 13,
        onMapReady: onMapReady,
        onPositionChanged: (camera, hasGesture) {
          if (hasGesture) {
            onMapPositionChanged(camera.center);
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.mahmoudrabie.uber',
        ),
        RichAttributionWidget(
          attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
        ),
      ],
    );
  }
}
