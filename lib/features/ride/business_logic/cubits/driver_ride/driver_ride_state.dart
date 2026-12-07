import 'package:uber/features/ride/data/models/ride_model.dart';

class DriverRideState {
  const DriverRideState({
    this.isLoading = false,
    this.isOnline = false,
    this.isBusy = false,
    this.incomingRides = const [],
    this.activeRide,
    this.driver,
    this.errorMessage,
  });

  /// True while the first read (profile, presence, active ride) runs.
  final bool isLoading;

  final bool isOnline;

  /// True while an accept / decline / status change is being written.
  final bool isBusy;

  /// Open requests from passengers, newest first.
  final List<RideModel> incomingRides;

  /// The ride this driver is currently working on.
  final RideModel? activeRide;

  final DriverInfo? driver;

  final String? errorMessage;

  DriverRideState copyWith({
    bool? isLoading,
    bool? isOnline,
    bool? isBusy,
    List<RideModel>? incomingRides,
    RideModel? activeRide,
    DriverInfo? driver,
    String? errorMessage,
    bool clearError = false,
    bool clearActiveRide = false,
  }) {
    return DriverRideState(
      isLoading: isLoading ?? this.isLoading,
      isOnline: isOnline ?? this.isOnline,
      isBusy: isBusy ?? this.isBusy,
      incomingRides: incomingRides ?? this.incomingRides,
      activeRide: clearActiveRide ? null : activeRide ?? this.activeRide,
      driver: driver ?? this.driver,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
