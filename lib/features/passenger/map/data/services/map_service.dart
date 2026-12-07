import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/features/passenger/home/business_logic/repositories/location_service_repo.dart';

class MapService {
  final LocationServiceRepo _locationServiceRepo;

  MapService({required this._locationServiceRepo});

  // Get current GPS location
  Future<LatLng> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission denied forever');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );

    return LatLng(position.latitude, position.longitude);
  }

  // Get address from coordinates
  Future<String> getAddressFromCoordinates({required LatLng location}) async {
    return await _locationServiceRepo.getAddressFromCoordinates(
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }
}
