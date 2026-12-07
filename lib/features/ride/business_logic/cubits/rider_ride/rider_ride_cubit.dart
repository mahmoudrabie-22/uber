import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_state.dart';
import 'package:uber/features/ride/business_logic/repositories/ride_repository.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';

/// Owns the passenger side of a ride: route estimate, fare, request,
/// live status and cancel.
class RiderRideCubit extends Cubit<RiderRideState> {
  RiderRideCubit({required RideRepository rideRepository})
    : _rideRepository = rideRepository,
      super(const RiderRideState());

  final RideRepository _rideRepository;

  StreamSubscription<RideModel?>? _rideSubscription;

  /// Guards against an old routing answer overwriting a newer one.
  int _routeRequestId = 0;

  /// Distance, duration, polyline and fare for the chosen destination.
  Future<void> estimateRoute({
    required RidePlace pickup,
    required RidePlace destination,
  }) async {
    final requestId = ++_routeRequestId;

    emit(
      state.copyWith(
        phase: RidePhase.estimating,
        pickup: pickup,
        destination: destination,
        clearRoute: true,
        clearError: true,
        clearRide: true,
      ),
    );

    try {
      final route = await _rideRepository.getRoute(
        from: pickup,
        to: destination,
      );

      if (isClosed || requestId != _routeRequestId) return;

      emit(
        state.copyWith(
          phase: RidePhase.ready,
          route: route,
          fare: _rideRepository.estimateFare(route),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('ROUTE ESTIMATE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed || requestId != _routeRequestId) return;

      emit(
        state.copyWith(
          phase: RidePhase.idle,
          errorMessage: 'Could not calculate the route. Check your connection.',
        ),
      );
    }
  }

  /// Creates the ride and starts listening to it.
  Future<void> requestRide() async {
    final route = state.route;
    final pickup = state.pickup;
    final destination = state.destination;
    final fare = state.fare;

    if (route == null || pickup == null || destination == null || fare == null) {
      return;
    }

    if (state.phase != RidePhase.ready) return;

    emit(state.copyWith(phase: RidePhase.requesting, clearError: true));

    try {
      final rideId = await _rideRepository.requestRide(
        pickup: pickup,
        destination: destination,
        route: route,
        fare: fare,
      );

      if (isClosed) return;

      _listenToRide(rideId);

      emit(state.copyWith(phase: RidePhase.tracking));
    } catch (e, stackTrace) {
      debugPrint('REQUEST RIDE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(
        state.copyWith(
          phase: RidePhase.ready,
          errorMessage: 'Could not send the request. Please try again.',
        ),
      );
    }
  }

  /// Realtime part: every change written by the driver shows up here.
  void _listenToRide(String rideId) {
    _rideSubscription?.cancel();

    _rideSubscription = _rideRepository.watchRide(rideId).listen(
      (ride) {
        if (isClosed || ride == null) return;

        emit(
          state.copyWith(
            ride: ride,
            pickup: ride.pickup,
            destination: ride.destination,
            phase: ride.status.isFinished
                ? RidePhase.finished
                : RidePhase.tracking,
          ),
        );
      },
      onError: (Object error) {
        debugPrint('RIDE STREAM ERROR: $error');

        if (isClosed) return;

        emit(
          state.copyWith(
            errorMessage: 'Lost connection to this ride. Pull back and retry.',
          ),
        );
      },
    );
  }

  /// Called when Home opens: brings back a ride that was still running
  /// when the app was closed.
  Future<void> restoreActiveRide() async {
    if (state.hasActiveRide) return;

    emit(state.copyWith(isRestoring: true, clearError: true));

    try {
      final ride = await _rideRepository.getActiveRideForPassenger();

      if (isClosed) return;

      if (ride == null) {
        emit(state.copyWith(isRestoring: false));
        return;
      }

      _listenToRide(ride.id);

      emit(
        state.copyWith(
          isRestoring: false,
          ride: ride,
          pickup: ride.pickup,
          destination: ride.destination,
          phase: RidePhase.tracking,
        ),
      );
    } catch (e) {
      debugPrint('RESTORE RIDE ERROR: $e');

      if (isClosed) return;

      emit(state.copyWith(isRestoring: false));
    }
  }

  Future<bool> cancelRide({String? reason}) async {
    final ride = state.ride;

    if (ride == null || !ride.status.canPassengerCancel) return false;

    emit(state.copyWith(isCancelling: true, clearError: true));

    try {
      await _rideRepository.advanceRide(
        rideId: ride.id,
        status: RideStatus.cancelled,
        by: 'passenger',
        reason: reason,
      );

      if (isClosed) return true;

      emit(state.copyWith(isCancelling: false));

      return true;
    } catch (e, stackTrace) {
      debugPrint('CANCEL RIDE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return false;

      emit(
        state.copyWith(
          isCancelling: false,
          errorMessage: 'Could not cancel the ride. Please try again.',
        ),
      );

      return false;
    }
  }

  /// Clears everything and stops listening. Called after the ride ends.
  void reset() {
    _routeRequestId++;
    _rideSubscription?.cancel();
    _rideSubscription = null;

    if (isClosed) return;

    emit(const RiderRideState());
  }

  @override
  Future<void> close() async {
    await _rideSubscription?.cancel();

    return super.close();
  }
}
