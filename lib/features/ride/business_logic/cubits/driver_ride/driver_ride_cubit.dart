import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/core/config/app_config.dart';
import 'package:uber/features/driver/home/business_logic/repos/driver_presence_repo.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_state.dart';
import 'package:uber/features/ride/business_logic/repositories/ride_repository.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';

/// Owns the driver side: online state, position publishing, incoming
/// requests, accepting and moving a ride through its statuses.
class DriverRideCubit extends Cubit<DriverRideState> {
  DriverRideCubit({
    required RideRepository rideRepository,
    required DriverPresenceRepo presenceRepo,
  }) : _rideRepository = rideRepository,
       _presenceRepo = presenceRepo,
       super(const DriverRideState());

  final RideRepository _rideRepository;
  final DriverPresenceRepo _presenceRepo;

  StreamSubscription<List<RideModel>>? _requestsSubscription;
  StreamSubscription<RideModel?>? _activeRideSubscription;

  /// Requests this driver already declined. Kept local on purpose: a
  /// declined ride should not come back on this phone.
  final Set<String> _declinedRideIds = {};

  DateTime? _lastLocationWrite;
  LatLng? _lastPublishedLocation;

  /// Every open request, before the destination filter is applied.
  List<RideModel> _rawIncoming = const [];

  /// Reads the driver profile and presence, then restores whatever was
  /// running before the app was closed.
  Future<void> initialize() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final driver = await _presenceRepo.loadProfile();
      final presence = await _presenceRepo.getPresence();
      final isOnline = presence?['isOnline'] == true;

      if (isClosed) return;

      emit(state.copyWith(isLoading: false, driver: driver, isOnline: isOnline));

      await _restoreActiveRide();

