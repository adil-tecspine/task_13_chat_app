import 'package:base_project_flutter_getx/features/chat/controller/chats_controller.dart';
import 'package:base_project_flutter_getx/features/contacts/controller/contacts_controller.dart';
import 'package:base_project_flutter_getx/features/home/controller/home_screen_controller.dart';
import 'package:get/get.dart';

class HomeScreenBinding extends Bindings {
  @override
  void dependencies() {
    // Lazy load the HomeScreenController when HomeScreen is accessed
    Get.lazyPut<HomeScreenController>(() => HomeScreenController());

    // if controllers for contacts screen or chats screen are needed,
    // they can be initialized here as well.

    if (!Get.isRegistered<ContactsController>()) {
      Get.lazyPut<ContactsController>(() => ContactsController());
    }

    if (!Get.isRegistered<ChatsController>()) {
      Get.lazyPut<ChatsController>(() => ChatsController());
    }
  }
}
