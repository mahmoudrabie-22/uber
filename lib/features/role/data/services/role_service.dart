import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RoleService {
  final FirebaseFirestore _firestore;

  final FirebaseAuth _auth;

  RoleService({required FirebaseFirestore firestore, required FirebaseAuth auth})
    : _firestore = firestore,
      _auth = auth;

  User get _user {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    return user;
  }

  Future<String?> getRole() async {
    final document = await _firestore
        .collection('users')
        .doc(_user.uid)
        .get();

    return document.data()?['role'] as String?;
  }

  Future<void> setRole(String role) async {
    await _firestore.collection('users').doc(_user.uid).set({
      'role': role,
      'roleUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // An account created moments ago is still in registration
  // and gets to pick a role. Older accounts without a role
  // are existing passengers.
  bool isNewAccount() {
    final metadata = _user.metadata;

    final creationTime = metadata.creationTime;

    final lastSignInTime = metadata.lastSignInTime;

    if (creationTime == null || lastSignInTime == null) {
      return false;
    }

    return lastSignInTime.difference(creationTime).inMinutes < 5;
  }
}
