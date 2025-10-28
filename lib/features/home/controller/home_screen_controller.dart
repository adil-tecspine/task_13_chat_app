import 'package:base_project_flutter_getx/features/chat/presentation/chats_screen.dart';
import 'package:base_project_flutter_getx/features/contacts/view/contacts_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreenController extends GetxController {
  final RxInt currentIndex = 0.obs;

  final List<Widget> screens = const [
    ContactsScreen(),
    ChatsScreen(),
  ];

  void updateIndex(int index) {
    currentIndex.value = index;
  }
}
