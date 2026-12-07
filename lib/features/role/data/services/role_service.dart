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

  DocumentReference<Map<String, dynamic>> get _userDocument =>
      _firestore.collection('users').doc(_user.uid);

  Future<String?> getRole() async {
    final document = await _userDocument.get();

    return document.data()?['role'] as String?;
  }

  Future<void> setRole(String role) async {
    await _userDocument.set({
      'role': role,
      'roleUpdatedAt': FieldValue.serverTimestamp(),
      'roleSelectionPending': false,
    }, SetOptions(merge: true));
  }

  /// Marks the account as waiting for a role choice. This is what makes
  /// the decision survive closing the app: without it, the old check
  /// (sign-in minus creation under 5 minutes) turned a new user into a
  /// passenger forever once he came back an hour later.
  Future<void> markRoleSelectionPending() async {
    await _userDocument.set({
      'roleSelectionPending': true,
      'roleSelectionAskedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// A new account is one that has no role yet and has not made a choice
  /// before. Both facts live in Firestore, so they outlive the app.
  Future<bool> isNewAccount() async {
    final document = await _userDocument.get();
    final data = document.data();

    // Nothing written for this account yet: it was just created.
    if (data == null) return true;

    final role = data['role'];

    if (role is String && role.trim().isNotEmpty) return false;

    // Already asked to choose and has not chosen yet.
    if (data['roleSelectionPending'] == true) return true;

    // Older accounts without a role are existing passengers.
    return false;
  }
}
