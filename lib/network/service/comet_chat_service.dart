import 'dart:developer';

import 'package:base_project_flutter_getx/common/utils/constant_resource.dart';
import 'package:cometchat_sdk/cometchat_sdk.dart';

class CometChatService {
  AppSettings appSettings = (AppSettingsBuilder()
        ..subscriptionType = CometChatSubscriptionType.allUsers
        ..region = ConstantResource.REGION
        ..adminHost = "" //optional
        ..clientHost = "" //optional
        ..autoEstablishSocketConnection = true)
      .build();

  CometChatService() {
    CometChat.init(ConstantResource.APP_ID, appSettings,
        onSuccess: (String successMessage) {
      log("Initialization completed successfully  $successMessage");
    }, onError: (CometChatException excep) {
      log("Initialization failed with exception: ${excep.message}");
    });
  }

  /// Get the currently logged in CometChat user
  /// Returns null if no user is logged in
  Future<User?> getLoggedInUser() async {
    try {
      final user = await CometChat.getLoggedInUser();
      return user;
    } catch (e) {
      log("Error getting logged in user: $e");
      return null;
    }
  }

  /// Login user to CometChat using Firebase Auth UID
  /// Returns the logged in User on success, null on failure
  Future<User?> loginWithUID(String uid) async {
    try {
      final user = await CometChat.login(
        uid,
        ConstantResource.AUTH_KEY,
        onSuccess: (User user) {
          log("✅ CometChat Login Successful: ${user.name}");
        },
        onError: (CometChatException e) {
          log("❌ CometChat Login failed with exception: ${e.message}");
        },
      );
      return user;
    } catch (e) {
      log("❌ Error during CometChat login: $e");
      return null;
    }
  }

  /// Logout the current user from CometChat
  /// Returns true on success, false on failure
  Future<bool> logout() async {
    try {
      await CometChat.logout(
        onSuccess: (String message) {
          log("✅ CometChat Logout successful: $message");
        },
        onError: (CometChatException e) {
          log("❌ CometChat Logout failed with exception: ${e.message}");
        },
      );
      return true;
    } catch (e) {
      log("❌ Error during CometChat logout: $e");
      return false;
    }
  }
}
