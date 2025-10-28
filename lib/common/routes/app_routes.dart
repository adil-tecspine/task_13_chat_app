import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/features/auth/views/login_screen.dart';
import 'package:base_project_flutter_getx/features/home/view/home_screen.dart';
import 'package:get/get.dart';

/*
This File is Created by Faizan Saeed on 5/1/2025
All rights are reserved for this project.
 */
class AppRoutes {
  static appRoutes() => [
        GetPage(name: RouteNames.loginScreen, page: () => const LoginScreen()),
        GetPage(name: RouteNames.homeScreen, page: () => const HomeScreen()),
      ];
}
