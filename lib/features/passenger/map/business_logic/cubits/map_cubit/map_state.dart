import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum MapStatus { initial, loading, success, failure }

class MapState extends Equatable {
  final MapStatus locationStatus;
  final MapStatus addressStatus;

  final LatLng? currentLocation;
  final LatLng? selectedLocation;

  final String? selectedAddress;
  final String? errorMessage;

  const MapState({
    this.locationStatus = MapStatus.initial,
    this.addressStatus = MapStatus.initial,
    this.currentLocation,
    this.selectedLocation,
    this.selectedAddress,
    this.errorMessage,
  });

  MapState copyWith({
    MapStatus? locationStatus,
    MapStatus? addressStatus,
    LatLng? currentLocation,
    LatLng? selectedLocation,
    String? selectedAddress,
    String? errorMessage,
  }) {
    return MapState(
      locationStatus: locationStatus ?? this.locationStatus,
      addressStatus: addressStatus ?? this.addressStatus,
      currentLocation: currentLocation ?? this.currentLocation,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    locationStatus,
    addressStatus,
    currentLocation,
    selectedLocation,
    selectedAddress,
    errorMessage,
  ];
}
