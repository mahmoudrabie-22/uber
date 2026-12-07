import 'package:geolocator/geolocator.dart';
import 'package:uber/features/passenger/home/data/services/location_service.dart';

class LocationServiceRepo {
  final LocationService _locationService;

  LocationServiceRepo({required this._locationService});

  // Get current GPS position
  Future<Position> getCurrentLocation() async {
    return await _locationService.getCurrentLocation();
  }

  // Save actual GPS location
  Future<void> saveCurrentLocation({
    required Position position,
    required String address,
  }) async {
    await _locationService.saveCurrentLocation(
      position: position,
      address: address,
    );
  }

  // Save user-selected location from map
  Future<void> saveSelectedLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    await _locationService.saveSelectedLocation(
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }

  // Get address from coordinates
  Future<String> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    return await _locationService.getAddressFromCoordinates(
      latitude: latitude,
      longitude: longitude,
    );
  }

  // Get both saved locations
  Future<Map<String, dynamic>?> getSavedLocations() async {
    return await _locationService.getSavedLocations();
  }

  // Open location settings
  Future<void> openLocation() async {
    await _locationService.openLocation();
  }

  Future<void> saveMapLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    await _locationService.saveMapLocation(
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }

  Future<List<Map<String, dynamic>>> searchPlaces({
    required String query,
  }) async {
    return _locationService.searchPlaces(query: query);
  }
}
