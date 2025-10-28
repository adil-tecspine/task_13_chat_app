import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../model/user_model.dart';

/// Repository class for handling user registration and Firestore operations
class RegistrationRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  RegistrationRepository._internal(this._firestore, this._auth);

  static final RegistrationRepository instance =
      RegistrationRepository._internal(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );

  factory RegistrationRepository() => instance;

  /// Adds a new user to the Firestore 'users' collection
  /// Uses the current authenticated user's ID as the document ID
  Future<void> addUserToFirestore(UserModel user) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found');
    }

    await _firestore.collection('users').doc(currentUser.uid).set(user.toMap());
  }
}
