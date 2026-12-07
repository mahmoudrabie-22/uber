import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uber/features/passenger/home/business_logic/repositories/location_service_repo.dart';

import 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  final LocationServiceRepo _locationServiceRepo;

  LocationCubit({required this._locationServiceRepo})
    : super(const LocationState());

  // Initialize locations from Firebase
  int _searchRequestId = 0;

  Future<void> initializeLocation() async {
    try {
      final results = await Future.wait([
        _locationServiceRepo.getSavedLocations(),
        Geolocator.isLocationServiceEnabled(),
      ]);

      final savedData = results[0] as Map<String, dynamic>?;
      final isEnabled = results[1] as bool;

      // Actual GPS location
      final currentLocation =
          savedData?['currentLocation'] as Map<String, dynamic>?;

      // Currently selected location
      final selectedLocation =
          savedData?['selectedLocation'] as Map<String, dynamic>?;

      // Last location selected from the map
      final lastMapLocation =
          savedData?['lastMapLocation'] as Map<String, dynamic>?;

      // Support old saved location data
      final legacyLocation = savedData?['location'] as Map<String, dynamic>?;

      final currentAddress = currentLocation?['address'] as String?;

      final selectedAddress =
          selectedLocation?['address'] as String? ??
          legacyLocation?['address'] as String? ??
          currentAddress;

      final lastMapAddress = lastMapLocation?['address'] as String?;

      final lastMapLatitude = (lastMapLocation?['latitude'] as num?)
          ?.toDouble();

      final lastMapLongitude = (lastMapLocation?['longitude'] as num?)
          ?.toDouble();

      // Coordinates are needed to request a ride, not only the address.
      final selectedSource = selectedLocation ?? legacyLocation;

      final currentLatitude = (currentLocation?['latitude'] as num?)
          ?.toDouble();
      final currentLongitude = (currentLocation?['longitude'] as num?)
          ?.toDouble();

      final selectedLatitude = (selectedSource?['latitude'] as num?)
          ?.toDouble();
      final selectedLongitude = (selectedSource?['longitude'] as num?)
          ?.toDouble();

      emit(
        state.copyWith(
          status: selectedAddress != null
              ? LocationStatus.success
              : LocationStatus.initial,

          currentAddress: currentAddress,
          currentLatitude: currentLatitude,
          currentLongitude: currentLongitude,
          clearCurrentAddress: currentAddress == null,

          selectedAddress: selectedAddress,
          selectedLatitude: selectedLatitude,
          selectedLongitude: selectedLongitude,
          clearSelectedAddress: selectedAddress == null,

          lastMapAddress: lastMapAddress,
          lastMapLatitude: lastMapLatitude,
          lastMapLongitude: lastMapLongitude,

          isEnabledLocation: isEnabled,
          isLocationStatusKnown: true,
          clearError: true,
        ),
      );

      // If there is no selected location, use GPS as default.
      if (selectedAddress == null && isEnabled) {
        await useCurrentLocation();
      } else if (currentAddress == null && isEnabled) {
        // Update GPS address without changing selected location.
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

  // Refresh both locations from Firebase
  Future<void> refreshSavedLocation() async {
    try {
      final savedData = await _locationServiceRepo.getSavedLocations();

      final currentLocation =
          savedData?['currentLocation'] as Map<String, dynamic>?;

      final selectedLocation =
          savedData?['selectedLocation'] as Map<String, dynamic>?;

      final legacyLocation = savedData?['location'] as Map<String, dynamic>?;

      final currentAddress = currentLocation?['address'] as String?;

      final selectedAddress =
          selectedLocation?['address'] as String? ??
          legacyLocation?['address'] as String? ??
          currentAddress;

      final selectedSource = selectedLocation ?? legacyLocation;

      emit(
        state.copyWith(
          status: selectedAddress != null
              ? LocationStatus.success
              : LocationStatus.initial,
          currentAddress: currentAddress,
          currentLatitude: (currentLocation?['latitude'] as num?)?.toDouble(),
          currentLongitude: (currentLocation?['longitude'] as num?)?.toDouble(),
          clearCurrentAddress: currentAddress == null,
          selectedAddress: selectedAddress,
          selectedLatitude: (selectedSource?['latitude'] as num?)?.toDouble(),
          selectedLongitude: (selectedSource?['longitude'] as num?)?.toDouble(),
          clearSelectedAddress: selectedAddress == null,
          clearError: true,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('REFRESH LOCATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Check GPS status without changing selected location.
  Future<void> isEnableLocation() async {
    try {
      final wasEnabled = state.isEnabledLocation;
      final wasKnown = state.isLocationStatusKnown;

      final enabled = await Geolocator.isLocationServiceEnabled();

      emit(
        state.copyWith(isEnabledLocation: enabled, isLocationStatusKnown: true),
      );

      // GPS changed from OFF to ON.
      // Update current location only.
      if (enabled && wasKnown && !wasEnabled) {
        await getCurrentLocation();
      }
    } catch (e) {
      debugPrint('CHECK GPS ERROR: $e');

      emit(
        state.copyWith(isEnabledLocation: false, isLocationStatusKnown: true),
      );
    }
  }

  // User explicitly chooses Current Location.
  // Update both currentLocation and selectedLocation.
  Future<void> useCurrentLocation() async {
    await _updateCurrentLocation(selectAsSelected: true);
  }

  // Get and save GPS location.
  // By default, it does not change the selected location.
  Future<void> getCurrentLocation() async {
    await _updateCurrentLocation(selectAsSelected: false);
  }

  Future<void> _updateCurrentLocation({required bool selectAsSelected}) async {
    emit(state.copyWith(status: LocationStatus.loading, clearError: true));

    try {
      final position = await _locationServiceRepo.getCurrentLocation();

      final newAddress = await _locationServiceRepo.getAddressFromCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      // Always save actual GPS location.
      await _locationServiceRepo.saveCurrentLocation(
        position: position,
        address: newAddress,
      );

      if (selectAsSelected) {
        // Save GPS location as the selected location too.
        await _locationServiceRepo.saveSelectedLocation(
          latitude: position.latitude,
          longitude: position.longitude,
          address: newAddress,
        );
      }

      emit(
        state.copyWith(
          status: LocationStatus.success,
          currentAddress: newAddress,
          currentLatitude: position.latitude,
          currentLongitude: position.longitude,
          selectedAddress: selectAsSelected
              ? newAddress
              : state.selectedAddress,
          selectedLatitude: selectAsSelected
              ? position.latitude
              : state.selectedLatitude,
          selectedLongitude: selectAsSelected
              ? position.longitude
              : state.selectedLongitude,
          clearError: true,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('GET CURRENT LOCATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Save location selected from the map.
  // This must never update currentLocation.
  Future<void> saveSelectedLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    emit(state.copyWith(status: LocationStatus.loading, clearError: true));

    try {
      await _locationServiceRepo.saveSelectedLocation(
        latitude: latitude,
        longitude: longitude,
        address: address,
      );

      emit(
        state.copyWith(
          status: LocationStatus.success,
          selectedAddress: address,
          selectedLatitude: latitude,
          selectedLongitude: longitude,
          clearError: true,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('SAVE SELECTED LOCATION ERROR: $e');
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
      await useCurrentLocation();
    } else {
      await openLocation();
    }
  }

  Future<bool> saveOtherLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    emit(state.copyWith(status: LocationStatus.loading, clearError: true));

    try {
      // Save the location in Firebase
      await _locationServiceRepo.saveMapLocation(
        latitude: latitude,
        longitude: longitude,
        address: address,
      );

      emit(
        state.copyWith(
          status: LocationStatus.success,

          // Save as the last map location
          lastMapAddress: address,
          lastMapLatitude: latitude,
          lastMapLongitude: longitude,

          // Make it the currently selected location
          selectedAddress: address,
          selectedLatitude: latitude,
          selectedLongitude: longitude,

          clearError: true,
        ),
      );

      return true;
    } catch (e, stackTrace) {
      debugPrint('SAVE OTHER LOCATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );

      return false;
    }
  }

  Future<void> selectLastMapLocation() async {
    final latitude = state.lastMapLatitude;
    final longitude = state.lastMapLongitude;
    final address = state.lastMapAddress;

    if (latitude == null || longitude == null || address == null) {
      return;
    }

    emit(state.copyWith(status: LocationStatus.loading, clearError: true));

    try {
      await _locationServiceRepo.saveSelectedLocation(
        latitude: latitude,
        longitude: longitude,
        address: address,
      );

      emit(
        state.copyWith(
          status: LocationStatus.success,
          selectedAddress: address,
          selectedLatitude: latitude,
          selectedLongitude: longitude,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> searchPlaces(String query) async {
    final requestId = ++_searchRequestId;

    if (query.trim().isEmpty) {
      emit(
        state.copyWith(
          isSearching: false,
          clearSearchResults: true,
          clearSearchError: true,
        ),
      );
      return;
    }

    try {
      emit(state.copyWith(isSearching: true, clearSearchError: true));

      final results = await _locationServiceRepo.searchPlaces(query: query);

      // Ignore outdated search responses.
      if (requestId != _searchRequestId) return;

      emit(state.copyWith(isSearching: false, searchResults: results));
    } catch (e) {
      if (requestId != _searchRequestId) return;

      emit(state.copyWith(isSearching: false, searchError: e.toString()));
    }
  }
}
