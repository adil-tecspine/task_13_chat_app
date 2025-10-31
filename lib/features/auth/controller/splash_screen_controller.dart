import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/common/services/presence_service.dart';
import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:base_project_flutter_getx/features/auth/models/app_user.dart';
import 'package:base_project_flutter_getx/network/service/comet_chat_service.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class SplashScreenController extends GetxController {
  final AuthRepository _authRepository;
  final PresenceService _presenceService;
  final CometChatService _cometChatService;

  SplashScreenController({
    AuthRepository? authRepository,
    PresenceService? presenceService,
    CometChatService? cometChatService,
  })  : _authRepository = authRepository ?? AuthRepository(),
        _presenceService = presenceService ?? PresenceService(),
        _cometChatService = cometChatService ?? Get.find<CometChatService>();

  @override
  void onInit() {
    checkAuthenticationStatus();
    super.onInit();
  }

  /// Method to get the current user and navigate to the appropriate screen based on authentication status
  /// This method implements comprehensive authentication checks for both Firebase and CometChat
  void checkAuthenticationStatus() async {
    Future.delayed(const Duration(seconds: 2), () async {
      final firebaseUser = _authRepository.currentUser;
      final cometChatUser = await _cometChatService.getLoggedInUser();

      debugPrint('🔍 Firebase User: ${firebaseUser?.uid}');
      debugPrint('🔍 CometChat User: ${cometChatUser?.uid}');

      // Case 1: User is logged in with Firebase Auth
      if (firebaseUser != null) {
        // Case 1a: User is logged in with Firebase but not in CometChat
        if (cometChatUser == null) {
          debugPrint(
              '📱 Firebase logged in, CometChat not logged in - Logging into CometChat');
          await _loginToCometChat(firebaseUser);
        }
        // Case 1b: User is logged in with both but UIDs are different
        else if (firebaseUser.uid != cometChatUser.uid) {
          debugPrint(
              '⚠️ UID mismatch - Firebase: ${firebaseUser.uid}, CometChat: ${cometChatUser.uid}');
          debugPrint(
              '🔄 Logging out from CometChat and re-logging with Firebase UID');
          await _cometChatService.logout();
          await _loginToCometChat(firebaseUser);
        }
        // Case 1c: User is logged in with both and UIDs match
        else {
          debugPrint('✅ Both Firebase and CometChat are in sync');
          // User is authenticated and synced, set them online
          await _presenceService.setUserOnline();
          // Then check if the user is registered in Firestore
          handleAuthenticatedUser(firebaseUser);
        }
      }
      // Case 2: User is not logged in with Firebase Auth
      else {
        // Case 2a: User is not logged in with Firebase but logged in CometChat
        if (cometChatUser != null) {
          debugPrint(
              '🚪 Not logged in Firebase but logged in CometChat - Logging out from CometChat');
          await _cometChatService.logout();
        }
        // Navigate to login screen
        debugPrint('➡️ Navigating to login screen');
        Get.offAllNamed(RouteNames.loginScreen);
      }
    });
  }

  /// Helper method to login to CometChat with Firebase Auth UID
  Future<void> _loginToCometChat(AppUser firebaseUser) async {
    final cometChatUser =
        await _cometChatService.loginWithUID(firebaseUser.uid);

    if (cometChatUser != null) {
      debugPrint('✅ Successfully logged into CometChat');
      // Set user online after successful CometChat login
      await _presenceService.setUserOnline();
      // Then check if the user is registered in Firestore
      handleAuthenticatedUser(firebaseUser);
    } else {
      debugPrint('❌ Failed to login to CometChat');
      // If CometChat login fails, still proceed but log the error
      // You might want to show an error message or retry
      Get.snackbar(
        'Warning',
        'Failed to connect to chat service. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      // Still set user online in Firestore
      await _presenceService.setUserOnline();
      handleAuthenticatedUser(firebaseUser);
    }
  }

  /// Move the authenticated user to registration screen if no record found in db otherwise to home screen
  void handleAuthenticatedUser(AppUser user) async {
    final isUserRegistered = await _authRepository.isUserRegistered(user.uid);
    if (isUserRegistered) {
      debugPrint('✅ User registered - Navigating to home screen');
      Get.offAllNamed(RouteNames.homeScreen);
    } else {
      debugPrint('📝 User not registered - Navigating to registration screen');
      Get.offAllNamed(RouteNames.registrationScreen);
    }
  }
}
