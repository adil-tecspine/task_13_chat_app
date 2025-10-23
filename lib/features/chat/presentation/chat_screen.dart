import 'package:flutter/material.dart';

import '../../../common/utils/CustomColors.dart';
import '../../../common/utils/app_text.dart';
import '../../../common/utils/dimens.dart';
import '../../../common/widgets/chat_bubble.dart';
import '../../../common/widgets/chat_message_input_widget.dart';

class ChatMessage {
  const ChatMessage({
    required this.messageId,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    required this.isRead,
  });

  final String messageId;
  final String senderId;
  final String receiverId;
  final String message;
  final DateTime timestamp;
  final bool isRead;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const String _currentUserId = 'user1';

  final TextEditingController _controller = TextEditingController();
  late final List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = <ChatMessage>[
      ChatMessage(
        messageId: '1',
        senderId: 'user2',
        receiverId: _currentUserId,
        message: 'But don\'t worry cause we are all learning here',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        isRead: true,
      ),
      ChatMessage(
        messageId: '2',
        senderId: _currentUserId,
        receiverId: 'user2',
        message: 'But don\'t worry cause we are all learning here',
        timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
        isRead: true,
      ),
      ChatMessage(
        messageId: '3',
        senderId: 'user2',
        receiverId: _currentUserId,
        message:
            'Advertising is a marketing communication that employs an openly sponsored, non-personal message to promote or sell a product, service or idea. Sponsors of advertising are typically businesses wishing to promote their products or services. Advertising is differentiated from public relations in that an advertiser pays for and has control over the message. It differs from personal selling in that the message is non-personal, i.e., not directed to a particular individual.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
        isRead: true,
      ),
      ChatMessage(
        messageId: '4',
        senderId: _currentUserId,
        receiverId: 'user2',
        message:
            'Advertising is a marketing communication that employs an openly sponsored, non-personal message to promote or sell a product, service or idea. Sponsors of advertising are typically businesses wishing to promote their products or services. Advertising is differentiated from public relations in that an advertiser pays for and has control over the message. It differs from personal selling in that the message is non-personal, i.e., not directed to a particular individual.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
        isRead: false,
      ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSendMessage(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }
    setState(() {
      _messages.add(
        ChatMessage(
          messageId: DateTime.now().millisecondsSinceEpoch.toString(),
          senderId: _currentUserId,
          receiverId: 'user2',
          message: trimmed,
          timestamp: DateTime.now(),
          isRead: false,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.neutralWhite,
      appBar: AppBar(
        backgroundColor: CustomColors.brandColorDefault,
        elevation: 0,
        title: Text(
          'Chat',
          style: AppText.heading2.copyWith(
            color: CustomColors.neutralWhite,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: Dimens.d12),
              itemBuilder: (context, index) {
                final message = _messages[index];
                final bool isCurrentUser = message.senderId == _currentUserId;
                return ChatBubble(
                  message: message.message,
                  timestamp: message.timestamp,
                  isCurrentUser: isCurrentUser,
                  isRead: isCurrentUser ? message.isRead : false,
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: Dimens.d4),
              itemCount: _messages.length,
            ),
          ),
          ChatMessageInputWidget(
            controller: _controller,
            onSendMessage: _handleSendMessage,
          ),
        ],
      ),
    );
  }
}
