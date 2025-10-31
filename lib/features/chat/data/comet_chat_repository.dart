import 'dart:async';
import 'dart:developer';

import 'package:base_project_flutter_getx/features/chat/models/message.dart';
import 'package:base_project_flutter_getx/network/service/comet_chat_service.dart';
import 'package:cometchat_sdk/cometchat_sdk.dart';

/// Repository for managing chat data using CometChat SDK
///
/// This repository handles:
/// - Real-time message receiving via MessageListener
/// - Sending messages
/// - Fetching message history
/// - Marking messages as read
class CometChatRepository with MessageListener {
  final CometChatService _cometChatService;
  final String _listenerID;

  // Stream controller for messages
  final Map<String, StreamController<List<Message>>> _messageControllers = {};

  // Store messages by receiver ID (for one-on-one chats)
  final Map<String, List<BaseMessage>> _messageCache = {};
  final Map<String, bool> _isMarkingRead = {};

  String? _currentUserId;

  CometChatRepository({
    CometChatService? cometChatService,
    String? listenerID,
  })  : _cometChatService = cometChatService ?? CometChatService(),
        _listenerID = listenerID ?? 'chat_repository_listener' {
    _initializeMessageListener();
  }

  /// Initialize the CometChat message listener
  void _initializeMessageListener() {
    CometChat.addMessageListener(_listenerID, this);
  }

  // Override MessageListener methods
  @override
  void onTextMessageReceived(TextMessage textMessage) {
    log("✅ Real-time text message received: ${textMessage.text}");
    _handleIncomingMessage(textMessage);
  }

  @override
  void onMediaMessageReceived(MediaMessage mediaMessage) {
    log("✅ Real-time media message received");
    _handleIncomingMessage(mediaMessage);
  }

  @override
  void onCustomMessageReceived(CustomMessage customMessage) {
    log("✅ Real-time custom message received");
    _handleIncomingMessage(customMessage);
  }

  @override
  void onInteractiveMessageReceived(InteractiveMessage message) {
    log("✅ Real-time interactive message received");
    _handleIncomingMessage(message);
  }

  @override
  void onMessagesRead(MessageReceipt messageReceipt) {
    log("👁️ Message read receipt received for id: ${messageReceipt.messageId}");
    _handleMessageReadReceipt(messageReceipt);
  }

  @override
  void onMessagesReadByAll(MessageReceipt messageReceipt) {
    log("👁️ Message read-by-all receipt received for id: ${messageReceipt.messageId}");
    _handleMessageReadReceipt(messageReceipt);
  }

  @override
  void onMessageDeleted(BaseMessage message) {
    log("🗑️ Message deleted");
    _handleMessageDeleted(message);
  }

  /// Handle incoming real-time messages
  void _handleIncomingMessage(BaseMessage message) {
    String otherUserId = '';

    if (message.sender?.uid != null) {
      otherUserId = message.sender!.uid;
    }

    if (message.receiverType == CometChatReceiverType.user) {
      // For received messages, use sender's UID
      if (otherUserId.isNotEmpty) {
        if (_messageCache.containsKey(otherUserId)) {
          // Check if message already exists
          final existingIndex = _messageCache[otherUserId]!.indexWhere(
            (msg) => msg.id == message.id,
          );

          if (existingIndex != -1) {
            // Update existing message
            _messageCache[otherUserId]![existingIndex] = message;
          } else {
            // Add new message
            _messageCache[otherUserId]!.add(message);
          }

          // Sort by timestamp
          _messageCache[otherUserId]!.sort((a, b) {
            final aSentAt = a.sentAt is int ? a.sentAt as int : 0;
            final bSentAt = b.sentAt is int ? b.sentAt as int : 0;
            return aSentAt.compareTo(bSentAt);
          });

          _updateStream(otherUserId);
        }
      }
    }
  }

  /// Handle read receipts to update message read status in cache and streams
  void _handleMessageReadReceipt(MessageReceipt messageReceipt) {
    final int messageId = messageReceipt.messageId;
    if (messageId == 0) {
      return;
    }

    final Set<String> conversationsToRefresh = <String>{};

    _messageCache.forEach((conversationId, messageList) {
      final messageIndex = messageList.indexWhere((msg) => msg.id == messageId);
      if (messageIndex != -1) {
        final BaseMessage cachedMessage = messageList[messageIndex];
        cachedMessage.readAt = messageReceipt.readAt ?? DateTime.now();
        if (cachedMessage.deliveredAt == null &&
            messageReceipt.deliveredAt != null) {
          cachedMessage.deliveredAt = messageReceipt.deliveredAt;
        }
        messageList[messageIndex] = cachedMessage;
        conversationsToRefresh.add(conversationId);
      }
    });

    for (final conversationId in conversationsToRefresh) {
      _updateStream(conversationId);
    }
  }

  /// Handle deleted messages
  void _handleMessageDeleted(BaseMessage message) {
    String otherUserId = '';

    if (message.sender?.uid != null) {
      otherUserId = message.sender!.uid;
    }

    if (_messageCache.containsKey(otherUserId)) {
      _messageCache[otherUserId]!.removeWhere((msg) => msg.id == message.id);
      _updateStream(otherUserId);
    }
  }

