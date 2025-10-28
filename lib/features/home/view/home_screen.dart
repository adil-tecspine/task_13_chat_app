import 'package:base_project_flutter_getx/common/routes/route_names.dart';
import 'package:base_project_flutter_getx/features/auth/data/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Screen'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await AuthRepository().signOut();
            Get.offAllNamed(RouteNames.loginScreen);
          },
          child: const Text('Logout'),
        ),
      ),
    );
  }
}
