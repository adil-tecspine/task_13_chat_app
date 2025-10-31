import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/common/services/presence_service.dart';
import 'package:base_project_flutter_getx/common/utils/string_resources.dart';
import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:base_project_flutter_getx/network/service/comet_chat_service.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class LoginScreenController extends GetxController {
  final AuthRepository authRepository;
  final PresenceService _presenceService;
  final CometChatService _cometChatService;

  final Rx<RxStatus> status = RxStatus.empty().obs;

  LoginScreenController({
    AuthRepository? authRepository,
    PresenceService? presenceService,
    CometChatService? cometChatService,
  })  : authRepository = authRepository ?? AuthRepository(),
        _presenceService = presenceService ?? PresenceService(),
        _cometChatService = cometChatService ?? Get.find<CometChatService>();

  // login with google
  void loginWithGoogle() async {
    try {
      status.value = RxStatus.loading();

      final user = await authRepository.signInWithGoogle();

      if (user == null) {
        status.value = RxStatus.error(StringsResource.strUserIsNull);
        Get.snackbar(StringsResource.strError, StringsResource.strUserIsNull);
        return;
      } else {
        // Check if the user is registered or not in the firestore
        final isUserRegistered =
            await authRepository.isUserRegistered(user.uid);

        // If user is registered (returning user)
        if (isUserRegistered) {
          debugPrint('✅ User is registered - Attempting CometChat login');

          // Try to login to CometChat (user should already exist in CometChat from registration)
          final cometChatUser = await _cometChatService.loginWithUID(user.uid);

          if (cometChatUser != null) {
            debugPrint('✅ CometChat login successful');
            // Set user online after successful CometChat login
            await _presenceService.setUserOnline();

            // Navigate to home screen
            Get.offNamed(RouteNames.homeScreen);

            status.value = RxStatus.success();
            Get.snackbar(
                StringsResource.strSuccess, StringsResource.strLoginSuccessful);
          } else {
            debugPrint('❌ CometChat login failed');
            status.value = RxStatus.error('Failed to connect to chat service');
            Get.snackbar(
              StringsResource.strError,
              'Failed to connect to chat service. Please try again.',
            );
          }
        }
        // If user is not registered (first time user)
        else {
          debugPrint(
              '📝 User not registered - Navigating to registration screen');
          // Set user online in Firestore
          await _presenceService.setUserOnline();

          // Navigate to registration screen
          // User will be registered in Firestore and CometChat during registration
          Get.offNamed(RouteNames.registrationScreen);

          status.value = RxStatus.success();
        }
      }
    } catch (e) {
      Get.back();
      Get.snackbar(StringsResource.strError, 'Login failed. ${e.toString()}');

      status.value = RxStatus.error(e.toString());
    }
  }
}