  /// Update the stream with current messages
  void _updateStream(String otherUserId) {
    if (_messageControllers.containsKey(otherUserId)) {
      final messages = _convertToMessageList(_messageCache[otherUserId] ?? []);
      _messageControllers[otherUserId]!.add(messages);
    }
  }

  /// Get messages stream for a specific user conversation
  /// [otherUserId] - The UID of the other user in the conversation
  Stream<List<Message>> getMessagesStream(String otherUserId) {
    // Create a stream controller if it doesn't exist
    if (!_messageControllers.containsKey(otherUserId)) {
      _messageControllers[otherUserId] =
          StreamController<List<Message>>.broadcast();
      _messageCache[otherUserId] = [];

      // Load initial message history
      _loadMessageHistory(otherUserId);
    }

    return _messageControllers[otherUserId]!.stream;
  }

  /// Load message history for a user
  Future<void> _loadMessageHistory(String otherUserId) async {
    try {
      const int limit = 50;

      final messagesRequest = (MessagesRequestBuilder()
            ..uid = otherUserId
            ..limit = limit)
          .build();

      messagesRequest.fetchPrevious(
        onSuccess: (List<BaseMessage> messages) {
          log("✅ Loaded ${messages.length} messages for user: $otherUserId");

          // Sort messages by timestamp (ascending)
          messages.sort((a, b) {
            final aSentAt = a.sentAt is int ? a.sentAt as int : 0;
            final bSentAt = b.sentAt is int ? b.sentAt as int : 0;
            return aSentAt.compareTo(bSentAt);
          });

          _messageCache[otherUserId] = messages;
          _updateStream(otherUserId);

          // Mark messages as read
          _markCometChatMessagesAsRead(otherUserId);
        },
        onError: (CometChatException e) {
          log("❌ Error loading message history: ${e.message}");
          // Still emit empty list on error
          _updateStream(otherUserId);
        },
      );
    } catch (e) {
      log("❌ Error loading message history: $e");
      // Still emit empty list on error
      _updateStream(otherUserId);
    }
  }

  Future<String?> _ensureCurrentUserId() async {
    if (_currentUserId != null) {
      return _currentUserId;
    }

    final user = await _cometChatService.getLoggedInUser();
    if (user != null) {
      _currentUserId = user.uid;
    }
    return _currentUserId;
  }

  /// Send a text message to a user
  /// [receiverUid] - The UID of the receiver
  /// [messageText] - The text content of the message
  Future<void> sendMessage({
    required String receiverUid,
    required String messageText,
  }) async {
    final completer = Completer<void>();

    try {
      final textMessage = TextMessage(
        text: messageText,
        receiverUid: receiverUid,
        receiverType: CometChatReceiverType.user,
        type: CometChatMessageType.text,
      );

      CometChat.sendMessage(
        textMessage,
        onSuccess: (TextMessage sentMessage) {
          log("✅ Message sent successfully: ${sentMessage.text}");

          // Add sent message to cache
          if (_messageCache.containsKey(receiverUid)) {
            _messageCache[receiverUid]!.add(sentMessage);
            _messageCache[receiverUid]!.sort((a, b) {
              final aSentAt = a.sentAt is int ? a.sentAt as int : 0;
              final bSentAt = b.sentAt is int ? b.sentAt as int : 0;
              return aSentAt.compareTo(bSentAt);
            });
            _updateStream(receiverUid);
          }
          completer.complete();
        },
        onError: (CometChatException e) {
          log("❌ Error sending message: ${e.message}");
          completer.completeError(e);
        },
      );

      return completer.future;
    } catch (e) {
      log("❌ Error sending message: $e");
      rethrow;
    }
  }

  /// Mark all messages as read for a specific user conversation
  /// [otherUserId] - The UID of the other user
  Future<void> markAllMessagesAsRead(String otherUserId) async {
    try {
      await _markCometChatMessagesAsRead(otherUserId);
      log("✅ Marked all messages as read for user: $otherUserId");
    } catch (e) {
      log("❌ Error marking messages as read: $e");
    }
  }

