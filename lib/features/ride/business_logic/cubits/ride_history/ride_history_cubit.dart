import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_state.dart';
import 'package:uber/features/ride/business_logic/repositories/ride_repository.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// Keeps the ride history of one side (driver or passenger) live, so the
/// activity, earnings and wallet screens all read the same list.
class RideHistoryCubit extends Cubit<RideHistoryState> {
  RideHistoryCubit({
    required RideRepository rideRepository,
    this.mode = RideHistoryMode.driver,
  }) : _rideRepository = rideRepository,
       super(const RideHistoryState());

  final RideRepository _rideRepository;
  final RideHistoryMode mode;

  StreamSubscription<List<RideModel>>? _subscription;

  void start() {
    if (_subscription != null) return;

    emit(state.copyWith(isLoading: true, clearError: true));

    final stream = mode == RideHistoryMode.driver
        ? _rideRepository.watchDriverRides()
        : _rideRepository.watchPassengerRides();

    _subscription = stream.listen(
      (rides) {
        if (isClosed) return;

        emit(RideHistoryState(rides: rides));
      },
      onError: (Object error) {
        debugPrint('RIDE HISTORY STREAM ERROR: $error');

        if (isClosed) return;

        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Could not load your rides. Check your connection.',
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
