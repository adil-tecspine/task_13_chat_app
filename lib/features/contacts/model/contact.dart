import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cometchat_sdk/cometchat_sdk.dart' as cometchat;
import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  final String id;
  final String name;
  final String? imageUrl;
  final bool online;
  final DateTime timestamp;
  final DateTime? lastSeen;

  const Contact({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.online,
    required this.timestamp,
    this.lastSeen,
  });

  // Factory constructor to create Contact from Firestore document
  factory Contact.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Contact(
      id: doc.id,
      name: data['name'] ?? '',
      imageUrl: data['imageUrl'],
      online: data['online'] ?? false,
      timestamp: _parseTimestamp(data['timestamp']) ?? DateTime.now(),
      lastSeen: _parseTimestamp(data['lastSeen']),
    );
  }

  // Factory constructor from JSON
  factory Contact.fromJson(Map<String, dynamic> json, String id) {
    return Contact(
      id: id,
      name: json['name'] ?? '',
      imageUrl: json['imageUrl'],
      online: json['online'] ?? false,
      timestamp: _parseTimestamp(json['timestamp']) ?? DateTime.now(),
      lastSeen: _parseTimestamp(json['lastSeen']),
    );
  }

  // Factory constructor from CometChat User
  factory Contact.fromCometChatUser(cometchat.User user) {
    // CometChat's lastActiveAt is already a DateTime
    DateTime? lastSeenDate = user.lastActiveAt;

    // Determine online status based on CometChat's status
    // CometChat uses 'online' and 'offline' strings for status
    final isOnline = user.status?.toLowerCase() == 'online';

    return Contact(
      id: user.uid,
      name: user.name,
      imageUrl: user.avatar,
      online: isOnline,
      timestamp: DateTime.now(), // Use current time as registration timestamp
      lastSeen: lastSeenDate,
    );
  }

  // Convert Contact to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'imageUrl': imageUrl,
      'online': online,
      'timestamp': Timestamp.fromDate(timestamp),
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
    };
  }

  // Helper method to parse timestamp from various formats
  static DateTime? _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) {
      return null;
    } else if (timestamp is Timestamp) {
      return timestamp.toDate();
    } else if (timestamp is DateTime) {
      return timestamp;
    } else {
      return null;
    }
  }

  // CopyWith method for creating modified copies
  Contact copyWith({
    String? id,
    String? name,
    String? imageUrl,
    bool? online,
    DateTime? timestamp,
    DateTime? lastSeen,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      online: online ?? this.online,
      timestamp: timestamp ?? this.timestamp,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  @override
  String toString() {
    return 'Contact(id: $id, name: $name, imageUrl: $imageUrl, online: $online, timestamp: $timestamp, lastSeen: $lastSeen)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Contact &&
        other.id == id &&
        other.name == name &&
        other.imageUrl == imageUrl &&
        other.online == online &&
        other.timestamp == timestamp &&
        other.lastSeen == lastSeen;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        imageUrl.hashCode ^
        online.hashCode ^
        timestamp.hashCode ^
        lastSeen.hashCode;
  }

  @override
  List<Object?> get props {
    return [
      id,
      name,
      imageUrl,
      online,
      timestamp,
      lastSeen,
    ];
  }
}
