import 'package:latlong2/latlong.dart';

import 'package:uber/features/driver/home/data/services/driver_presence_service.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

class DriverPresenceRepo {
  DriverPresenceRepo({required DriverPresenceService presenceService})
    : _presenceService = presenceService;

  final DriverPresenceService _presenceService;

  Future<Map<String, dynamic>?> getPresence() {
    return _presenceService.getPresence();
  }

  Future<DriverInfo> loadProfile() {
    return _presenceService.loadProfile();
  }

  Future<void> setOnline({required bool isOnline, DriverInfo? driver}) {
    return _presenceService.setOnline(isOnline: isOnline, driver: driver);
  }

  Future<void> updateLocation({required LatLng location, String? address}) {
    return _presenceService.updateLocation(
      location: location,
      address: address,
    );
  }
}
