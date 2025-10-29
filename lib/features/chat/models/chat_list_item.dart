import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:equatable/equatable.dart';

/// Represents a chat item in the chats list
class ChatListItem extends Equatable {
  final Contact contact;
  final String lastMessage;
  final DateTime lastMessageTimestamp;
  final int unreadCount;

  const ChatListItem({
    required this.contact,
    required this.lastMessage,
    required this.lastMessageTimestamp,
    required this.unreadCount,
  });

  // CopyWith method for creating modified copies
  ChatListItem copyWith({
    Contact? contact,
    String? lastMessage,
    DateTime? lastMessageTimestamp,
    int? unreadCount,
  }) {
    return ChatListItem(
      contact: contact ?? this.contact,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTimestamp: lastMessageTimestamp ?? this.lastMessageTimestamp,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  @override
  String toString() {
    return 'ChatListItem(contact: $contact, lastMessage: $lastMessage, lastMessageTimestamp: $lastMessageTimestamp, unreadCount: $unreadCount)';
  }

  @override
  List<Object?> get props {
    return [
      contact,
      lastMessage,
      lastMessageTimestamp,
      unreadCount,
    ];
  }
}
