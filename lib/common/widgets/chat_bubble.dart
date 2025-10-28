import 'package:base_project_flutter_getx/common/widgets/custom_divider_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../utils/CustomColors.dart';
import '../utils/app_text.dart';
import '../utils/dimens.dart';
import '../utils/string_path.dart';
import '../utils/string_resources.dart';

class ChatBubble extends StatefulWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.timestamp,
    required this.isCurrentUser,
    this.isRead = false,
    this.collapsedMaxLines = 6,
    this.maxWidthFactor = 0.75,
  });

  final String message;
  final DateTime timestamp;
  final bool isCurrentUser;
  final bool isRead;
  final int collapsedMaxLines;
  final double maxWidthFactor;

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  bool _isExpanded = false;

  void _handleExpand() {
    if (!_isExpanded) {
      setState(() {
        _isExpanded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCurrentUser = widget.isCurrentUser;
    final double maxBubbleWidth =
        MediaQuery.sizeOf(context).width * widget.maxWidthFactor;
    const EdgeInsets bubblePadding = EdgeInsets.symmetric(
      horizontal: Dimens.d12,
      vertical: Dimens.d8,
    );
    final TextStyle messageStyle = AppText.bodyText2.copyWith(
      color: isCurrentUser
          ? CustomColors.neutralWhite
          : CustomColors.neutralActive,
    );
    final TextStyle metadataStyle = AppText.metadata2.copyWith(
      color: isCurrentUser
          ? CustomColors.neutralWhite
          : CustomColors.neutralDisabled,
    );
    final Color bubbleColor = isCurrentUser
        ? CustomColors.brandColorDefault
        : CustomColors.neutralOffWhite;

    final BorderRadius bubbleRadius = BorderRadius.only(
      topLeft: const Radius.circular(Dimens.d16),
      topRight: const Radius.circular(Dimens.d16),
      bottomLeft: Radius.circular(isCurrentUser ? Dimens.d16 : Dimens.d4),
      bottomRight: Radius.circular(isCurrentUser ? Dimens.d4 : Dimens.d16),
    );

    final localeName = Localizations.localeOf(context).toString();
    final String formattedTime =
        DateFormat('HH.mm', localeName).format(widget.timestamp.toLocal());
    final String metadataText = isCurrentUser
        ? widget.isRead
            ? '$formattedTime · ${StringsResource.strRead}'
            : '$formattedTime · ${StringsResource.strNotRead}'
        : formattedTime;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimens.d16,
        vertical: Dimens.d4,
      ),
      child: Column(
        crossAxisAlignment:
            isCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Align(
            alignment:
                isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double contentWidth =
                      constraints.maxWidth - bubblePadding.horizontal;

                  final TextPainter collapsedPainter = TextPainter(
                    text: TextSpan(
                      text: widget.message,
                      style: messageStyle,
                    ),
                    maxLines: widget.collapsedMaxLines,
                    textDirection: Directionality.of(context),
                  )..layout(maxWidth: contentWidth);

                  final bool isOverflowing = collapsedPainter.didExceedMaxLines;

                  return Container(
                    decoration: BoxDecoration(
                      color: bubbleColor,
                      borderRadius: bubbleRadius,
                    ),
                    padding: bubblePadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.message,
                          style: messageStyle,
                          maxLines:
                              _isExpanded ? null : widget.collapsedMaxLines,
                          overflow: _isExpanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                        ),
                        if (!_isExpanded && isOverflowing) ...[
                          const SizedBox(height: Dimens.d8),
                          const CustomDividerWidget.lineOnly(
                              color: CustomColors.neutralLine),
                          const SizedBox(height: Dimens.d4),
                          GestureDetector(
                            onTap: _handleExpand,
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  StringsResource.strSeeAll,
                                  style: AppText.metadata1.copyWith(
                                    color: isCurrentUser
                                        ? CustomColors.neutralWhite
                                        : CustomColors.neutralActive,
                                  ),
                                ),
                                SvgPicture.asset(
                                  StringPath.pathChevronRight,
                                  width: Dimens.d16,
                                  height: Dimens.d16,
                                  colorFilter: ColorFilter.mode(
                                    isCurrentUser
                                        ? CustomColors.neutralWhite
                                        : CustomColors.neutralActive,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: Dimens.d4),
                        Row(
                          mainAxisAlignment: isCurrentUser
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                          children: [
                            Text(
                              metadataText,
                              style: metadataStyle,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
