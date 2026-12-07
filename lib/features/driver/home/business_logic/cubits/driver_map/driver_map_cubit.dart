import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_state.dart';
import 'package:uber/features/driver/home/business_logic/repos/driver_map_repo.dart';

class DriverMapCubit extends Cubit<DriverMapState> {
  final DriverMapRepo _repository;

  StreamSubscription? _locationSubscription;
  StreamSubscription<CompassEvent>? _compassSubscription;

  DriverMapCubit({required this._repository}) : super(const DriverMapState());

  // Get current location once
  Future<void> refreshLocation() async {
    emit(state.copyWith(status: DriverMapStatus.loading));

    try {
      // Say exactly what is wrong, so the screen can ask him to fix it.
      final serviceEnabled = await _repository.isLocationEnabled();

      if (!serviceEnabled) {
        emit(
          state.copyWith(
            status: DriverMapStatus.error,
            errorMessage: 'Location is turned off on your phone',
          ),
        );
        return;
      }

      final hasPermission = await _repository.checkAndRequestPermission();

      if (!hasPermission) {
        emit(
          state.copyWith(
            status: DriverMapStatus.error,
            errorMessage: 'Location permission is not allowed for this app',
          ),
        );
        return;
      }

      final position = await _repository.getCurrentPosition();

      if (position == null) {
        emit(
          state.copyWith(
            status: DriverMapStatus.error,
            errorMessage: 'Could not get your location, try again',
          ),
        );
        return;
      }

      emit(state.copyWith(status: DriverMapStatus.success, position: position));
    } catch (e) {
      emit(
        state.copyWith(
          status: DriverMapStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Start GPS and compass tracking
  Future<void> startTracking() async {
    if (_locationSubscription != null) {
      return;
    }

    await refreshLocation();

    if (state.status != DriverMapStatus.success) {
      return;
    }

    // GPS location tracking
    _locationSubscription = _repository.getPositionStream().listen(
      (position) {
        emit(
          state.copyWith(status: DriverMapStatus.success, position: position),
        );
      },
      onError: (error) {
        debugPrint('GPS ERROR: $error');
      },
    );

    final compassStream = FlutterCompass.events;

    if (compassStream == null) {
      debugPrint('COMPASS NOT AVAILABLE: Stream is null');
      return;
    }

    _compassSubscription = compassStream.listen(
      (event) {
        final direction = event.heading;

        if (direction == null) {
          debugPrint('Compass heading is NULL');
          return;
        }

        final normalizedHeading = (direction + 360) % 360;

        emit(state.copyWith(heading: normalizedHeading));
      },
      onError: (error) {
        debugPrint('COMPASS ERROR: $error');
      },
      onDone: () {
        debugPrint('COMPASS STREAM CLOSED');
      },
    );
  }

  // Stop tracking
  Future<void> stopTracking() async {
    await _locationSubscription?.cancel();
    await _compassSubscription?.cancel();

    _locationSubscription = null;
    _compassSubscription = null;

    debugPrint('Driver tracking stopped');
  }

  @override
  Future<void> close() async {
    await stopTracking();
    return super.close();
  }
}
