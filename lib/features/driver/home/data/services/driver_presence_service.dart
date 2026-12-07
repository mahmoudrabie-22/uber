import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/features/driver/profile/data/models/vehicle_info.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// Writes the driver's presence to `drivers/{uid}`: online state and
/// position. This is what lets the passenger side (and a future matching
/// screen) know where the driver is.
class DriverPresenceService {
  DriverPresenceService({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  }) : _firestore = firestore,
       _auth = auth;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const String collection = 'drivers';

  User get _user {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    return user;
  }

  DocumentReference<Map<String, dynamic>> get _myDocument =>
      _firestore.collection(collection).doc(_user.uid);

  Future<Map<String, dynamic>?> getPresence() async {
    final snapshot = await _myDocument.get();

    return snapshot.data();
  }

  /// Reads the driver's display name and phone once, so accepting a ride
  /// does not need an extra read per request.
  Future<DriverInfo> loadProfile() async {
    final user = _user;

    var name = user.displayName?.trim() ?? '';
    var phone = user.phoneNumber?.trim() ?? '';
    var vehicle = VehicleInfo.empty;

    try {
      final document = await _firestore.collection('users').doc(user.uid).get();
      final data = document.data();

      final storedName =
          data?['name'] as String? ?? data?['displayName'] as String?;

      vehicle = VehicleInfo.fromValue(data?['vehicle']);
      final storedPhone = data?['phone'] as String? ?? data?['phoneNumber'] as String?;

      if (storedName != null && storedName.trim().isNotEmpty) {
        name = storedName.trim();
      }

      if (storedPhone != null && storedPhone.trim().isNotEmpty) {
        phone = storedPhone.trim();
      }
    } catch (e) {
      debugPrint('DRIVER PROFILE READ FAILED: $e');
    }

    if (name.isEmpty) name = 'Driver';
    if (phone.isEmpty) phone = '';

    return DriverInfo(
      id: user.uid,
      name: name,
      phone: phone,
      vehicle: vehicle.display,
    );
  }

  /// Online / offline toggle. Written with merge so the rest of the
  /// document (name, vehicle, position) stays untouched.
  Future<void> setOnline({required bool isOnline, DriverInfo? driver}) async {
    await _myDocument.set({
      'uid': _user.uid,
      'isOnline': isOnline,
      'updatedAt': FieldValue.serverTimestamp(),
      if (driver != null) 'name': driver.name,
      if (driver != null) 'phone': driver.phone,
      if (driver != null) 'vehicle': driver.vehicle,
    }, SetOptions(merge: true));
  }

  Future<void> updateLocation({
    required LatLng location,
    String? address,
  }) async {
    await _myDocument.set({
      'uid': _user.uid,
      'location': {
        'latitude': location.latitude,
        'longitude': location.longitude,
        'address': address ?? '',
      },
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
