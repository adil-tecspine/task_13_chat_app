import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/common/utils/string_resources.dart';
import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginScreenController extends GetxController {
  final AuthRepository authRepository;

  final Rx<RxStatus> status = RxStatus.empty().obs;

  LoginScreenController() : authRepository = AuthRepository();

  // login with google
  void loginWithGoogle() async {
    try {
      status.value = RxStatus.loading();
      Get.defaultDialog(
        title: StringsResource.strLoggingIn,
        content: const CircularProgressIndicator(),
        barrierDismissible: false,
      );
      final user = await authRepository.signInWithGoogle();

      if (user == null) {
        status.value = RxStatus.error(StringsResource.strUserIsNull);
        Get.back();
        Get.snackbar(StringsResource.strError, StringsResource.strUserIsNull);
        return;
      } else {
        status.value = RxStatus.success();
        Get.back();
        Get.snackbar(
            StringsResource.strSuccess, StringsResource.strLoginSuccessful);

        // We need to check the firestore for the user info if the user info exists then that means user has already registered
        // if not then we need to take the user to the registration screen to complete the profile
        Get.offNamed(RouteNames.homeScreen);
        // final userMetaExists = await userMetaRepository.userMetaExists(
        //   user.uid,
        // );
        // if (userMetaExists) {
        //   Get.offNamed(RouteNames.home);
        // } else {
        //   Get.offNamed(
        //     RouteNames.register,
        //     arguments: [user, LoginType.google],
        //   );
        // }
      }
    } catch (e) {
      Get.back();
      Get.snackbar(StringsResource.strError, 'Login failed. ${e.toString()}');

      status.value = RxStatus.error(e.toString());
    }
  }
}
