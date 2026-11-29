import 'package:meta/meta.dart';

enum LocationStatus { initial, loading, success, error }

@immutable
class LocationState {
  final LocationStatus status;

  // Actual GPS location
  final String? currentAddress;

  // Currently active location in Home
  final String? selectedAddress;

  // Last location selected from Map
  final String? lastMapAddress;
  final double? lastMapLatitude;
  final double? lastMapLongitude;

  // Location service status
  final bool isEnabledLocation;
  final bool isLocationStatusKnown;

  final String? errorMessage;

  // Place search
  final List<Map<String, dynamic>> searchResults;
  final bool isSearching;
  final String? searchError;

  const LocationState({
    this.status = LocationStatus.initial,
    this.currentAddress,
    this.selectedAddress,
    this.lastMapAddress,
    this.lastMapLatitude,
    this.lastMapLongitude,
    this.isEnabledLocation = false,
    this.isLocationStatusKnown = false,
    this.errorMessage,
    this.searchResults = const [],
    this.isSearching = false,
    this.searchError,
  });

  LocationState copyWith({
    LocationStatus? status,

    String? currentAddress,
    bool clearCurrentAddress = false,

    String? selectedAddress,
    bool clearSelectedAddress = false,

    String? lastMapAddress,
    double? lastMapLatitude,
    double? lastMapLongitude,
    bool clearLastMapLocation = false,

    bool? isEnabledLocation,
    bool? isLocationStatusKnown,

    String? errorMessage,
    bool clearError = false,

    List<Map<String, dynamic>>? searchResults,
    bool clearSearchResults = false,
    bool? isSearching,
    String? searchError,
    bool clearSearchError = false,
  }) {
    return LocationState(
      status: status ?? this.status,

      currentAddress: clearCurrentAddress
          ? null
          : currentAddress ?? this.currentAddress,

      selectedAddress: clearSelectedAddress
          ? null
          : selectedAddress ?? this.selectedAddress,

      lastMapAddress: clearLastMapLocation
          ? null
          : lastMapAddress ?? this.lastMapAddress,

      lastMapLatitude: clearLastMapLocation
          ? null
          : lastMapLatitude ?? this.lastMapLatitude,

      lastMapLongitude: clearLastMapLocation
          ? null
          : lastMapLongitude ?? this.lastMapLongitude,

      isEnabledLocation: isEnabledLocation ?? this.isEnabledLocation,

      isLocationStatusKnown:
          isLocationStatusKnown ?? this.isLocationStatusKnown,

      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,

      searchResults: clearSearchResults
          ? const []
          : searchResults ?? this.searchResults,

      isSearching: isSearching ?? this.isSearching,

      searchError: clearSearchError ? null : searchError ?? this.searchError,
    );
  }
}
