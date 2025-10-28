import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../common/utils/CustomColors.dart';
import '../../../common/utils/app_text.dart';
import '../../../common/utils/dimens.dart';
import '../../../common/utils/string_path.dart';
import '../../../common/utils/string_resources.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../controller/login_screen_controller.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginScreenController controller = Get.find<LoginScreenController>();

    return Scaffold(
      backgroundColor: CustomColors.neutralWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimens.d24),
          child: Column(
            children: [
              const Spacer(flex: 135),
              // Illustration
              SizedBox(
                height: Dimens.d300,
                child: Center(
                  child: SvgPicture.asset(
                    StringPath.pathIllustrationLoginScreen,
                    width: Dimens.d300,
                    height: Dimens.d300,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const Spacer(flex: 42),
              // Heading Text
              const SizedBox(
                width: Dimens.d280,
                child: Text(
                  StringsResource.strLoginHeading,
                  style: AppText.heading2,
                  textAlign: TextAlign.center,
                ),
              ),
              const Spacer(flex: 164),
              // Terms & Privacy Policy
              const Text(
                StringsResource.strTermsPrivacyPolicy,
                style: AppText.bodyText1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Dimens.d18),
              // Start with Google Button
              Obx(
                () => CustomButtonWidget(
                  text: StringsResource.strStartWithGoogle,
                  type: ButtonType.primary,
                  isLoading: controller.status.value.isLoading,
                  onTap: controller.loginWithGoogle,
                ),
              ),
              const SizedBox(height: Dimens.d24),
            ],
          ),
        ),
      ),
    );
  }
}
