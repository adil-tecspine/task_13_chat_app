import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  final String id;
  final String name;
  final String? imageUrl;
  final bool online;
  final DateTime timestamp;

  const Contact({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.online,
    required this.timestamp,
  });

  // Factory constructor to create Contact from Firestore document
  factory Contact.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Contact(
      id: doc.id,
      name: data['name'] ?? '',
      imageUrl: data['imageUrl'],
      online: data['online'] ?? false,
      timestamp: _parseTimestamp(data['timestamp']),
    );
  }

  // Factory constructor from JSON
  factory Contact.fromJson(Map<String, dynamic> json, String id) {
    return Contact(
      id: id,
      name: json['name'] ?? '',
      imageUrl: json['imageUrl'],
      online: json['online'] ?? false,
      timestamp: _parseTimestamp(json['timestamp']),
    );
  }

  // Convert Contact to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'imageUrl': imageUrl,
      'online': online,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  // Helper method to parse timestamp from various formats
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) {
      return DateTime.now();
    } else if (timestamp is Timestamp) {
      return timestamp.toDate();
    } else if (timestamp is DateTime) {
      return timestamp;
    } else {
      return DateTime.now();
    }
  }

  // CopyWith method for creating modified copies
  Contact copyWith({
    String? id,
    String? name,
    String? imageUrl,
    bool? online,
    DateTime? timestamp,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      online: online ?? this.online,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'Contact(id: $id, name: $name, imageUrl: $imageUrl, online: $online, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Contact &&
        other.id == id &&
        other.name == name &&
        other.imageUrl == imageUrl &&
        other.online == online &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        imageUrl.hashCode ^
        online.hashCode ^
        timestamp.hashCode;
  }

  @override
  List<Object?> get props {
    return [
      id,
      name,
      imageUrl,
      online,
      timestamp,
    ];
  }
}
