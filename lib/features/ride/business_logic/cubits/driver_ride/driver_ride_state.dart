import 'package:latlong2/latlong.dart';

import 'package:uber/features/ride/data/models/ride_model.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';

class DriverRideState {
  const DriverRideState({
    this.isLoading = false,
    this.isOnline = false,
    this.isBusy = false,
    this.incomingRides = const [],
    this.activeRide,
    this.completedRide,
    this.destination,
    this.routePoints = const [],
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

  /// The trip that just finished, kept so the rating screen can show it.
  final RideModel? completedRide;

  /// A destination the driver set to only receive trips heading that way.
  final RidePlace? destination;

  bool get hasDestination => destination != null;

  /// The line drawn on the driver map: to the pickup, then to the drop-off.
  final List<LatLng> routePoints;

  final DriverInfo? driver;

  final String? errorMessage;

  DriverRideState copyWith({
    bool? isLoading,
    bool? isOnline,
    bool? isBusy,
    List<RideModel>? incomingRides,
    RideModel? activeRide,
    RideModel? completedRide,
    RidePlace? destination,
    List<LatLng>? routePoints,
    DriverInfo? driver,
    String? errorMessage,
    bool clearError = false,
    bool clearActiveRide = false,
    bool clearCompletedRide = false,
    bool clearDestination = false,
    bool clearRoute = false,
  }) {
    return DriverRideState(
      isLoading: isLoading ?? this.isLoading,
      isOnline: isOnline ?? this.isOnline,
      isBusy: isBusy ?? this.isBusy,
      incomingRides: incomingRides ?? this.incomingRides,
      activeRide: clearActiveRide ? null : activeRide ?? this.activeRide,
      completedRide: clearCompletedRide
          ? null
          : completedRide ?? this.completedRide,
      destination: clearDestination ? null : destination ?? this.destination,
      routePoints: clearRoute ? const [] : routePoints ?? this.routePoints,
      driver: driver ?? this.driver,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
