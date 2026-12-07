
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:uber/features/passenger/map/business_logic/repos/map_repository.dart';

import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  final MapRepository _mapRepository;

  MapCubit({required MapRepository mapRepository})
      : _mapRepository = mapRepository,
        super(const MapState());

  // Prevent outdated address requests
  int _addressRequestId = 0;

  // Get current GPS location
  Future<LatLng?> getCurrentLocation() async {
    emit(state.copyWith(
      locationStatus: MapStatus.loading,
      errorMessage: null,
    ));

    try {
      final location = await _mapRepository.getCurrentLocation();

      emit(state.copyWith(
        locationStatus: MapStatus.success,
        currentLocation: location,
        selectedLocation: location,
        errorMessage: null,
      ));

      return location;
    } catch (e) {
      emit(state.copyWith(
        locationStatus: MapStatus.failure,
        errorMessage: e.toString(),
      ));

      return null;
    }
  }

  // Get address from coordinates
  Future<String?> getAddressFromCoordinates({
    required LatLng location,
  }) async {
    final requestId = ++_addressRequestId;

    emit(state.copyWith(
      addressStatus: MapStatus.loading,
      errorMessage: null,
    ));

    try {
      final address = await _mapRepository.getAddressFromCoordinates(
        location: location,
      );

      // Ignore outdated requests
      if (requestId != _addressRequestId) {
        return null;
      }

      emit(state.copyWith(
        addressStatus: MapStatus.success,
        selectedLocation: location,
        selectedAddress: address,
        errorMessage: null,
      ));

      return address;
    } catch (e) {
      // Ignore outdated requests
      if (requestId != _addressRequestId) {
        return null;
      }

      emit(state.copyWith(
        addressStatus: MapStatus.failure,
        errorMessage: e.toString(),
      ));

      return null;
    }
  }

  // Update selected location when map moves
  void updateSelectedLocation(LatLng location) {
    // Invalidate previous address requests
    _addressRequestId++;

    emit(state.copyWith(
      selectedLocation: location,
      addressStatus: MapStatus.initial,
      errorMessage: null,
    ));
  }
}
