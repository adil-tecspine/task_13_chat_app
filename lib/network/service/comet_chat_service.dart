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

  /// Create a new user in CometChat
  /// Returns the created User on success, null on failure
  /// [uid] - Unique identifier (typically Firebase Auth UID)
  /// [name] - Display name for the user
  /// [avatar] - Optional avatar URL
  Future<User?> createUser({
    required String uid,
    required String name,
    String? avatar,
  }) async {
    try {
      final user = User(
        uid: uid,
        name: name,
        avatar: avatar,
      );

      final createdUser = await CometChat.createUser(
        user,
        ConstantResource.AUTH_KEY,
        onSuccess: (User user) {
          log("✅ CometChat User created successfully: ${user.name} (${user.uid})");
        },
        onError: (CometChatException e) {
          log("❌ CometChat User creation failed with exception: ${e.message}");
        },
      );
      return createdUser;
    } catch (e) {
      log("❌ Error during CometChat user creation: $e");
      return null;
    }
  }

  /// Fetch users from CometChat
  /// Returns a list of CometChat Users, excluding the current logged in user
  /// [limit] - Number of users to fetch (default: 50)
  Future<List<User>> fetchUsers({int limit = 50}) async {
    try {
      final usersRequest = (UsersRequestBuilder()..limit = limit).build();

      final users = await usersRequest.fetchNext(
        onSuccess: (List<User> users) {
          log("✅ Fetched ${users.length} users from CometChat");
        },
        onError: (CometChatException e) {
          log("❌ Failed to fetch users from CometChat: ${e.message}");
        },
      );

      // Get current logged in user to exclude from the list
      final loggedInUser = await getLoggedInUser();

      // Filter out the current user from the list
      if (loggedInUser != null) {
        return users.where((user) => user.uid != loggedInUser.uid).toList();
      }

      return users;
    } catch (e) {
      log("❌ Error fetching users from CometChat: $e");
      return [];
    }
  }
}
