import 'package:base_project_flutter_getx/features/registration/controller/registration_controller.dart';
import 'package:get/get.dart';

class RegistrationScreenBinding extends Bindings {
  @override
  void dependencies() {
    // Lazy load the RegistrationController when needed
    Get.lazyPut<RegistrationController>(() => RegistrationController());
  }
}
