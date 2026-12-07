import 'package:uber/features/ride/data/models/ride_model.dart';

/// Which side of the rides a history screen is reading.
enum RideHistoryMode { driver, passenger }

class RideHistoryState {
  const RideHistoryState({
    this.isLoading = false,
    this.rides = const [],
    this.errorMessage,
  });

  final bool isLoading;

  /// Every ride this user took part in, newest first.
  final List<RideModel> rides;

  final String? errorMessage;

  List<RideModel> get completed =>
      rides.where((ride) => ride.status == RideStatus.completed).toList();

  List<RideModel> get cancelled =>
      rides.where((ride) => ride.status == RideStatus.cancelled).toList();

  bool get isEmpty => rides.isEmpty;

  RideHistoryState copyWith({
    bool? isLoading,
    List<RideModel>? rides,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RideHistoryState(
      isLoading: isLoading ?? this.isLoading,
      rides: rides ?? this.rides,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
