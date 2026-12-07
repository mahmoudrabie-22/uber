import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/features/driver/home/business_logic/cubits/busy_areas/busy_areas_state.dart';
import 'package:uber/features/driver/home/business_logic/models/busy_area.dart';
import 'package:uber/features/ride/business_logic/repositories/ride_repository.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// Watches the open trip requests and groups them by area, so the driver
/// can see where passengers are waiting.
class BusyAreasCubit extends Cubit<BusyAreasState> {
  BusyAreasCubit({required RideRepository rideRepository})
    : _rideRepository = rideRepository,
      super(const BusyAreasState());

  final RideRepository _rideRepository;

  StreamSubscription<List<RideModel>>? _subscription;

  void start() {
    if (_subscription != null) return;

    emit(state.copyWith(isLoading: true, clearError: true));

    _subscription = _rideRepository.watchRequestedRides().listen(
      (rides) {
        if (isClosed) return;

        emit(
          BusyAreasState(isLoading: false, areas: BusyArea.fromRides(rides)),
        );
      },
      onError: (Object error) {
        debugPrint('BUSY AREAS STREAM ERROR: $error');

        if (isClosed) return;

        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Could not load the busy areas.',
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();

    return super.close();
  }
}
