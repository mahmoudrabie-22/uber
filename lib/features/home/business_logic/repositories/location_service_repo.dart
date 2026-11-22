import 'package:geolocator/geolocator.dart';
import 'package:uber/core/services/location_service.dart';

class LocationServiceRepo {
  final LocationService _locationService;
  LocationServiceRepo({required this._locationService});

  Future<Position> getCurrentLocation() async {
    return await _locationService.getCurrentLocation();
  }

  Future<void> saveUserLocation({
    required Position position,
    required String address,
  }) async {
    return await _locationService.saveUserLocation(
      position: position,
      address: address,
    );
  }

  Future<String> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    return await _locationService.getAddressFromCoordinates(
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<Map<String, dynamic>?> getSavedUserLocation() async {
    return await _locationService.getSavedUserLocation();
  }

  Future<void> openLocation() async {
    await _locationService.openLocation();
  }
}
