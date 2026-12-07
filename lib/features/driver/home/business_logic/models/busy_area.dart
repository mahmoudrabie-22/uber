import 'package:latlong2/latlong.dart';

import 'package:uber/features/ride/data/models/ride_model.dart';

/// An area with open trip requests, built from the requests themselves.
///
/// The app has no supply data, so this says how many passengers are
/// waiting in an area rather than claiming a demand multiplier.
class BusyArea {
  const BusyArea({
    required this.name,
    required this.openRequests,
    required this.center,
    required this.radiusMeters,
  });

  final String name;
  final int openRequests;
  final LatLng center;
  final double radiusMeters;

  String get requestsLabel =>
      openRequests == 1 ? '1 open request' : '$openRequests open requests';

  /// Groups the open requests by the area in their pickup address.
  static List<BusyArea> fromRides(List<RideModel> rides) {
    final groups = <String, List<RideModel>>{};

    for (final ride in rides) {
      if (ride.status != RideStatus.requested) continue;

      final name = areaName(ride.pickup.address);

      groups.putIfAbsent(name, () => []).add(ride);
    }

    final areas = groups.entries.map((entry) {
      final group = entry.value;

      var lat = 0.0;
      var lon = 0.0;

      for (final ride in group) {
        lat += ride.pickup.latitude;
        lon += ride.pickup.longitude;
      }

      return BusyArea(
        name: entry.key,
        openRequests: group.length,
        center: LatLng(lat / group.length, lon / group.length),
        radiusMeters: (400 + group.length * 120).clamp(400, 1400).toDouble(),
      );
    }).toList();

    areas.sort((a, b) => b.openRequests.compareTo(a.openRequests));

    return areas;
  }

  /// "Salah Salem St, Nasr City" becomes "Nasr City".
  static String areaName(String address) {
    final parts = address
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'Nearby';
    if (parts.length == 1) return parts.first;

    return parts.last;
  }
}