      if (isOnline) {
        _listenForRequests();
      }
    } catch (e, stackTrace) {
      debugPrint('DRIVER INITIALIZE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Could not load your driver profile.',
        ),
      );
    }
  }

  Future<void> goOnline() async {
    if (state.isOnline) return;

    emit(state.copyWith(isBusy: true, clearError: true));

    try {
      await _presenceRepo.setOnline(isOnline: true, driver: state.driver);

      if (isClosed) return;

      emit(state.copyWith(isOnline: true, isBusy: false));

      _listenForRequests();
    } catch (e) {
      debugPrint('GO ONLINE ERROR: $e');

      if (isClosed) return;

      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'Could not go online. Check your connection.',
        ),
      );
    }
  }

  Future<void> goOffline() async {
    if (!state.isOnline) return;

    // Going offline while driving would leave the passenger hanging.
    if (state.activeRide != null) return;

    emit(state.copyWith(isBusy: true, clearError: true));

    try {
      await _presenceRepo.setOnline(isOnline: false, driver: state.driver);

      if (isClosed) return;

      await _requestsSubscription?.cancel();
      _requestsSubscription = null;

      emit(
        state.copyWith(
          isOnline: false,
          isBusy: false,
          incomingRides: const [],
        ),
      );
    } catch (e) {
      debugPrint('GO OFFLINE ERROR: $e');

      if (isClosed) return;

      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'Could not go offline. Check your connection.',
        ),
      );
    }
  }

  /// Called from the driver screen on every GPS update. Throttled so the
  /// position is written at most every few seconds, not every 3 meters.
  void publishLocation({required LatLng location, String? address}) {
    if (!state.isOnline) return;

    final now = DateTime.now();
    final lastWrite = _lastLocationWrite;
    final lastLocation = _lastPublishedLocation;

    final movedEnough =
        lastLocation == null ||
        const Distance().as(LengthUnit.Meter, lastLocation, location) >=
            AppConfig.driverLocationMinDistance;

    final waitedEnough =
        lastWrite == null ||
        now.difference(lastWrite) >= AppConfig.driverLocationInterval;

    if (!movedEnough && !waitedEnough) return;

    _lastLocationWrite = now;
    _lastPublishedLocation = location;

    unawaited(_writeLocation(location, address));
  }

  Future<void> _writeLocation(LatLng location, String? address) async {
    try {
      await _presenceRepo.updateLocation(location: location, address: address);
    } catch (e) {
      debugPrint('DRIVER LOCATION WRITE FAILED: $e');
    }
  }

  void _listenForRequests() {
    _requestsSubscription?.cancel();

    _requestsSubscription = _rideRepository.watchRequestedRides().listen(
      (rides) {
        if (isClosed) return;

        _rawIncoming = rides
            .where((ride) => !_declinedRideIds.contains(ride.id))
            .toList();

        emit(state.copyWith(incomingRides: _filterIncoming(_rawIncoming)));
      },
      onError: (Object error) {
        debugPrint('INCOMING RIDES STREAM ERROR: $error');
      },
    );
  }

  Future<void> _restoreActiveRide() async {
    try {
      final ride = await _rideRepository.getActiveRideForDriver();

      if (isClosed || ride == null) return;

      _listenToActiveRide(ride.id);

      emit(state.copyWith(activeRide: ride));
    } catch (e) {
      debugPrint('DRIVER ACTIVE RIDE RESTORE FAILED: $e');
    }
  }

  void _listenToActiveRide(String rideId) {
    _activeRideSubscription?.cancel();

    _activeRideSubscription = _rideRepository.watchRide(rideId).listen(
      (ride) {
        if (isClosed) return;

        if (ride == null) {
          emit(state.copyWith(clearActiveRide: true));
          return;
        }

        if (ride.status.isFinished) {
          _activeRideSubscription?.cancel();
          _activeRideSubscription = null;

          emit(
            state.copyWith(
              clearActiveRide: true,
              clearRoute: true,
              completedRide: ride.status == RideStatus.completed ? ride : null,
            ),
          );

          if (state.isOnline) _listenForRequests();

          return;
        }

        emit(state.copyWith(activeRide: ride));
      },
      onError: (Object error) {
        debugPrint('DRIVER RIDE STREAM ERROR: $error');
      },
    );
  }

  Future<bool> acceptRide(RideModel ride) async {
    final driver = state.driver;

    if (driver == null || state.isBusy) return false;

    emit(state.copyWith(isBusy: true, clearError: true));

    try {
      await _rideRepository.acceptRide(rideId: ride.id, driver: driver);

      if (isClosed) return true;

      // Stop listening for new requests while this ride is running.
      await _requestsSubscription?.cancel();
      _requestsSubscription = null;

      _listenToActiveRide(ride.id);

      emit(
        state.copyWith(
          isBusy: false,
          incomingRides: const [],
          activeRide: ride,
        ),
      );

      return true;
    } catch (e, stackTrace) {
      debugPrint('ACCEPT RIDE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return false;

      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'Could not accept this ride. It may be taken already.',
        ),
      );

      return false;
    }
  }

  void declineRide(RideModel ride) {
    _declinedRideIds.add(ride.id);

    _rawIncoming = _rawIncoming
        .where((item) => item.id != ride.id)
        .toList();

    emit(
      state.copyWith(
        incomingRides: state.incomingRides
            .where((item) => item.id != ride.id)
            .toList(),
      ),
    );
  }

  /// Moves the active ride to its next status:
  /// accepted -> arriving -> started -> completed.
  Future<void> advanceActiveRide() async {
    final ride = state.activeRide;
    final next = ride?.status.nextDriverStatus;

    if (ride == null || next == null || state.isBusy) return;

    emit(state.copyWith(isBusy: true, clearError: true));

    try {
      await _rideRepository.advanceRide(
        rideId: ride.id,
        status: next,
        by: 'driver',
      );

      if (isClosed) return;

      emit(state.copyWith(isBusy: false));
    } catch (e, stackTrace) {
      debugPrint('ADVANCE RIDE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'Could not update the ride status.',
        ),
      );
    }
  }

  Future<void> cancelActiveRide() async {
    final ride = state.activeRide;

    if (ride == null || state.isBusy) return;

    emit(state.copyWith(isBusy: true, clearError: true));

    try {
      await _rideRepository.advanceRide(
        rideId: ride.id,
        status: RideStatus.cancelled,
        by: 'driver',
      );

      if (isClosed) return;

      emit(state.copyWith(isBusy: false));
    } catch (e, stackTrace) {
      debugPrint('DRIVER CANCEL RIDE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'Could not cancel the ride.',
        ),
      );
    }
  }

  /// Only trips that start near the destination the driver picked. With
  /// no destination set, every open request comes through.
  List<RideModel> _filterIncoming(List<RideModel> rides) {
    final destination = state.destination;

    if (destination == null) return rides;

    const distance = Distance();

    return rides.where((ride) {
      final meters = distance.as(
        LengthUnit.Meter,
        destination.toLatLng(),
        ride.pickup.toLatLng(),
      );

      return meters <= AppConfig.driverDestinationRadiusMeters;
    }).toList();
  }

  /// Sets (or clears, with null) the destination filter.
  void setDestination(RidePlace? place) {
    if (isClosed) return;

    emit(
      state.copyWith(
        destination: place,
        clearDestination: place == null,
        incomingRides: _filterIncoming(_rawIncoming),
      ),
    );
  }

  /// Draws the way to the next stop on the map. A failed lookup only
  /// leaves the line off; the trip itself is not affected.
  Future<void> loadRoute({required LatLng from, required RidePlace to}) async {
    try {
      final route = await _rideRepository.getRoute(
        from: RidePlace(
          latitude: from.latitude,
          longitude: from.longitude,
          address: '',
        ),
        to: to,
      );

      if (isClosed) return;

      emit(state.copyWith(routePoints: route.points));
    } catch (e) {
      debugPrint('DRIVER ROUTE ERROR: $e');
    }
  }

  void dismissCompletedRide() {
    if (isClosed) return;

    emit(state.copyWith(clearCompletedRide: true));
  }

  /// The rating the driver gives the passenger after the trip.
  Future<bool> ratePassenger({
    required int rating,
    List<String> tags = const [],
  }) async {
    final ride = state.completedRide;

    if (ride == null || state.isBusy) return false;

    emit(state.copyWith(isBusy: true, clearError: true));

    try {
      await _rideRepository.ratePassenger(
        rideId: ride.id,
        rating: rating,
        tags: tags,
      );

      if (isClosed) return true;

      emit(state.copyWith(isBusy: false, clearCompletedRide: true));

      return true;
    } catch (e, stackTrace) {
      debugPrint('RATE PASSENGER ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return false;

      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'Could not send your rating. Please try again.',
        ),
      );

      return false;
    }
  }

  @override
  Future<void> close() async {
    await _requestsSubscription?.cancel();
    await _activeRideSubscription?.cancel();

    return super.close();
  }
}
