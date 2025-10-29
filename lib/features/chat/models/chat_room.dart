import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class ChatRoom extends Equatable {
  final String id;
  final List<String> participants;
  final String lastMessage;
  final DateTime lastMessageTimestamp;

  const ChatRoom({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageTimestamp,
  });

  // Factory constructor to create ChatRoom from Firestore document
  factory ChatRoom.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatRoom(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'] ?? '',
      lastMessageTimestamp: _parseTimestamp(data['lastMessageTimestamp']),
    );
  }

  // Factory constructor from JSON
  factory ChatRoom.fromJson(Map<String, dynamic> json, String id) {
    return ChatRoom(
      id: id,
      participants: List<String>.from(json['participants'] ?? []),
      lastMessage: json['lastMessage'] ?? '',
      lastMessageTimestamp: _parseTimestamp(json['lastMessageTimestamp']),
    );
  }

  // Convert ChatRoom to JSON
  Map<String, dynamic> toJson() {
    return {
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageTimestamp': Timestamp.fromDate(lastMessageTimestamp),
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

  // Generate chat room ID from two user IDs (sorted alphabetically)
  static String generateChatRoomId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  // CopyWith method for creating modified copies
  ChatRoom copyWith({
    String? id,
    List<String>? participants,
    String? lastMessage,
    DateTime? lastMessageTimestamp,
  }) {
    return ChatRoom(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTimestamp: lastMessageTimestamp ?? this.lastMessageTimestamp,
    );
  }

  @override
  String toString() {
    return 'ChatRoom(id: $id, participants: $participants, lastMessage: $lastMessage, lastMessageTimestamp: $lastMessageTimestamp)';
  }

  @override
  List<Object?> get props {
    return [
      id,
      participants,
      lastMessage,
      lastMessageTimestamp,
    ];
  }
}
