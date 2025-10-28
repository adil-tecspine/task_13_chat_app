import 'package:base_project_flutter_getx/common/widgets/bottom_navigation_example_screen.dart';
import 'package:base_project_flutter_getx/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

import 'common/dependency_initializer/auth_shared_binding_initializer.dart';

void main() async {
  // Initialize shared dependencies as soon as the app starts
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  DependencyInitializer.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      // getPages: AppRoutes.appRoutes(),
      // initialRoute: RouteNames.splashScreen,
      theme: ThemeData(fontFamily: 'Mulish'),
      home: const BottomNavigationExampleScreen(),
    );
  }
}
