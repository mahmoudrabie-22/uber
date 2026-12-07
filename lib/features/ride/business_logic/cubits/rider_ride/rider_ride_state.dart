import 'package:uber/features/ride/data/models/ride_model.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/data/models/route_info.dart';

/// Where the passenger is in the request flow.
enum RidePhase {
  /// Nothing chosen yet.
  idle,

  /// Asking the routing provider for distance and polyline.
  estimating,

  /// Route and fare are ready, waiting for the passenger to tap request.
  ready,

  /// The ride document is being created.
  requesting,

  /// A ride exists and we are listening to it live.
  tracking,

  /// The ride ended (completed or cancelled).
  finished,
}

class RiderRideState {
  const RiderRideState({
    this.phase = RidePhase.idle,
    this.pickup,
    this.destination,
    this.route,
    this.fare,
    this.ride,
    this.errorMessage,
    this.isCancelling = false,
    this.isRestoring = false,
  });

  final RidePhase phase;

  final RidePlace? pickup;
  final RidePlace? destination;

  final RouteInfo? route;
  final double? fare;

  /// The live ride document. Null until the passenger requests a ride.
  final RideModel? ride;

  final String? errorMessage;
  final bool isCancelling;
  final bool isRestoring;

  bool get hasActiveRide => ride != null && ride!.status.isActive;

  bool get isBusy =>
      phase == RidePhase.estimating ||
      phase == RidePhase.requesting ||
      isCancelling;

  RiderRideState copyWith({
    RidePhase? phase,
    RidePlace? pickup,
    RidePlace? destination,
    RouteInfo? route,
    double? fare,
    RideModel? ride,
    String? errorMessage,
    bool clearError = false,
    bool clearRoute = false,
    bool clearRide = false,
    bool? isCancelling,
    bool? isRestoring,
  }) {
    return RiderRideState(
      phase: phase ?? this.phase,
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      route: clearRoute ? null : route ?? this.route,
      fare: clearRoute ? null : fare ?? this.fare,
      ride: clearRide ? null : ride ?? this.ride,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isCancelling: isCancelling ?? this.isCancelling,
      isRestoring: isRestoring ?? this.isRestoring,
    );
  }
}
