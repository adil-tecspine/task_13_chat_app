import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../utils/CustomColors.dart';
import '../utils/app_text.dart';
import '../utils/dimens.dart';
import '../utils/string_path.dart';
import '../utils/string_resources.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CustomColors.neutralWhite,
        boxShadow: [
          BoxShadow(
            color: CustomColors.neutralActive.withValues(alpha: .04),
            offset: const Offset(0, -1),
            blurRadius: Dimens.d24,
            spreadRadius: 0,
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimens.d16,
            vertical: Dimens.d12,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomNavItem(
                icon: StringPath.pathGroup,
                label: StringsResource.strContacts,
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _BottomNavItem(
                icon: StringPath.pathMessageCircle,
                label: StringsResource.strChats,
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: Dimens.d44,
        padding: const EdgeInsets.symmetric(horizontal: Dimens.d16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) ...[
              // Active state: Show text label
              Text(
                label,
                style: AppText.bodyText1.copyWith(
                  color: CustomColors.neutralActive,
                ),
              ),
              const SizedBox(height: Dimens.d4),
              // Dot indicator
              Container(
                width: Dimens.d4,
                height: Dimens.d4,
                decoration: const BoxDecoration(
                  color: CustomColors.neutralActive,
                  shape: BoxShape.circle,
                ),
              ),
            ] else ...[
              // Inactive state: Show icon
              SvgPicture.asset(
                icon,
                width: Dimens.d32,
                height: Dimens.d32,
                colorFilter: const ColorFilter.mode(
                  CustomColors.neutralActive,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
