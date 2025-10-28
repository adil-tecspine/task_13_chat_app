import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:get/get.dart';

class SplashScreenController extends GetxController {
  final AuthRepository _authRepository;

  SplashScreenController({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  @override
  void onInit() {
    checkAuthenticationStatus();
    super.onInit();
  }

  /// Method to get the current user and navigate to the appropriate screen based on authentication status
  void checkAuthenticationStatus() {
    Future.delayed(const Duration(seconds: 2), () {
      final currentUser = _authRepository.currentUser;
      if (currentUser != null) {
        // User is authenticated, navigate to home screen
        Get.offAllNamed(RouteNames.homeScreen);
      } else {
        // User is not authenticated, navigate to login screen
        Get.offAllNamed(RouteNames.loginScreen);
      }
    });
  }
  // we need to make the controller have more controlled flow
  // if the user is logged in
  // if the user has been registered
  // navigate to home screen
  // else
  // navigate to registration screen

  // if the user is logged out
  // navigate to login screen
}
