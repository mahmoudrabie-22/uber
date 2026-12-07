import 'package:uber/features/driver/profile/data/models/driver_profile.dart';

class DriverProfileState {
  const DriverProfileState({
    this.isLoading = true,
    this.isSaving = false,
    this.profile,
    this.errorMessage,
    this.saveError,
    this.savedVehicle = false,
  });

  final bool isLoading;
  final bool isSaving;
  final DriverProfile? profile;
  final String? errorMessage;

  /// Error from the last vehicle save, shown on the vehicle screen.
  final String? saveError;

  /// True for one build after the vehicle was saved.
  final bool savedVehicle;

  DriverProfileState copyWith({
    bool? isLoading,
    bool? isSaving,
    DriverProfile? profile,
    String? errorMessage,
    String? saveError,
    bool? savedVehicle,
    bool clearError = false,
    bool clearSaveError = false,
  }) {
    return DriverProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      profile: profile ?? this.profile,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      saveError: clearSaveError ? null : saveError ?? this.saveError,
      savedVehicle: savedVehicle ?? this.savedVehicle,
    );
  }
}
