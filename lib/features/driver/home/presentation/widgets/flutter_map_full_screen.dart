import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/widgets/app_tile_layer.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_cubit.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_state.dart';
import 'package:uber/features/driver/home/business_logic/models/busy_area.dart';
import 'package:uber/features/driver/home/presentation/widgets/driver_location_marker.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/presentation/widgets/osm_attribution.dart';

/// The driver's map. It follows him when he is free, and frames the trip
/// when he is on one: pickup pin, drop-off pin and the route line.
class FlutterMapFullScreen extends StatefulWidget {
  const FlutterMapFullScreen({
    super.key,
    this.pickup,
    this.destination,
    this.routePoints = const [],
    this.busyAreas = const [],
    this.controller,
    this.showAttribution = true,
  });

  final RidePlace? pickup;
  final RidePlace? destination;
  final List<LatLng> routePoints;
  final List<BusyArea> busyAreas;

  /// Lets the screen move the camera, for the "centre on me" button.
  final MapController? controller;

  final bool showAttribution;

  @override
  State<FlutterMapFullScreen> createState() => _FlutterMapFullScreenState();
}

class _FlutterMapFullScreenState extends State<FlutterMapFullScreen> {
  final MapController _ownController = MapController();

  bool _isReady = false;
  LatLng? _lastCenter;
  bool _hasFramedTrip = false;

  MapController get _controller => widget.controller ?? _ownController;

  bool get _hasTrip => widget.pickup != null || widget.destination != null;

  void _follow(LatLng location) {
    if (!_isReady || _hasTrip) return;
    if (_lastCenter == location) return;

    _lastCenter = location;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isReady) return;

      _controller.move(location, _controller.camera.zoom);
    });
  }

  void _frameTrip() {
    if (!_isReady || _hasFramedTrip) return;

    final points = [
      if (widget.pickup != null) widget.pickup!.toLatLng(),
      if (widget.destination != null) widget.destination!.toLatLng(),
      ...widget.routePoints,
    ];

    if (points.length < 2) return;

    _hasFramedTrip = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isReady) return;

      _controller.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.fromLTRB(40, 140, 40, 320),
        ),
      );
    });
  }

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
  void didUpdateWidget(covariant FlutterMapFullScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.pickup?.address != widget.pickup?.address ||
        oldWidget.destination?.address != widget.destination?.address) {
      _hasFramedTrip = false;
      _frameTrip();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverMapCubit, DriverMapState>(
      builder: (context, state) {
        final position = state.position;

        if (position == null) {
          if (state.status == DriverMapStatus.error) {
            return Center(
              child: AppErrorView(
                message: state.errorMessage ?? 'Location is not available',
                icon: Icons.location_off,
                onRetry: _openSettings,
                retryLabel: 'Open settings',
              ),
            );
          }

          return const Center(child: CircularProgressIndicator());
        }

        final location = LatLng(position.latitude, position.longitude);

        _follow(location);
        _frameTrip();

        return FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: location,
            initialZoom: 16,
            minZoom: 4,
            backgroundColor: AppColors.background,
            onMapReady: () {
              _isReady = true;
              _frameTrip();
            },
          ),
          children: [
            const AppTileLayer(),

            if (widget.busyAreas.isNotEmpty)
              CircleLayer(
                circles: widget.busyAreas
                    .map(
                      (area) => CircleMarker(
                        point: area.center,
                        radius: area.radiusMeters,
                        useRadiusInMeter: true,
                        color: AppColors.warning.withValues(alpha: 0.22),
                        borderColor: AppColors.warning.withValues(alpha: 0.35),
                        borderStrokeWidth: 1,
                      ),
                    )
                    .toList(),
              ),

            if (widget.routePoints.length > 1)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.routePoints,
                    strokeWidth: 5,
                    color: AppColors.accent,
                  ),
                ],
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
                if (widget.pickup != null)
                  Marker(
                    point: widget.pickup!.toLatLng(),
                    width: 22,
                    height: 22,
                    child: const _MapDot(
                      color: AppColors.white,
                      filled: true,
                    ),
                  ),
                if (widget.destination != null)
                  Marker(
                    point: widget.destination!.toLatLng(),
                    width: 22,
                    height: 22,
                    child: const _MapDot(
                      color: AppColors.white,
                      filled: false,
                    ),
                  ),
              ],
            ),

            if (widget.showAttribution) const OsmAttribution(),
          ],
        );
      },
    );
  }
}

class _MapDot extends StatelessWidget {
  const _MapDot({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: filled ? color : AppColors.background,
        shape: filled ? BoxShape.circle : BoxShape.rectangle,
        border: Border.all(color: color, width: 2),
        borderRadius: filled ? null : BorderRadius.circular(3),
      ),
    );
  }
}
