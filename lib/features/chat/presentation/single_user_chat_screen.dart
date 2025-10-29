import 'package:base_project_flutter_getx/common/utils/CustomColors.dart';
import 'package:base_project_flutter_getx/common/utils/app_text.dart';
import 'package:base_project_flutter_getx/common/utils/dimens.dart';
import 'package:base_project_flutter_getx/common/utils/string_path.dart';
import 'package:base_project_flutter_getx/common/utils/string_resources.dart';
import 'package:base_project_flutter_getx/common/widgets/chat_bubble.dart';
import 'package:base_project_flutter_getx/common/widgets/chat_message_input_widget.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_app_bar.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_divider_widget.dart';
import 'package:base_project_flutter_getx/features/chat/controller/chat_controller.dart';
import 'package:base_project_flutter_getx/features/contacts/model/contact.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SingleUserChatScreen extends StatelessWidget {
  final Contact contact;

  const SingleUserChatScreen({
    super.key,
    required this.contact,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ChatController(contact: contact),
      tag: contact.id,
    );

    return Scaffold(
      backgroundColor: CustomColors.neutralOffWhite,
      appBar: CustomAppBar(
        title: contact.name,
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: SizedBox(
            width: Dimens.d24,
            height: Dimens.d24,
            child: SvgPicture.asset(
              StringPath.pathChevronLeft,
              colorFilter: const ColorFilter.mode(
                CustomColors.neutralActive,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.status.value.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.status.value.isError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  StringsResource.strError,
                  style: AppText.subheading1.copyWith(
                    color: CustomColors.accentDanger,
                  ),
                ),
                const SizedBox(height: Dimens.d8),
                Text(
                  controller.status.value.errorMessage ?? 'Unknown error',
                  style: AppText.bodyText2.copyWith(
                    color: CustomColors.neutralBody,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Messages List
            Expanded(
              child: Obx(() {
                final messagesList = controller.messages;

                if (messagesList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          StringsResource.strNoMessagesYet,
                          style: AppText.subheading1.copyWith(
                            color: CustomColors.neutralDisabled,
                          ),
                        ),
                        const SizedBox(height: Dimens.d8),
                        Text(
                          StringsResource.strStartConversation,
                          style: AppText.bodyText2.copyWith(
                            color: CustomColors.neutralBody,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.only(
                    top: Dimens.d16,
                    bottom: Dimens.d16,
                  ),
                  itemCount:
                      messagesList.length + _countDateDividers(messagesList),
                  itemBuilder: (context, index) {
                    // Build list with date dividers (reversed)
                    final totalItems =
                        messagesList.length + _countDateDividers(messagesList);
                    final reversedIndex = totalItems - 1 - index;
                    return _buildMessageWithDivider(
                      context,
                      messagesList,
                      reversedIndex,
                      controller,
                    );
                  },
                );
              }),
            ),

            // Message Input
            ChatMessageInputWidget(
              controller: controller.messageController,
              hintText: StringsResource.strTypeAMessage,
              onSendMessage: (_) => controller.sendMessage(),
            ),
          ],
        );
      }),
    );
  }

  /// Count how many date dividers are needed
  int _countDateDividers(List messagesList) {
    if (messagesList.isEmpty) return 0;

    int count = 0;
    DateTime? lastDate;

    for (var message in messagesList) {
      final messageDate = DateTime(
        message.timestamp.year,
        message.timestamp.month,
        message.timestamp.day,
      );

      if (lastDate == null || messageDate != lastDate) {
        count++;
        lastDate = messageDate;
      }
    }

    return count;
  }

  /// Build message item with date divider if needed
  Widget _buildMessageWithDivider(
    BuildContext context,
    List messagesList,
    int visualIndex,
    ChatController controller,
  ) {
    // Calculate actual message index accounting for dividers
    int messageIndex = 0;
    int currentVisualIndex = 0;
    DateTime? lastDate;

    for (int i = 0; i < messagesList.length; i++) {
      final message = messagesList[i];
      final messageDate = DateTime(
        message.timestamp.year,
        message.timestamp.month,
        message.timestamp.day,
      );

      // Check if we need a date divider before this message
      if (lastDate == null || messageDate != lastDate) {
        if (currentVisualIndex == visualIndex) {
          // Return date divider
          return _buildDateDivider(messageDate);
        }
        currentVisualIndex++;
        lastDate = messageDate;
      }

      // Check if this is the requested visual index
      if (currentVisualIndex == visualIndex) {
        messageIndex = i;
        break;
      }
      currentVisualIndex++;
    }

    // Return the message bubble
    final message = messagesList[messageIndex];
    final isCurrentUser = controller.isCurrentUserMessage(message);

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimens.d4),
      child: ChatBubble(
        message: message.message,
        timestamp: message.timestamp,
        isCurrentUser: isCurrentUser,
        isRead: isCurrentUser ? message.read : false,
      ),
    );
  }

  /// Build a date divider
  Widget _buildDateDivider(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    String dateText;
    if (messageDate == today) {
      dateText = StringsResource.strToday;
    } else if (messageDate == yesterday) {
      dateText = StringsResource.strYesterday;
    } else {
      // Format as "Sat, 17/10"
      dateText = DateFormat('EEE, d/M').format(date);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimens.d16,
        vertical: Dimens.d12,
      ),
      child: CustomDividerWidget.withText(
        text: dateText,
        spacing: Dimens.d16,
      ),
    );
  }
}
