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
  /// Includes default values for imageUrl (randomly), online status, and timestamp
  Map<String, dynamic> toMap() {
    final map = {
      'name': name,
      'email': email,
      'online': true,
      'timestamp': FieldValue.serverTimestamp(),
      'lastSeen': FieldValue.serverTimestamp(),
    };

    // Randomly include imageUrl (50% chance)
    if (DateTime.now().millisecondsSinceEpoch % 2 == 0) {
      final randomImageId = DateTime.now().millisecondsSinceEpoch % 50 + 1;
      map['imageUrl'] = 'https://i.pravatar.cc/300?img=$randomImageId';
    }

    return map;
  }
}
