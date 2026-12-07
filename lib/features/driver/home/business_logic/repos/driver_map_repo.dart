import 'package:geolocator/geolocator.dart';
import 'package:uber/features/driver/home/data/driver_map_service.dart';

class DriverMapRepo {
  DriverMapRepo({required this._driverMapService});
  final DriverMapService _driverMapService;
  Future<bool> checkAndRequestPermission() async {
    return await _driverMapService.checkAndRequestPermission();
  }

  Future<Position?> getCurrentPosition() async {
    return await _driverMapService.getCurrentPosition();
  }

  Stream<Position> getPositionStream() {
    return _driverMapService.getPositionStream();
  }

  Future<bool> isLocationEnabled() {
    return _driverMapService.isLocationEnabled();
  }
}
