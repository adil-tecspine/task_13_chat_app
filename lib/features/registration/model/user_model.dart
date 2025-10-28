import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class for user data that will be stored in Firestore
class UserModel {
  final String name;
  final String email;

  UserModel({
    required this.name,
    required this.email,
  });

  /// Converts the user model to a map for Firestore insertion
  /// Includes default values for imageUrl, online status, and timestamp
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'imageUrl': 'https://picsum.photos/200',
      'online': true,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }
}
