import 'package:latlong2/latlong.dart';

/// The driving route between two points: distance, duration and the
/// polyline the map draws.
class RouteInfo {
  const RouteInfo({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.points,
  });

  final double distanceMeters;
  final double durationSeconds;
  final List<LatLng> points;

  double get distanceKm => distanceMeters / 1000;

  int get durationMinutes => (durationSeconds / 60).ceil();

  bool get hasPath => points.length > 1;
}
