import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../utils/CustomColors.dart';
import '../utils/app_text.dart';
import '../utils/dimens.dart';
import '../utils/string_resources.dart';
import 'custom_avatar_widget.dart';

/// ContactListTileWidget - A reusable list item component for both Contacts and Chats screens
///
/// Supports two modes:
/// - Contact mode: Shows user name and online/offline status
/// - Chat mode: Shows user name, last message preview, and timestamp
///
/// Design specs:
/// - Avatar: 56x56px with online indicator
/// - Gap: 12px between avatar and content
/// - Name: Mulish SemiBold, 14px, #0F1828
/// - Status/Message: Mulish Regular, 12px, #ADB5BD
/// - Timestamp: Mulish Regular, 10px, #A4A4A4
class ContactListTileWidget extends StatelessWidget {
  /// User's name to display
  final String name;

  /// Optional image URL for avatar
  final String? imageUrl;

  /// Whether the user is online (shows green indicator on avatar)
  final bool isOnline;

  /// Whether this is a contact list tile (true) or chat list tile (false)
  final bool isContactListTile;

  /// Last message preview (only used when isContactListTile = false)
  final String? lastMessage;

  /// Message timestamp (only used when isContactListTile = false)
  final DateTime? timestamp;

  /// Callback when tile is tapped
  final VoidCallback? onTap;

  const ContactListTileWidget({
    super.key,
    required this.name,
    this.imageUrl,
    this.isOnline = false,
    this.isContactListTile = true,
    this.lastMessage,
    this.timestamp,
    this.onTap,
  });

  /// Get status text based on online state
  String get _statusText =>
      isOnline ? StringsResource.strOnline : StringsResource.strOffline;

  /// Format timestamp to "dd/M" format (e.g., "13/9")
  String get _formattedTimestamp {
    if (timestamp == null) return '';
    return DateFormat('d/M').format(timestamp!);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
              name: name,
              imageUrl: imageUrl,
              isOnline: isOnline,
              size: 56.0,
            ),

            const SizedBox(width: Dimens.d12),

            // Content (Name + Status/Message)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name row (with optional timestamp for chat mode)
                  if (isContactListTile)
                    _buildContactNameRow()
                  else
                    _buildChatNameRow(),

                  const SizedBox(height: Dimens.d2),

                  // Status or Message row
                  if (isContactListTile)
                    _buildStatusRow()
                  else
                    _buildMessageRow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build name row for contact mode (simple name only)
  Widget _buildContactNameRow() {
    return Text(
      name,
      style: AppText.bodyText1.copyWith(
        color: CustomColors.neutralActive,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Build name row for chat mode (name + timestamp)
  Widget _buildChatNameRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name
        Expanded(
          child: Text(
            name,
            style: AppText.bodyText1.copyWith(
              color: CustomColors.neutralActive,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        const SizedBox(width: Dimens.d2),

        // Timestamp
        if (timestamp != null)
          Text(
            _formattedTimestamp,
            style: AppText.metadata2.copyWith(
              color: CustomColors.neutralWeak,
            ),
            textAlign: TextAlign.right,
          ),
      ],
    );
  }

  /// Build status row for contact mode
  Widget _buildStatusRow() {
    return Text(
      _statusText,
      style: AppText.metadata1.copyWith(
        color: CustomColors.neutralDisabled,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Build message row for chat mode
  Widget _buildMessageRow() {
    return Text(
      lastMessage ?? '',
      style: AppText.metadata1.copyWith(
        color: CustomColors.neutralDisabled,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
