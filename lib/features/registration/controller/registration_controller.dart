import 'package:base_project_flutter_getx/common/services/presence_service.dart';
import 'package:base_project_flutter_getx/network/service/comet_chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/routes/route_names.dart';
import '../data/registration_repository.dart';
import '../model/user_model.dart';

/// GetX Controller for managing registration screen state and logic
class RegistrationController extends GetxController {
  late final TextEditingController firstNameController;
  late final TextEditingController emailController;

  final RegistrationRepository _repository;
  final CometChatService _cometChatService;
  final PresenceService _presenceService;
  final FirebaseAuth _auth;
  final RxBool isLoading = false.obs;

  RegistrationController({
    RegistrationRepository? repository,
    CometChatService? cometChatService,
    PresenceService? presenceService,
    FirebaseAuth? auth,
  })  : _repository = repository ?? RegistrationRepository(),
        _cometChatService = cometChatService ?? Get.find<CometChatService>(),
        _presenceService = presenceService ?? PresenceService(),
        _auth = auth ?? FirebaseAuth.instance;

  @override
  void onInit() {
    firstNameController = TextEditingController();
    emailController = TextEditingController();
    super.onInit();
  }

  // Observable for loading state

  @override
  void onClose() {
    firstNameController.dispose();
    emailController.dispose();
    super.onClose();
  }

  /// Validates and saves user data to Firestore and CometChat
  /// Creates user in CometChat, logs them in, and navigates to home screen on success
  Future<void> saveUserData() async {
    final firstName = firstNameController.text.trim();
    final email = emailController.text.trim();

    // Validate inputs
    if (firstName.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your name',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (email.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your email',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Basic email validation
    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        'Error',
        'Please enter a valid email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    // Get current Firebase Auth user
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      Get.snackbar(
        'Error',
        'No authenticated user found. Please login again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Create user model
      final user = UserModel(
        name: firstName,
        email: email,
      );

      // Step 1: Save to Firestore
      debugPrint('📝 Saving user to Firestore...');
      await _repository.addUserToFirestore(user);
      debugPrint('✅ User saved to Firestore successfully');

      // Step 2: Create user in CometChat using Firebase UID
      debugPrint('👤 Creating user in CometChat...');
      final userMap = user.toMap();
      final avatar = userMap['imageUrl'] as String?;

      final cometChatUser = await _cometChatService.createUser(
        uid: currentUser.uid,
        name: firstName,
        avatar: avatar,
      );

      if (cometChatUser == null) {
        throw Exception('Failed to create user in CometChat');
      }
      debugPrint('✅ User created in CometChat successfully');

      // Step 3: Login to CometChat
      debugPrint('🔐 Logging into CometChat...');
      final loggedInUser =
          await _cometChatService.loginWithUID(currentUser.uid);

      if (loggedInUser == null) {
        throw Exception('Failed to login to CometChat');
      }
      debugPrint('✅ Logged into CometChat successfully');

      // Step 4: Set user online in Firestore
      await _presenceService.setUserOnline();

      // Show success message
      Get.snackbar(
        'Success',
        'Profile saved successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );

      // Step 5: Navigate to home screen
      debugPrint('🏠 Navigating to home screen');
      Get.offAllNamed(RouteNames.homeScreen);
    } catch (e) {
      debugPrint('❌ Registration error: $e');
      // Show error message
      Get.snackbar(
        'Error',
        'Failed to complete registration: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
