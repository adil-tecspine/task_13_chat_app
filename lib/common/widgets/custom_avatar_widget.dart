import 'package:flutter/material.dart';

import '../utils/CustomColors.dart';
import '../utils/dimens.dart';

/// CustomAvatarWidget - A reusable avatar component based on Figma design system
///
/// Supports two types:
/// - With Photo: Displays user profile image
/// - No Photo: Shows user initial with brand color background
///
/// States: None, Online (with green indicator)
/// Size: 56x56px
/// Border radius: 16px
/// Font: Lato Bold, 14px, white color
class CustomAvatarWidget extends StatelessWidget {
  /// User's name to extract initial from (first character only)
  final String name;

  /// Optional image URL for avatar
  final String? imageUrl;

  /// Whether the user is online (shows green indicator)
  final bool isOnline;

  /// Size of the avatar (default: 56)
  final double size;

  /// Background color for no-photo state (default: brandColorDefault)
  final Color? backgroundColor;

  const CustomAvatarWidget({
    super.key,
    required this.name,
    this.imageUrl,
    this.isOnline = false,
    this.size = 56.0,
    this.backgroundColor,
  });

  /// Extract first character from name as initial
  String get _initial {
    if (name.isEmpty) return '';
    return name.trim()[0].toUpperCase();
  }

  /// Get background color for no-photo avatar
  Color get _bgColor => backgroundColor ?? CustomColors.brandColorDefault;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Main avatar container
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: _bgColor,
              borderRadius: BorderRadius.circular(Dimens.d16),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimens.d16),
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? _buildImageAvatar()
                  : _buildInitialAvatar(),
            ),
          ),

          // Online status indicator
          if (isOnline)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: Dimens.d14,
                height: Dimens.d14,
                decoration: BoxDecoration(
                  color: CustomColors.accentSuccess,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: CustomColors.neutralWhite,
                    width: Dimens.d2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Build avatar with user image
  Widget _buildImageAvatar() {
    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        // Show initial with loading indicator while image loads
        return _buildInitialAvatar(showLoading: true);
      },
      errorBuilder: (context, error, stackTrace) {
        // Show initial if image fails to load
        return _buildInitialAvatar();
      },
    );
  }

  /// Build avatar with user initial
  Widget _buildInitialAvatar({bool showLoading = false}) {
    return Container(
      color: _bgColor,
      child: Stack(
        children: [
          // Initial text
          Center(
            child: Text(
              _initial,
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 14,
                fontWeight: FontWeight.w700, // Bold
                height: 1.71, // lineHeight: 24px / 14px
                color: CustomColors.neutralWhite,
              ),
            ),
          ),
          // Loading indicator (if image is loading)
          if (showLoading)
            const Center(
              child: SizedBox(
                width: Dimens.d20,
                height: Dimens.d20,
                child: CircularProgressIndicator(
                  strokeWidth: Dimens.d2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    CustomColors.neutralWhite,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
