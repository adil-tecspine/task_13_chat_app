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
  final RxBool isLoading = false.obs;

  RegistrationController() : _repository = RegistrationRepository();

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

  /// Validates and saves user data to Firestore
  /// Navigates to home screen on success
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

    try {
      isLoading.value = true;

      // Create user model
      final user = UserModel(
        name: firstName,
        email: email,
      );

      // Save to Firestore
      await _repository.addUserToFirestore(user);

      // Show success message
      Get.snackbar(
        'Success',
        'Profile saved successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Navigate to home screen
      Get.offAllNamed(RouteNames.homeScreen);
    } catch (e) {
      // Show error message
      Get.snackbar(
        'Error',
        'Failed to save profile: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
