import 'package:latlong2/latlong.dart';

/// A point on the map that a ride starts from or ends at.
///
/// Stored in Firestore as a plain map so it stays readable from both
/// the passenger and the driver side.
class RidePlace {
  const RidePlace({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  final double latitude;
  final double longitude;
  final String address;

  LatLng toLatLng() => LatLng(latitude, longitude);

  Map<String, dynamic> toMap() => {
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
  };

  factory RidePlace.fromMap(Map<String, dynamic> map) {
    return RidePlace(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      address: map['address'] as String? ?? '',
    );
  }

  /// Tolerant parser for data coming from Firestore or a route argument.
  /// Returns null when the map does not carry usable coordinates.
  static RidePlace? tryParse(Object? value) {
    if (value is! Map) return null;

    final latitude = value['latitude'];
    final longitude = value['longitude'];

    if (latitude is! num || longitude is! num) return null;

    return RidePlace(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      address: value['address'] as String? ?? '',
    );
  }

  @override
  String toString() => address;
}
