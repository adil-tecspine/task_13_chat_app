import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/common/services/presence_service.dart';
import 'package:base_project_flutter_getx/common/utils/string_resources.dart';
import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:get/get.dart';

class LoginScreenController extends GetxController {
  final AuthRepository authRepository;
  final PresenceService _presenceService;

  final Rx<RxStatus> status = RxStatus.empty().obs;

  LoginScreenController({
    AuthRepository? authRepository,
    PresenceService? presenceService,
  })  : authRepository = authRepository ?? AuthRepository(),
        _presenceService = presenceService ?? PresenceService();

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
        // Set user online after successful login
        await _presenceService.setUserOnline();

        // we need to check if the user is registered or not in the firestore
        final isUserRegistered =
            await authRepository.isUserRegistered(user.uid);
        // if registered then move the user to the home screen
        if (isUserRegistered) {
          Get.offNamed(RouteNames.homeScreen);
        }
        // if not then move the user to the registration screen
        else {
          Get.offNamed(RouteNames.registrationScreen);
        }

        status.value = RxStatus.success();
        Get.snackbar(
            StringsResource.strSuccess, StringsResource.strLoginSuccessful);
      }
    } catch (e) {
      Get.back();
      Get.snackbar(StringsResource.strError, 'Login failed. ${e.toString()}');

      status.value = RxStatus.error(e.toString());
    }
  }
}
