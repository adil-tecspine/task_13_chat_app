import 'dart:async';

import 'package:base_project_flutter_getx/common/widgets/custom_input_widget.dart';
import 'package:flutter/material.dart';

/*
This File is Created by Faizan Saeed on 5/1/2025
All rights are reserved for this project.
 */

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      // checkSession();
      // Get.offNamed(RouteNames.loginScreen);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomInputWidget(),
                // Image.asset(StringPath.pathLogoImage, height: 150, width: 150,),
                // const Text(StringsResource.strInteracton,
                //   style: TextStyle(
                //       fontFamily: 'Poppins',
                //       fontSize: Dimens.d24,
                //       color: CustomColors.primaryColor
                //   ),)
              ],
            ),
          ),
        ),
        // ),
      ),
    );
  }
}
