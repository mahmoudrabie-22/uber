import 'package:meta/meta.dart';

enum LocationStatus { initial, loading, success, error }

@immutable
class LocationState {
  final LocationStatus status;

  // Actual GPS location
  final String? currentAddress;

  // Location selected by the user (GPS or Map)
  final String? selectedAddress;

  final bool isEnabledLocation;
  final bool isLocationStatusKnown;
  final String? errorMessage;
  final String? lastMapAddress;
  final double? lastMapLatitude;
  final double? lastMapLongitude;
  const LocationState({
    this.status = LocationStatus.initial,
    this.currentAddress,
    this.selectedAddress,
    this.isEnabledLocation = false,
    this.isLocationStatusKnown = false,
    this.errorMessage,
    this.lastMapAddress,
    this.lastMapLatitude,
    this.lastMapLongitude,
  });

  LocationState copyWith({
    LocationStatus? status,

    String? currentAddress,
    bool clearCurrentAddress = false,

    String? selectedAddress,
    bool clearSelectedAddress = false,

    bool? isEnabledLocation,
    bool? isLocationStatusKnown,

    String? errorMessage,
    bool clearError = false,
    String? lastMapAddress,
    double? lastMapLatitude,
    double? lastMapLongitude,
  }) {
    return LocationState(
      status: status ?? this.status,

      currentAddress: clearCurrentAddress
          ? null
          : (currentAddress ?? this.currentAddress),

      selectedAddress: clearSelectedAddress
          ? null
          : (selectedAddress ?? this.selectedAddress),

      isEnabledLocation: isEnabledLocation ?? this.isEnabledLocation,

      isLocationStatusKnown:
          isLocationStatusKnown ?? this.isLocationStatusKnown,

      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastMapAddress: lastMapAddress ?? this.lastMapAddress,
      lastMapLatitude: lastMapLatitude ?? this.lastMapLatitude,
      lastMapLongitude: lastMapLongitude ?? this.lastMapLongitude,
    );
  }
}
