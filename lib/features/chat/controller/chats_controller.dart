import 'dart:async';

import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:base_project_flutter_getx/features/chat/models/chat_list_item.dart';
import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:cometchat_sdk/cometchat_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class ChatsController extends GetxController {
  final AuthRepository _authRepository;

  final status = RxStatus.empty().obs;
  final chats = <ChatListItem>[].obs;
  final filteredChats = <ChatListItem>[].obs;
  final searchQuery = ''.obs;

  bool _isFetchingChats = false;
  bool _pendingRefresh = false;
  Timer? _refreshDebounce;
  late final String _messageListenerId;

  ChatsController({
    AuthRepository? authRepository,
  }) : _authRepository = authRepository ?? AuthRepository();

  @override
  void onInit() {
    super.onInit();
    _registerMessageListener();
    loadChats();
  }

  @override
  void onClose() {
    _refreshDebounce?.cancel();
    CometChat.removeMessageListener(_messageListenerId);
    super.onClose();
  }

  // Load the chats for the current user
  Future<void> loadChats({bool showLoading = true}) async {
    if (_isFetchingChats) {
      _pendingRefresh = true;
      return;
    }

    try {
      if (showLoading) {
        status.value = RxStatus.loading();
      }

      _isFetchingChats = true;

      // Get current user
      final currentUser = _authRepository.currentUser;
      if (currentUser == null) {
        status.value = RxStatus.error('User not authenticated');
        return;
      }

      final conversationsRequest = (ConversationsRequestBuilder()
            ..limit = ConversationsRequest.defaultLimit
            ..conversationType = ConversationType.user)
          .build();

      late final List<Conversation> conversations;
      try {
        conversations = await conversationsRequest.fetchNext(
          onSuccess: (_) {},
          onError: (CometChatException e) => throw e,
        );
      } on CometChatException catch (e) {
        status.value =
            RxStatus.error(e.message ?? 'Failed to load recent conversations');
        return;
      }

      final chatItems = conversations
          .map(_mapConversationToChatListItem)
          .whereType<ChatListItem>()
          .toList()
        ..sort(
          (a, b) => b.lastMessageTimestamp.compareTo(a.lastMessageTimestamp),
        );

      chats.assignAll(chatItems);

      if (searchQuery.value.isEmpty) {
        filteredChats.assignAll(chatItems);
      } else {
        filterChats(searchQuery.value);
      }

      if (chatItems.isEmpty) {
        status.value = RxStatus.empty();
      } else {
        status.value = RxStatus.success();
      }
    } catch (e) {
      status.value = RxStatus.error(e.toString());
    } finally {
      _isFetchingChats = false;
      if (_pendingRefresh) {
        _pendingRefresh = false;
        Future.microtask(() => loadChats(showLoading: false));
      }
    }
  }

  // Filter chats based on search query
  void filterChats(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredChats.assignAll(chats);
    } else {
      final lowercaseQuery = query.toLowerCase();
      filteredChats.assignAll(
        chats.where((chat) {
          return chat.contact.name.toLowerCase().contains(lowercaseQuery) ||
              chat.lastMessage.toLowerCase().contains(lowercaseQuery);
        }).toList(),
      );
    }
  }

  // Clear search and reset to all chats
  void clearSearch() {
    searchQuery.value = '';
    filteredChats.assignAll(chats);
  }

  // Pull-to-refresh handler
  Future<void> refreshChats() async {
    await loadChats(showLoading: false);
  }

  void _registerMessageListener() {
    _messageListenerId =
        'chats_controller_${DateTime.now().millisecondsSinceEpoch}';
    CometChat.addMessageListener(
      _messageListenerId,
      _ChatsMessageListener(onConversationChanged: _scheduleRefresh),
    );
  }

  void _scheduleRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 400), () {
      loadChats(showLoading: false);
    });
  }

  ChatListItem? _mapConversationToChatListItem(Conversation conversation) {
    if (conversation.conversationType != ConversationType.user) {
      return null;
    }

    final conversationWith = conversation.conversationWith;
    if (conversationWith is! User) {
      return null;
    }

    final BaseMessage? lastMessage = conversation.lastMessage;
    final DateTime timestamp =
        lastMessage?.sentAt ?? conversation.updatedAt ?? DateTime.now();

    final String messagePreview = _buildMessagePreview(lastMessage);

    return ChatListItem(
      contact: Contact.fromCometChatUser(conversationWith),
      lastMessage: messagePreview,
      lastMessageTimestamp: timestamp,
      unreadCount: conversation.unreadMessageCount ?? 0,
    );
  }

  String _buildMessagePreview(BaseMessage? message) {
    if (message == null) {
      return '';
    }

    if (message is TextMessage) {
      return message.text;
    }

    if (message is MediaMessage) {
      final String fileName = message.attachment?.fileName ?? '';
      return fileName.isNotEmpty ? '[Media] $fileName' : '[Media]';
    }

    if (message is CustomMessage) {
      return '[Custom message]';
    }

    return '[Message]';
  }
}

class _ChatsMessageListener with MessageListener {
  _ChatsMessageListener({required this.onConversationChanged});

  final VoidCallback onConversationChanged;

  void _handleChange() => onConversationChanged();

  @override
  void onTextMessageReceived(TextMessage textMessage) => _handleChange();

  @override
  void onMediaMessageReceived(MediaMessage mediaMessage) => _handleChange();

  @override
  void onCustomMessageReceived(CustomMessage customMessage) => _handleChange();

  @override
  void onMessageDeleted(BaseMessage message) => _handleChange();

  @override
  void onMessagesDelivered(MessageReceipt messageReceipt) => _handleChange();

  @override
  void onMessagesRead(MessageReceipt messageReceipt) => _handleChange();

  @override
  void onMessagesReadByAll(MessageReceipt messageReceipt) => _handleChange();
}
