import 'package:base_project_flutter_getx/common/utils/CustomColors.dart';
import 'package:base_project_flutter_getx/common/utils/dimens.dart';
import 'package:base_project_flutter_getx/common/utils/string_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'custom_input_widget.dart';

class ChatMessageInputWidget extends StatefulWidget {
  final TextEditingController? controller;
  final Function(String)? onSendMessage;
  final String hintText;
  final FocusNode? focusNode;

  const ChatMessageInputWidget({
    super.key,
    this.controller,
    this.onSendMessage,
    this.hintText = 'Message',
    this.focusNode,
  });

  @override
  State<ChatMessageInputWidget> createState() => _ChatMessageInputWidgetState();
}

class _ChatMessageInputWidgetState extends State<ChatMessageInputWidget> {
  late TextEditingController _controller;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    } else {
      _controller.removeListener(_onTextChanged);
    }
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _hasText = _controller.text.trim().isNotEmpty;
    });
  }

  void _handleSend() {
    if (_hasText && widget.onSendMessage != null) {
      widget.onSendMessage!(_controller.text.trim());
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CustomColors.neutralWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: Dimens.d10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Dimens.d12,
        vertical: Dimens.d10,
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Input Field
            Expanded(
              child: CustomInputWidget(
                controller: _controller,
                hintText: widget.hintText,
                focusNode: widget.focusNode,
                textInputAction: TextInputAction.send,
                onSubmitted: (_hasText) ? (_) => _handleSend() : null,
              ),
            ),

            // Gap between input and send button
            const SizedBox(width: Dimens.d12),

            // Send Button
            GestureDetector(
              onTap: _hasText ? _handleSend : null,
              child: Center(
                child: SvgPicture.asset(
                  StringPath.pathSendAltFilled,
                  width: Dimens.d24,
                  height: Dimens.d24,
                  colorFilter: ColorFilter.mode(
                    _hasText
                        ? CustomColors.brandColorDefault
                        : CustomColors.neutralDisabled,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
