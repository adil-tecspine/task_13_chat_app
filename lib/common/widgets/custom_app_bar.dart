import 'package:flutter/material.dart';

import '../utils/CustomColors.dart';
import '../utils/app_text.dart';
import '../utils/dimens.dart';

/*
This File is Created by Faizan Saeed on 5/1/2025
All rights are reserved for this project.
 */

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final double? horizontalPadding;

  const CustomAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.backgroundColor,
    this.horizontalPadding,
  });

  @override
  Widget build(BuildContext context) {
    // add a bottom border to the app bar
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? CustomColors.neutralWhite,
        border: const Border(
          bottom: BorderSide(
            color: CustomColors.neutralLine,
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding ?? Dimens.d24,
        vertical: Dimens.d13,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Leading widget (back button or empty space)
            if (leading != null) ...[
              leading!,
              const SizedBox(width: Dimens.d8),
            ],

            // Title
            Expanded(
              child: Text(
                title,
                style: AppText.subheading1.copyWith(
                  color: CustomColors.neutralActive,
                ),
              ),
            ),

            // Action buttons
            if (actions != null && actions!.isNotEmpty) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: _buildActionsWithSpacing(actions!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActionsWithSpacing(List<Widget> actions) {
    final List<Widget> spacedActions = [];
    for (int i = 0; i < actions.length; i++) {
      spacedActions.add(actions[i]);
      if (i < actions.length - 1) {
        spacedActions.add(const SizedBox(width: Dimens.d8));
      }
    }
    return spacedActions;
  }

  @override
  Size get preferredSize => const Size.fromHeight(Dimens.d60);
}
