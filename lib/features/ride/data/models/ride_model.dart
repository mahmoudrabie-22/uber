import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:uber/features/ride/data/models/ride_place.dart';

/// The life cycle of a ride. The passenger creates a ride as [requested],
/// a driver moves it forward, and it ends as [completed] or [cancelled].
enum RideStatus {
  requested,
  accepted,
  arriving,
  started,
  completed,
  cancelled;

  static RideStatus fromName(Object? value) {
    for (final status in RideStatus.values) {
      if (status.name == value) return status;
    }

    return RideStatus.requested;
  }

  bool get isFinished => this == RideStatus.completed || this == RideStatus.cancelled;

  bool get isActive => !isFinished;

  /// A ride can still be cancelled by the passenger until the trip starts.
  bool get canPassengerCancel => this == RideStatus.requested ||
      this == RideStatus.accepted ||
      this == RideStatus.arriving;

  String get label {
    switch (this) {
      case RideStatus.requested:
        return 'Looking for a driver...';
      case RideStatus.accepted:
        return 'Driver is on the way';
      case RideStatus.arriving:
        return 'Driver is arriving';
      case RideStatus.started:
        return 'On the trip';
      case RideStatus.completed:
        return 'Trip completed';
      case RideStatus.cancelled:
        return 'Ride cancelled';
    }
  }

  /// Short label for the driver side buttons.
  String get driverActionLabel {
    switch (this) {
      case RideStatus.accepted:
        return 'Start heading to pickup';
      case RideStatus.arriving:
        return 'I arrived at pickup';
      case RideStatus.started:
        return 'Complete the trip';
      default:
        return '';
    }
  }

  /// The next status the driver moves to, or null when there is none.
  RideStatus? get nextDriverStatus {
    switch (this) {
      case RideStatus.accepted:
        return RideStatus.arriving;
      case RideStatus.arriving:
        return RideStatus.started;
      case RideStatus.started:
        return RideStatus.completed;
      default:
        return null;
    }
  }
}

/// The driver details copied onto a ride when he accepts it, so the
/// passenger screen does not need a second read.
class DriverInfo {
  const DriverInfo({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicle,
  });

  final String id;
  final String name;
  final String phone;
  final String vehicle;

  factory DriverInfo.fromMap(Map<String, dynamic> map) {
    return DriverInfo(
      id: map['uid'] as String? ?? map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Driver',
      phone: map['phone'] as String? ?? '',
      vehicle: map['vehicle'] as String? ?? 'Car',
    );
  }
}

/// One ride document in `rides/{rideId}`.
class RideModel {
  const RideModel({
    required this.id,
    required this.passengerId,
    required this.passengerName,
    this.passengerPhone = '',
    required this.pickup,
    required this.destination,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.fare,
    required this.currency,
    required this.status,
    this.driverId,
    this.driverName,
    this.driverPhone,
    this.driverVehicle,
    this.createdAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancelledBy,
    this.cancellationReason,
    this.driverRating,
    this.driverRatingTags = const [],
  });

  final String id;

  final String passengerId;
  final String passengerName;

  /// The passenger's number, copied onto the ride so the driver can call
  /// him without a second read.
  final String passengerPhone;

  final String? driverId;
  final String? driverName;
  final String? driverPhone;
  final String? driverVehicle;

  final RidePlace pickup;
  final RidePlace destination;

  final double distanceMeters;
  final double durationSeconds;
  final double fare;
  final String currency;

  final RideStatus status;

  final DateTime? createdAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? cancelledBy;
  final String? cancellationReason;

  /// The rating the driver gave the passenger after the trip, 1 to 5.
  final int? driverRating;

  /// The tags the driver picked with the rating: Polite rider, On time.
  final List<String> driverRatingTags;

  bool get isRated => driverRating != null;

  bool get hasDriver => driverId != null && driverId!.isNotEmpty;

  double get distanceKm => distanceMeters / 1000;

  int get durationMinutes => (durationSeconds / 60).ceil();

  factory RideModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return RideModel.fromMap(doc.id, doc.data() ?? const {});
  }

  factory RideModel.fromMap(String id, Map<String, dynamic> map) {
    return RideModel(
      id: id,
      passengerId: map['passengerId'] as String? ?? '',
      passengerName: map['passengerName'] as String? ?? 'Passenger',
      passengerPhone: map['passengerPhone'] as String? ?? '',
      driverId: map['driverId'] as String?,
      driverName: map['driverName'] as String?,
      driverPhone: map['driverPhone'] as String?,
      driverVehicle: map['driverVehicle'] as String?,
      pickup:
          RidePlace.tryParse(map['pickup']) ??
          const RidePlace(latitude: 0, longitude: 0, address: ''),
      destination:
          RidePlace.tryParse(map['destination']) ??
          const RidePlace(latitude: 0, longitude: 0, address: ''),
      distanceMeters: (map['distanceMeters'] as num?)?.toDouble() ?? 0,
      durationSeconds: (map['durationSeconds'] as num?)?.toDouble() ?? 0,
      fare: (map['fare'] as num?)?.toDouble() ?? 0,
      currency: map['currency'] as String? ?? 'EGP',
      status: RideStatus.fromName(map['status']),
      createdAt: _toDate(map['createdAt']),
      acceptedAt: _toDate(map['acceptedAt']),
      startedAt: _toDate(map['startedAt']),
      completedAt: _toDate(map['completedAt']),
      cancelledAt: _toDate(map['cancelledAt']),
      cancelledBy: map['cancelledBy'] as String?,
      cancellationReason: map['cancellationReason'] as String?,
      driverRating: (map['driverRating'] as num?)?.toInt(),
      driverRatingTags:
          (map['driverRatingTags'] as List?)?.whereType<String>().toList() ??
          const [],
    );
  }

  /// Fields written when the passenger creates the ride.
  /// Server timestamps and the driver fields are set by the backend.
  Map<String, dynamic> toCreateMap() {
    return {
      'passengerId': passengerId,
      'passengerName': passengerName,
      'passengerPhone': passengerPhone,
      'driverId': null,
      'driverName': null,
      'driverPhone': null,
      'driverVehicle': null,
      'pickup': pickup.toMap(),
      'destination': destination.toMap(),
      'distanceMeters': distanceMeters,
      'durationSeconds': durationSeconds,
      'fare': fare,
      'currency': currency,
      'status': RideStatus.requested.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _toDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;

    return null;
  }
}
