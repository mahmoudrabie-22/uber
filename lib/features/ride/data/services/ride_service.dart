import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:uber/features/ride/data/models/ride_model.dart';

/// Reads and writes the `rides` collection.
///
/// This is the only place that talks to Firestore about rides. Everything
/// above it (repository, cubits) works with [RideModel] and streams.
class RideService {
  RideService({required FirebaseFirestore firestore, required FirebaseAuth auth})
    : _firestore = firestore,
      _auth = auth;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const String collection = 'rides';

  /// Statuses that mean the ride is still going on.
  static const List<String> activeStatuses = [
    'requested',
    'accepted',
    'arriving',
    'started',
  ];

  User get _user {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    return user;
  }

  CollectionReference<Map<String, dynamic>> get _rides =>
      _firestore.collection(collection);

  /// Creates a ride as `requested` and returns its id.
  Future<String> createRide(RideModel ride) async {
    final user = _user;
    final data = ride.toCreateMap();
    final contact = await _passengerContact(user);

    data['passengerId'] = user.uid;
    data['passengerName'] = contact.name;
    data['passengerPhone'] = contact.phone;

    final document = await _rides.add(data);

    return document.id;
  }

  /// Live updates for one ride. The passenger screen listens to this, so
  /// the moment a driver accepts, the screen changes by itself.
  Stream<RideModel?> watchRide(String rideId) {
    return _rides.doc(rideId).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;

      return RideModel.fromDoc(snapshot);
    });
  }

  /// The ride the current passenger is in the middle of, if any.
  Stream<RideModel?> watchActiveRideForPassenger() {
    return _rides
        .where('passengerId', isEqualTo: _user.uid)
        .where('status', whereIn: activeStatuses)
        .snapshots()
        .map(_latest);
  }

  /// The ride the current driver is working on, if any.
  Stream<RideModel?> watchActiveRideForDriver() {
    return _rides
        .where('driverId', isEqualTo: _user.uid)
        .where('status', whereIn: activeStatuses)
        .snapshots()
        .map(_latest);
  }

  /// Every open request, newest first. Drivers listen to this.
  Stream<List<RideModel>> watchRequestedRides() {
    final myId = _user.uid;

    return _rides
        .where('status', isEqualTo: RideStatus.requested.name)
        .snapshots()
        .map((snapshot) {
          final rides = snapshot.docs
              .map(RideModel.fromDoc)
              .where((ride) => ride.passengerId != myId)
              .toList();

          rides.sort((a, b) {
            final aTime = a.createdAt;
            final bTime = b.createdAt;

            if (aTime == null || bTime == null) return 0;

            return bTime.compareTo(aTime);
          });

          return rides;
        });
  }

  /// One-shot read used when the screens open, so a ride started before
  /// the app was closed comes back.
  Future<RideModel?> getActiveRideForPassenger() async {
    final snapshot = await _rides
        .where('passengerId', isEqualTo: _user.uid)
        .where('status', whereIn: activeStatuses)
        .get();

    return _latest(snapshot);
  }

  Future<RideModel?> getActiveRideForDriver() async {
    final snapshot = await _rides
        .where('driverId', isEqualTo: _user.uid)
        .where('status', whereIn: activeStatuses)
        .get();

    return _latest(snapshot);
  }

  /// A driver takes a ride. Runs in a transaction so two drivers tapping
  /// accept at the same time cannot both win.
  Future<void> acceptRide({
    required String rideId,
    required DriverInfo driver,
  }) async {
    final reference = _rides.doc(rideId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists) {
        throw Exception('This ride no longer exists');
      }

      final currentStatus = RideStatus.fromName(snapshot.data()?['status']);

      if (currentStatus != RideStatus.requested) {
        throw Exception('This ride was already taken');
      }

      transaction.update(reference, {
        'driverId': driver.id,
        'driverName': driver.name,
        'driverPhone': driver.phone,
        'driverVehicle': driver.vehicle,
        'status': RideStatus.accepted.name,
        'acceptedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Moves a ride forward. Used by the driver for arriving / started /
  /// completed, and by either side for cancelled.
  Future<void> updateStatus({
    required String rideId,
    required RideStatus status,
    String? by,
    String? reason,
  }) async {
    final data = <String, dynamic>{
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (status == RideStatus.started) {
      data['startedAt'] = FieldValue.serverTimestamp();
    }

    if (status == RideStatus.completed) {
      data['completedAt'] = FieldValue.serverTimestamp();
    }

    if (status == RideStatus.cancelled) {
      data['cancelledAt'] = FieldValue.serverTimestamp();
      data['cancelledBy'] = by ?? 'unknown';
      data['cancellationReason'] = reason;
    }

    await _rides.doc(rideId).update(data);
  }

  Future<void> cancelRide({
    required String rideId,
    required String by,
    String? reason,
  }) {
    return updateStatus(
      rideId: rideId,
      status: RideStatus.cancelled,
      by: by,
      reason: reason,
    );
  }

  /// Every ride this driver has taken, newest first. Used by the activity,
  /// earnings and wallet screens.
  Stream<List<RideModel>> watchDriverRides() {
    return _rides
        .where('driverId', isEqualTo: _user.uid)
        .snapshots()
        .map(_sortedRides);
  }

  /// Every ride this passenger has requested, newest first.
  Stream<List<RideModel>> watchPassengerRides() {
    return _rides
        .where('passengerId', isEqualTo: _user.uid)
        .snapshots()
        .map(_sortedRides);
  }

  /// The rating the driver gives the passenger once the trip is done.
  /// Written on the ride document, so the passenger side can read it too.
  Future<void> ratePassenger({
    required String rideId,
    required int rating,
    List<String> tags = const [],
  }) async {
    await _rides.doc(rideId).update({
      'driverRating': rating,
      'driverRatingTags': tags,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Name and phone shown to the driver, from `users/{uid}` with the
  /// auth account as the fallback.
  Future<PassengerContact> _passengerContact(User user) async {
    var name = '';
    var phone = user.phoneNumber?.trim() ?? '';

    try {
      final document = await _firestore.collection('users').doc(user.uid).get();
      final data = document.data();

      name = (data?['name'] as String?)?.trim().isNotEmpty == true
          ? (data!['name'] as String).trim()
          : (data?['displayName'] as String?)?.trim() ?? '';

      final storedPhone =
          (data?['phone'] as String?)?.trim() ??
          (data?['phoneNumber'] as String?)?.trim() ??
          '';

      if (storedPhone.isNotEmpty) phone = storedPhone;
    } catch (e) {
      debugPrint('PASSENGER CONTACT READ FAILED: $e');
    }

    if (name.isEmpty) {
      final displayName = user.displayName?.trim() ?? '';

      if (displayName.isNotEmpty) {
        name = displayName;
      } else if (phone.isNotEmpty) {
        name = phone;
      } else {
        name = 'Passenger';
      }
    }

    return PassengerContact(name: name, phone: phone);
  }

  List<RideModel> _sortedRides(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final rides = snapshot.docs.map(RideModel.fromDoc).toList();

    rides.sort((a, b) {
      final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

      return bTime.compareTo(aTime);
    });

    return rides;
  }

  RideModel? _latest(QuerySnapshot<Map<String, dynamic>> snapshot) {
    if (snapshot.docs.isEmpty) return null;

    final rides = snapshot.docs.map(RideModel.fromDoc).toList();

    rides.sort((a, b) {
      final aTime = a.createdAt;
      final bTime = b.createdAt;

      if (aTime == null || bTime == null) return 0;

      return bTime.compareTo(aTime);
    });

    return rides.first;
  }
}

/// The name and phone written onto a ride when the passenger requests it.
class PassengerContact {
  const PassengerContact({required this.name, required this.phone});

  final String name;
  final String phone;
}
