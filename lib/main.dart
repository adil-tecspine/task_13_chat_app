import 'package:base_project_flutter_getx/common/routes/app_routes.dart';
import 'package:base_project_flutter_getx/common/routes/route_names.dart';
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
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      getPages: AppRoutes.appRoutes(),
      initialRoute: RouteNames.splashScreen,
      // home: const AppBarExampleScreen(),
      theme: ThemeData(fontFamily: 'Mulish'),
    );
  }
}
