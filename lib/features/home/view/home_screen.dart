import 'package:base_project_flutter_getx/common/utils/CustomColors.dart';
import 'package:base_project_flutter_getx/common/widgets/custom_bottom_navigation_bar.dart';
import 'package:base_project_flutter_getx/features/home/controller/home_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeScreenController>();
    final screens = controller.screens;
    return Obx(() => Scaffold(
          backgroundColor: CustomColors.neutralWhite,
          body: screens[controller.currentIndex.value],
          bottomNavigationBar: CustomBottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.updateIndex,
          ),
        ));
  }
}
