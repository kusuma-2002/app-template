import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/background_screen.dart';
import 'package:new_big_boss/templates/gold/get_started.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      Get.off(() => const GetStarted());
    });

    return Scaffold(
      //backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Backgroundscreen(
          page: Center(
              child: Image.asset("lib/assets/images/logo.png"))),
    );
  }
}
