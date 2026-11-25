import 'package:uber/features/map/data/models/map_location_model.dart';

class UserLocationModel {
  final MapLocationModel currentLocation;
  final MapLocationModel? otherLocation;

  const UserLocationModel({
    required this.currentLocation,
    this.otherLocation,
  });
}