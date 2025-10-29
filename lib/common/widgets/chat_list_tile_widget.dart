import 'package:base_project_flutter_getx/common/utils/CustomColors.dart';
import 'package:base_project_flutter_getx/common/utils/app_text.dart';
import 'package:base_project_flutter_getx/common/utils/dimens.dart';
import 'package:base_project_flutter_getx/common/utils/string_resources.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_avatar_widget.dart';
import 'package:base_project_flutter_getx/features/chat/models/chat_list_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// ChatListTileWidget - A reusable list item component for the Chats screen
///
/// Shows chat preview with:
/// - User avatar with online indicator
/// - User name
/// - Last message preview
/// - Timestamp
/// - Unread message count badge (if any)
///
/// Design specs:
/// - Avatar: 56x56px with online indicator
/// - Gap: 12px between avatar and content
/// - Name: Mulish SemiBold, 14px, #0F1828
/// - Message: Mulish Regular, 12px, #ADB5BD
/// - Timestamp: Mulish Regular, 10px, #A4A4A4
/// - Badge: Brand Color/Background with Brand Color/Dark text
class ChatListTileWidget extends StatelessWidget {
  final ChatListItem chatItem;
  final VoidCallback? onTap;

  const ChatListTileWidget({
    super.key,
    required this.chatItem,
    this.onTap,
  });

  /// Format timestamp based on how recent it is
  String get _formattedTimestamp {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(
      chatItem.lastMessageTimestamp.year,
      chatItem.lastMessageTimestamp.month,
      chatItem.lastMessageTimestamp.day,
    );

    if (messageDate == today) {
      return StringsResource.strToday;
    } else if (messageDate == yesterday) {
      return StringsResource.strYesterday;
    } else {
      // Format as "d/M" (e.g., "17/6")
      return DateFormat('d/M').format(chatItem.lastMessageTimestamp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimens.d0,
          vertical: Dimens.d0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CustomAvatarWidget(
              name: chatItem.contact.name,
              imageUrl: chatItem.contact.imageUrl,
              isOnline: chatItem.contact.online,
              size: 56.0,
            ),

            const SizedBox(width: Dimens.d12),

            // Content (Name, Message, Timestamp, Badge)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and Timestamp row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name
                      Expanded(
                        child: Text(
                          chatItem.contact.name,
                          style: AppText.bodyText1.copyWith(
                            color: CustomColors.neutralActive,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(width: Dimens.d2),

                      // Timestamp
                      Text(
                        _formattedTimestamp,
                        style: AppText.metadata2.copyWith(
                          color: CustomColors.neutralWeak,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),

                  const SizedBox(height: Dimens.d2),

                  // Message and Badge row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Last message
                      Expanded(
                        child: Text(
                          chatItem.lastMessage,
                          style: AppText.metadata1.copyWith(
                            color: CustomColors.neutralDisabled,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(width: Dimens.d2),

                      // Unread badge (only show if unreadCount > 0)
                      if (chatItem.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Dimens.d8,
                            vertical: Dimens.d2,
                          ),
                          decoration: BoxDecoration(
                            color: CustomColors.brandColorBackground,
                            borderRadius: BorderRadius.circular(Dimens.d40),
                          ),
                          child: Text(
                            '${chatItem.unreadCount}',
                            style: AppText.metadata3.copyWith(
                              color: CustomColors.brandColorDark,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