  /// Mark messages as read in CometChat
  Future<void> _markCometChatMessagesAsRead(String otherUserId) async {
    try {
      final currentUserId = await _ensureCurrentUserId();
      if (currentUserId == null) {
        log("❌ Unable to mark messages read: no logged-in user");
        return;
      }

      final conversationMessages = _messageCache[otherUserId];
      if (conversationMessages == null || conversationMessages.isEmpty) {
        return;
      }

      final bool hasUnread = conversationMessages.any((message) {
        final senderId = message.sender?.uid;
        final isIncomingMessage = senderId != null && senderId == otherUserId;
        final isForCurrentUser = message.receiverUid == currentUserId;
        return isIncomingMessage && isForCurrentUser && message.readAt == null;
      });

      if (!hasUnread) {
        return;
      }

      if (_isMarkingRead[otherUserId] == true) {
        return;
      }

      _isMarkingRead[otherUserId] = true;

      BaseMessage? lastUnread;
      for (final message in conversationMessages.reversed) {
        final senderId = message.sender?.uid;
        final isIncomingMessage = senderId != null && senderId == otherUserId;
        final isForCurrentUser = message.receiverUid == currentUserId;
        if (isIncomingMessage && isForCurrentUser) {
          lastUnread = message;
          break;
        }
      }

      if (lastUnread == null) {
        _isMarkingRead.remove(otherUserId);
        return;
      }

      final completer = Completer<void>();

      CometChat.markAsRead(
        lastUnread,
        onSuccess: (dynamic success) {
          log("✅ Marked messages as read for: $otherUserId");
          completer.complete();
        },
        onError: (CometChatException e) {
          log("❌ Error in markAsRead: ${e.message}");
          completer.complete();
        },
      );

      await completer.future;
    } catch (e) {
      log("❌ Error in markAsRead: $e");
    } finally {
      _isMarkingRead.remove(otherUserId);
    }
  }

  /// Load more messages (pagination)
  /// [otherUserId] - The UID of the other user
  /// [lastMessageId] - The ID of the last message to fetch messages before it
  Future<List<Message>> loadMoreMessages(
      String otherUserId, int lastMessageId) async {
    final completer = Completer<List<Message>>();

    try {
      const int limit = 30;

      final messagesRequest = (MessagesRequestBuilder()
            ..uid = otherUserId
            ..limit = limit
            ..messageId = lastMessageId)
          .build();

      messagesRequest.fetchPrevious(
        onSuccess: (List<BaseMessage> messages) {
          log("✅ Loaded ${messages.length} more messages for user: $otherUserId");

          // Add to cache at the beginning (older messages)
          if (_messageCache.containsKey(otherUserId)) {
            _messageCache[otherUserId]!.insertAll(0, messages);
            _updateStream(otherUserId);
          }

          completer.complete(_convertToMessageList(messages));
        },
        onError: (CometChatException e) {
          log("❌ Error loading more messages: ${e.message}");
          completer.complete([]);
        },
      );

      return completer.future;
    } catch (e) {
      log("❌ Error loading more messages: $e");
      return [];
    }
  }

  /// Get unread message count for a specific user
  Future<int> getUnreadMessageCount(String otherUserId) async {
    final completer = Completer<int>();

    try {
      CometChat.getUnreadMessageCount(
        onSuccess: (Map<String, Map<String, int>> map) {
          final userMap = map['user'];
          final count = userMap?[otherUserId] ?? 0;
          completer.complete(count);
        },
        onError: (CometChatException e) {
          log("❌ Error getting unread count: ${e.message}");
          completer.complete(0);
        },
      );

      return completer.future;
    } catch (e) {
      log("❌ Error getting unread count: $e");
      return 0;
    }
  }

  /// Convert CometChat BaseMessage list to our Message model list
  List<Message> _convertToMessageList(List<BaseMessage> baseMessages) {
    return baseMessages.map((baseMessage) {
      return _convertToMessage(baseMessage);
    }).toList();
  }

  /// Convert a single CometChat BaseMessage to our Message model
  Message _convertToMessage(BaseMessage baseMessage) {
    String messageText = '';

    if (baseMessage is TextMessage) {
      messageText = baseMessage.text;
    } else if (baseMessage is MediaMessage) {
      messageText = baseMessage.attachment?.fileName ?? '[Media]';
    } else if (baseMessage is CustomMessage) {
      messageText = '[Custom Message]';
    } else {
      messageText = '[Message]';
    }

    // Get current user to determine sender/receiver
    final currentUserId = baseMessage.receiverUid;
    final senderId = baseMessage.sender?.uid ?? '';

    // Determine if this is a sent or received message
    bool isReceived = baseMessage.receiverUid != senderId;

    // Parse timestamp
    final sentAtValue = baseMessage.sentAt;
    final timestamp = sentAtValue is int
        ? DateTime.fromMillisecondsSinceEpoch((sentAtValue as int) * 1000)
        : DateTime.now();

    // Check if message is read
    final isRead = baseMessage.readAt != null;

    return Message(
      id: baseMessage.id.toString(),
      senderId: senderId,
      receiverId: isReceived ? baseMessage.receiverUid : currentUserId,
      message: messageText,
      timestamp: timestamp,
      read: isRead,
    );
  }

  /// Get the current logged-in user
  Future<User?> getLoggedInUser() async {
    final user = await _cometChatService.getLoggedInUser();
    if (user != null) {
      _currentUserId = user.uid;
    }
    return user;
  }

  /// Dispose resources
  void dispose() {
    // Close all stream controllers
    for (var controller in _messageControllers.values) {
      controller.close();
    }
    _messageControllers.clear();
    _messageCache.clear();
    _isMarkingRead.clear();
    _currentUserId = null;

    // Remove message listener
    CometChat.removeMessageListener(_listenerID);

    log("🧹 CometChatRepository disposed");
  }
}
