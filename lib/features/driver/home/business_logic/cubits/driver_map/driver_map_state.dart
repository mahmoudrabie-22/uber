import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

enum DriverMapStatus { initial, loading, success, error }

@immutable
class DriverMapState {
  final DriverMapStatus status;
  final Position? position;
  final double heading;
  final String? errorMessage;

  const DriverMapState({
    this.status = DriverMapStatus.initial,
    this.position,
    this.heading = 0,
    this.errorMessage,
  });

  DriverMapState copyWith({
    DriverMapStatus? status,
    Position? position,
    double? heading,
    String? errorMessage,
  }) {
    return DriverMapState(
      status: status ?? this.status,
      position: position ?? this.position,
      heading: heading ?? this.heading,
      errorMessage: errorMessage,
    );
  }
}
