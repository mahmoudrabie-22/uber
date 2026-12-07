import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/presentation/widgets/osm_attribution.dart';

/// Map used on the ride screen: pickup pin, destination pin and the route
/// polyline, fitted to whatever it has to show.
class RideMap extends StatefulWidget {
  const RideMap({
    super.key,
    this.pickup,
    this.destination,
    this.routePoints = const [],
  });

  final RidePlace? pickup;
  final RidePlace? destination;
  final List<LatLng> routePoints;

  @override
  State<RideMap> createState() => _RideMapState();
}

class _RideMapState extends State<RideMap> {
  final MapController _mapController = MapController();

  bool _isReady = false;

  // Cairo, used only before a location arrives.
  static const LatLng _fallbackCenter = LatLng(30.0444, 31.2357);

  List<LatLng> get _allPoints => [
    if (widget.pickup != null) widget.pickup!.toLatLng(),
    if (widget.destination != null) widget.destination!.toLatLng(),
    ...widget.routePoints,
  ];

  void _fitToPoints() {
    if (!_isReady) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isReady) return;

      final points = _allPoints;

      if (points.isEmpty) return;

      if (points.length == 1) {
        _mapController.move(points.first, 15);
        return;
      }

      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.all(60),
        ),
      );
    });
  }

  @override
  void didUpdateWidget(covariant RideMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    final destinationChanged =
        oldWidget.destination?.address != widget.destination?.address;
    final routeChanged =
        oldWidget.routePoints.length != widget.routePoints.length;

    if (destinationChanged || routeChanged) {
      _fitToPoints();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pickup = widget.pickup?.toLatLng();

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: pickup ?? _fallbackCenter,
        initialZoom: 14,
        onMapReady: () {
          _isReady = true;
          _fitToPoints();
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.mahmoudrabie.uber',
        ),

        if (widget.routePoints.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: widget.routePoints,
                strokeWidth: 5,
                color: Colors.black,
              ),
            ],
          ),

        MarkerLayer(
          markers: [
            if (pickup != null)
              Marker(
                point: pickup,
                width: 40,
                height: 40,
                child: const _MapPin(color: Colors.blueAccent),
              ),
            if (widget.destination != null)
              Marker(
                point: widget.destination!.toLatLng(),
                width: 40,
                height: 40,
                child: const _MapPin(color: Colors.redAccent),
              ),
          ],
        ),

        const OsmAttribution(),
      ],
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.location_on, color: color, size: 36);
  }
}
