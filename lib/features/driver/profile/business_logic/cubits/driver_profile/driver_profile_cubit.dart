import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_state.dart';
import 'package:uber/features/driver/profile/data/driver_profile_service.dart';
import 'package:uber/features/driver/profile/data/models/driver_profile.dart';
import 'package:uber/features/driver/profile/data/models/vehicle_info.dart';

/// Holds the driver's profile, keeps it in sync with Firestore and saves
/// the car. Every screen that shows his name or car reads this cubit.
class DriverProfileCubit extends Cubit<DriverProfileState> {
  DriverProfileCubit({required DriverProfileService profileService})
    : _profileService = profileService,
      super(const DriverProfileState());

  final DriverProfileService _profileService;

  StreamSubscription<DriverProfile>? _subscription;

  void start() {
    if (_subscription != null) return;

    emit(state.copyWith(isLoading: true, clearError: true));

    _subscription = _profileService.watchProfile().listen(
      (profile) {
        if (isClosed) return;

        emit(
          state.copyWith(
            isLoading: false,
            profile: profile,
            clearError: true,
          ),
        );
      },
      onError: (Object error) {
        debugPrint('DRIVER PROFILE STREAM ERROR: $error');

        if (isClosed) return;

        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Could not load your profile.',
          ),
        );
      },
    );
  }

  Future<bool> saveVehicle(VehicleInfo vehicle) async {
    emit(
      state.copyWith(isSaving: true, savedVehicle: false, clearSaveError: true),
    );

    try {
      await _profileService.saveVehicle(vehicle);

      if (isClosed) return true;

      emit(state.copyWith(isSaving: false, savedVehicle: true));

      return true;
    } catch (e, stackTrace) {
      debugPrint('SAVE VEHICLE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return false;

      emit(
        state.copyWith(
          isSaving: false,
          saveError: 'Could not save your car. Check your connection.',
        ),
      );

      return false;
    }
  }

  Future<void> completeOnboarding() async {
    try {
      await _profileService.completeOnboarding();

      if (isClosed) return;

      final profile = state.profile;

      if (profile != null) {
        emit(state.copyWith(profile: profile.copyWith(onboardingDone: true)));
      }
    } catch (e) {
      debugPrint('COMPLETE ONBOARDING ERROR: $e');
    }
  }

  Future<void> signOut() async {
    await _profileService.signOut();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();

    return super.close();
  }
}
