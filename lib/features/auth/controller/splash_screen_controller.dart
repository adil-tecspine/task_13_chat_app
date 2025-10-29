import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/common/services/presence_service.dart';
import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:base_project_flutter_getx/features/auth/models/app_user.dart';
import 'package:get/get.dart';

class SplashScreenController extends GetxController {
  final AuthRepository _authRepository;
  final PresenceService _presenceService;

  SplashScreenController({
    AuthRepository? authRepository,
    PresenceService? presenceService,
  })  : _authRepository = authRepository ?? AuthRepository(),
        _presenceService = presenceService ?? PresenceService();

  @override
  void onInit() {
    checkAuthenticationStatus();
    super.onInit();
  }

  /// Method to get the current user and navigate to the appropriate screen based on authentication status
  void checkAuthenticationStatus() async {
    Future.delayed(const Duration(seconds: 2), () async {
      final currentUser = _authRepository.currentUser;
      if (currentUser != null) {
        // User is authenticated, set them online
        await _presenceService.setUserOnline();
        // Then check if the user is registered
        handleAuthenticatedUser(currentUser);
      } else {
        // User is not authenticated, navigate to login screen
        Get.offAllNamed(RouteNames.loginScreen);
      }
    });
  }

  /// Move the authenticated user to registration screen if no record found in db otherwise to home screen
  void handleAuthenticatedUser(AppUser user) async {
    final isUserRegistered = await _authRepository.isUserRegistered(user.uid);
    if (isUserRegistered) {
      Get.offAllNamed(RouteNames.homeScreen);
    } else {
      Get.offAllNamed(RouteNames.registrationScreen);
    }
  }
}
