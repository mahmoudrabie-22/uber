import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:uber/features/driver/profile/data/models/driver_profile.dart';
import 'package:uber/features/driver/profile/data/models/vehicle_info.dart';

/// Reads and writes the driver's own `users/{uid}` document: his name,
/// his contact details and his car.
class DriverProfileService {
  DriverProfileService({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  }) : _firestore = firestore,
       _auth = auth;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  User get _user {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    return user;
  }

  DocumentReference<Map<String, dynamic>> get _document =>
      _firestore.collection('users').doc(_user.uid);

  Stream<DriverProfile> watchProfile() {
    return _document.snapshots().map(
      (snapshot) => DriverProfile.fromMap(_user.uid, snapshot.data()),
    );
  }

  Future<DriverProfile> loadProfile() async {
    final snapshot = await _document.get();

    return DriverProfile.fromMap(_user.uid, snapshot.data());
  }

  Future<void> saveVehicle(VehicleInfo vehicle) async {
    await _document.set({
      'vehicle': vehicle.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Marks the "Get started" checklist as finished for this driver.
  Future<void> completeOnboarding() async {
    await _document.set({
      'driverOnboardingDone': true,
      'driverOnboardingDoneAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Fills in a name on the user document when the account has none yet,
  /// so the driver and the passenger always see a name.
  Future<void> ensureName(String name) async {
    if (name.trim().isEmpty) return;

    try {
      await _document.set({
        'name': name.trim(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('DRIVER NAME WRITE FAILED: $e');
    }
  }
}
