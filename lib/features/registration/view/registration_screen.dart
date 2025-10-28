import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../common/utils/CustomColors.dart';
import '../../../common/utils/dimens.dart';
import '../../../common/utils/string_path.dart';
import '../../../common/utils/string_resources.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_input_widget.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleSave() {
    // TODO: Implement save functionality
    final firstName = _firstNameController.text;
    final email = _emailController.text;

    debugPrint('First Name: $firstName');
    debugPrint('Email: $email');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.neutralWhite,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar as a sliver
            const SliverToBoxAdapter(
              child: CustomAppBar(
                title: StringsResource.strYourProfile,
              ),
            ),

            // Main Content
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimens.d24),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            const SizedBox(height: Dimens.d40),

                            // Profile Avatar Section
                            _buildProfileAvatar(),

                            const SizedBox(height: Dimens.d32),

                            // First Name Input
                            CustomInputWidget(
                              controller: _firstNameController,
                              hintText: StringsResource.strFirstNameRequired,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                            ),

                            const SizedBox(height: Dimens.d16),

                            // Email Input
                            CustomInputWidget(
                              controller: _emailController,
                              hintText: StringsResource.strEmailRequired,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _handleSave(),
                            ),

                            const SizedBox(height: Dimens.d32),
                          ],
                        ),
                      ),
                    ),

                    // Save Button
                    CustomButtonWidget(
                      text: StringsResource.strSave,
                      type: ButtonType.primary,
                      onTap: _handleSave,
                    ),

                    const SizedBox(height: Dimens.d24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the profile avatar with user icon and plus icon
  Widget _buildProfileAvatar() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Avatar Background Circle
        Container(
          width: Dimens.d96,
          height: Dimens.d96,
          decoration: const BoxDecoration(
            color: CustomColors.neutralOffWhite,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: SvgPicture.asset(
              StringPath.pathUser,
              width: Dimens.d48,
              height: Dimens.d48,
              colorFilter: const ColorFilter.mode(
                CustomColors.neutralActive,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),

        // Plus Icon Badge
        Positioned(
          right: Dimens.d0,
          bottom: Dimens.d0,
          child: Container(
            width: Dimens.d24,
            height: Dimens.d24,
            decoration: const BoxDecoration(
              color: CustomColors.neutralActive,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                StringPath.pathPlusCircleOutline,
                width: Dimens.d16,
                height: Dimens.d16,
                colorFilter: const ColorFilter.mode(
                  CustomColors.neutralWhite,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
