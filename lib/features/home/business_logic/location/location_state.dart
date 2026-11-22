import 'package:meta/meta.dart';

enum LocationStatus { initial, loading, success, error }

@immutable
class LocationState {
  final LocationStatus status;
  final String? address;
  final bool isEnabledLocation;
  final bool isLocationStatusKnown;
  final String? errorMessage;

  const LocationState({
    this.status = LocationStatus.initial,
    this.address,
    this.isEnabledLocation = false,
    this.isLocationStatusKnown = false,
    this.errorMessage,
  });

  LocationState copyWith({
    LocationStatus? status,
    String? address,
    bool clearAddress = false,
    bool? isEnabledLocation,
    bool? isLocationStatusKnown,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LocationState(
      status: status ?? this.status,
      address: clearAddress ? null : (address ?? this.address),
      isEnabledLocation: isEnabledLocation ?? this.isEnabledLocation,
      isLocationStatusKnown:
          isLocationStatusKnown ?? this.isLocationStatusKnown,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
