import 'package:latlong2/latlong.dart';
import 'package:uber/features/passenger/map/data/services/map_service.dart';

class MapRepository {
  MapRepository({required this.mapService});
  final MapService mapService;
  Future<LatLng> getCurrentLocation() async {
    return await mapService.getCurrentLocation();
  }

  Future<String> getAddressFromCoordinates({required LatLng location}) async {
    return await mapService.getAddressFromCoordinates(location: location);
  }
}
