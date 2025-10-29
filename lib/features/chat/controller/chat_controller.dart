import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:base_project_flutter_getx/features/chat/data/chat_repository.dart';
import 'package:base_project_flutter_getx/features/chat/models/message.dart';
import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  final ChatRepository _chatRepository;
  final AuthRepository _authRepository;
  final Contact contact;

  final status = RxStatus.empty().obs;
  final messages = <Message>[].obs;
  final TextEditingController messageController = TextEditingController();

  late final String chatRoomId;
  late final String currentUserId;

  ChatController({
    required this.contact,
    ChatRepository? chatRepository,
    AuthRepository? authRepository,
  })  : _chatRepository = chatRepository ?? ChatRepository(),
        _authRepository = authRepository ?? AuthRepository();

  @override
  void onInit() {
    super.onInit();
    _initializeChat();
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }

  Future<void> _initializeChat() async {
    try {
      status.value = RxStatus.loading();

      // Get current user
      final currentUser = _authRepository.currentUser;
      if (currentUser == null) {
        status.value = RxStatus.error('User not authenticated');
        return;
      }

      currentUserId = currentUser.uid;

      // Get or create chat room
      final chatRoom = await _chatRepository.getOrCreateChatRoom(
        currentUserId,
        contact.id,
      );
      chatRoomId = chatRoom.id;

      // Listen to messages
      _chatRepository.getMessagesStream(chatRoomId).listen(
        (messagesList) {
          messages.assignAll(messagesList);
          status.value = RxStatus.success();

          // Mark messages as read when viewing the chat
          _markMessagesAsRead();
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
      await _chatRepository.sendMessage(
        chatRoomId: chatRoomId,
        senderId: currentUserId,
        receiverId: contact.id,
        message: messageText,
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
      await _chatRepository.markAllMessagesAsRead(chatRoomId, currentUserId);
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
