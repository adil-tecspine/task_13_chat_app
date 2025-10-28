import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/features/auth/binding/login_screen_binding.dart';
import 'package:base_project_flutter_getx/features/auth/binding/splash_screen_binding.dart';
import 'package:base_project_flutter_getx/features/auth/views/login_screen.dart';
import 'package:base_project_flutter_getx/features/auth/views/splash_screen.dart';
import 'package:base_project_flutter_getx/features/home/binding/home_screen_binding.dart';
import 'package:base_project_flutter_getx/features/home/view/home_screen.dart';
import 'package:base_project_flutter_getx/features/registration/binding/registration_screen_binding.dart';
import 'package:base_project_flutter_getx/features/registration/view/registration_screen.dart';
import 'package:get/get.dart';

class AppRoutes {
  AppRoutes._();

  static appRoutes() => [
        GetPage(
            name: RouteNames.splashScreen,
            page: () => const SplashScreen(),
            binding: SplashScreenBinding()),
        GetPage(
            name: RouteNames.loginScreen,
            page: () => const LoginScreen(),
            binding: LoginScreenBinding()),
        GetPage(
            name: RouteNames.registrationScreen,
            page: () => const RegistrationScreen(),
            binding: RegistrationScreenBinding()),
        GetPage(
            name: RouteNames.homeScreen,
            page: () => const HomeScreen(),
            binding: HomeScreenBinding()),
      ];
}
