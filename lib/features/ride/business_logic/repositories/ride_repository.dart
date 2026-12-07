import 'package:uber/core/config/app_config.dart';
import 'package:uber/features/ride/business_logic/fare/fare_calculator.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/data/models/route_info.dart';
import 'package:uber/features/ride/data/services/ride_service.dart';
import 'package:uber/features/ride/data/services/routing_service.dart';

/// The ride use cases, with no Flutter and no Firestore details leaking up.
class RideRepository {
  RideRepository({
    required RideService rideService,
    required RoutingService routingService,
  }) : _rideService = rideService,
       _routingService = routingService;

  final RideService _rideService;
  final RoutingService _routingService;

  Future<RouteInfo> getRoute({
    required RidePlace from,
    required RidePlace to,
  }) {
    return _routingService.getRoute(from: from, to: to);
  }

  double estimateFare(RouteInfo route) {
    return FareCalculator.estimate(
      distanceMeters: route.distanceMeters,
      durationSeconds: route.durationSeconds,
    );
  }

  Future<String> requestRide({
    required RidePlace pickup,
    required RidePlace destination,
    required RouteInfo route,
    required double fare,
  }) {
    final ride = RideModel(
      id: '',
      passengerId: '',
      passengerName: '',
      pickup: pickup,
      destination: destination,
      distanceMeters: route.distanceMeters,
      durationSeconds: route.durationSeconds,
      fare: fare,
      currency: AppConfig.currency,
      status: RideStatus.requested,
    );

    return _rideService.createRide(ride);
  }

  Stream<RideModel?> watchRide(String rideId) {
    return _rideService.watchRide(rideId);
  }

  Stream<RideModel?> watchActiveRideForPassenger() {
    return _rideService.watchActiveRideForPassenger();
  }

  Stream<RideModel?> watchActiveRideForDriver() {
    return _rideService.watchActiveRideForDriver();
  }

  Stream<List<RideModel>> watchRequestedRides() {
    return _rideService.watchRequestedRides();
  }

  Future<RideModel?> getActiveRideForPassenger() {
    return _rideService.getActiveRideForPassenger();
  }

  Future<RideModel?> getActiveRideForDriver() {
    return _rideService.getActiveRideForDriver();
  }

  Future<void> acceptRide({
    required String rideId,
    required DriverInfo driver,
  }) {
    return _rideService.acceptRide(rideId: rideId, driver: driver);
  }

  Stream<List<RideModel>> watchDriverRides() {
    return _rideService.watchDriverRides();
  }

  Stream<List<RideModel>> watchPassengerRides() {
    return _rideService.watchPassengerRides();
  }

  Future<void> ratePassenger({
    required String rideId,
    required int rating,
    List<String> tags = const [],
  }) {
    return _rideService.ratePassenger(
      rideId: rideId,
      rating: rating,
      tags: tags,
    );
  }

  Future<void> advanceRide({
    required String rideId,
    required RideStatus status,
    String? by,
    String? reason,
  }) {
    return _rideService.updateStatus(
      rideId: rideId,
      status: status,
      by: by,
      reason: reason,
    );
  }
}
