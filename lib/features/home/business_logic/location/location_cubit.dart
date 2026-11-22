import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uber/features/home/business_logic/repositories/location_service_repo.dart';

import 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  final LocationServiceRepo _locationServiceRepo;

  LocationCubit({required this._locationServiceRepo})
    : super(const LocationState());

  // Initialize saved address and GPS status.
  Future<void> initializeLocation() async {
    try {
      final results = await Future.wait([
        _locationServiceRepo.getSavedUserLocation(),
        Geolocator.isLocationServiceEnabled(),
      ]);

      final savedLocation = results[0] as Map<String, dynamic>?;
      final isEnabled = results[1] as bool;

      final savedAddress = savedLocation?['address'] as String?;

      final hasSavedAddress = savedAddress != null && savedAddress.isNotEmpty;

      emit(
        state.copyWith(
          status: hasSavedAddress
              ? LocationStatus.success
              : LocationStatus.initial,
          address: savedAddress,
          clearAddress: !hasSavedAddress,
          isEnabledLocation: isEnabled,
          isLocationStatusKnown: true,
          clearError: true,
        ),
      );

      // Automatically update location if saved address exists
      // and GPS is enabled.
      if (hasSavedAddress && isEnabled) {
        await getCurrentLocation();
      }
    } catch (e, stackTrace) {
      debugPrint('INITIALIZE LOCATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Check GPS status without losing saved address.
  Future<void> isEnableLocation() async {
    try {
      final wasEnabled = state.isEnabledLocation;
      final wasKnown = state.isLocationStatusKnown;

      final enabled = await Geolocator.isLocationServiceEnabled();

      emit(
        state.copyWith(isEnabledLocation: enabled, isLocationStatusKnown: true),
      );

      // GPS changed from OFF to ON.
      if (enabled && wasKnown && !wasEnabled) {
        await getCurrentLocation();
      }
    } catch (e) {
      emit(
        state.copyWith(isEnabledLocation: false, isLocationStatusKnown: true),
      );
    }
  }

  // Get current location and save it.
  Future<void> getCurrentLocation() async {
    emit(state.copyWith(status: LocationStatus.loading, clearError: true));

    try {
      final position = await _locationServiceRepo.getCurrentLocation();

      final newAddress = await _locationServiceRepo.getAddressFromCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      await _locationServiceRepo.saveUserLocation(
        position: position,
        address: newAddress,
      );

      emit(
        state.copyWith(
          status: LocationStatus.success,
          address: newAddress,
          clearError: true,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('LOCATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Open device location settings.
  Future<void> openLocation() async {
    try {
      await _locationServiceRepo.openLocation();
    } catch (e) {
      debugPrint('OPEN LOCATION ERROR: $e');
    }
  }

  Future<void> handleLocationAction() async {
  await isEnableLocation();

  if (state.isEnabledLocation) {
    await getCurrentLocation();
  } else {
    await openLocation();
  }
}
}
