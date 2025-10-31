import 'package:base_project_flutter_getx/features/chat/data/comet_chat_repository.dart';
import 'package:base_project_flutter_getx/features/chat/models/message.dart';
import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  final CometChatRepository _cometChatRepository;
  final Contact contact;

  final status = RxStatus.empty().obs;
  final messages = <Message>[].obs;
  final TextEditingController messageController = TextEditingController();

  late final String currentUserId;

  ChatController({
    required this.contact,
    CometChatRepository? cometChatRepository,
  }) : _cometChatRepository = cometChatRepository ?? CometChatRepository();

  @override
  void onInit() {
    super.onInit();
    _initializeChat();
  }

  @override
  void onClose() {
    messageController.dispose();
    _cometChatRepository.dispose();
    super.onClose();
  }

  Future<void> _initializeChat() async {
    try {
      status.value = RxStatus.loading();

      // Get current user from CometChat
      final cometChatUser = await _cometChatRepository.getLoggedInUser();
      if (cometChatUser == null) {
        status.value = RxStatus.error('User not logged in to CometChat');
        return;
      }

      currentUserId = cometChatUser.uid;

      // Listen to messages for this contact
      _cometChatRepository.getMessagesStream(contact.id).listen(
        (messagesList) {
          messages.assignAll(messagesList);
          status.value = RxStatus.success();

          // Mark messages as read when viewing the chat
          final hasUnreadFromContact = messagesList.any(
            (message) => !message.read && message.senderId == contact.id,
          );

          if (hasUnreadFromContact) {
            _markMessagesAsRead();
          }
        },
        onError: (error) {
          status.value = RxStatus.error(error.toString());
        },
      );
    } catch (e) {
      status.value = RxStatus.error(e.toString());
    }
  }

  /// Send a message
  Future<void> sendMessage() async {
    final messageText = messageController.text.trim();
    if (messageText.isEmpty) return;

    try {
      await _cometChatRepository.sendMessage(
        receiverUid: contact.id,
        messageText: messageText,
      );

      // Clear the input field
      messageController.clear();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send message: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Mark all unread messages as read
  Future<void> _markMessagesAsRead() async {
    try {
      await _cometChatRepository.markAllMessagesAsRead(contact.id);
    } catch (e) {
      // Silently fail, not critical
      debugPrint('Failed to mark messages as read: $e');
    }
  }

  /// Check if a message is from the current user
  bool isCurrentUserMessage(Message message) {
    return message.senderId == currentUserId;
  }
}
