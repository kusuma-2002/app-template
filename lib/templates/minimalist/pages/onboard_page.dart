/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `OnBoardPage` includes a prominent call-to-action button, "Get Started," that navigates to the login page.
/// It uses a combination of background images, text, and shadow effects to create an engaging user experience.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/minimalist/pages/background_screen.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/new_login_page.dart';
import 'dart:math' as math;
import '../../../constants/color_constants.dart';
import '../widgets/mini_widgets.dart';
import 'login/pages/new_login_page.dart';

class OnBoardPage extends StatelessWidget {
  const OnBoardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        body: SizedBox(
          height: 1.sh,
          child: Stack(
            children: [
              Image.asset("lib/assets/images/minimalist/onboard.png",
                  height: 450.h, width: double.maxFinite, fit: BoxFit.cover),
              Positioned(
                  height: 350.h,
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30)),
                      color: Colors.white,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Transform.rotate(
                            angle: 45 *
                                (math.pi / 180), // Convert degrees to radians
                            child: Container(
                              width: 200,
                              height: 0.6.sh,
                              decoration: const BoxDecoration(
                                shape: BoxShape.rectangle,
                                boxShadow: [
                                  BoxShadow(
                                    spreadRadius: 40,
                                    blurRadius: 130,
                                    color: Color.fromRGBO(16, 98, 151, 0.18),
                                  ),
                                ],
                                color: Color.fromRGBO(16, 98, 151, 0),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(20.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 10.r),
                                child: Text(
                                  "Bringing Joy to your cart",
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black54,
                                          height: 1.2,
                                          fontSize: 20.r),
                                ),
                              ),
                              Text(
                                "Your Joyful",
                                style: TextStyle(
                                    color: ColorConstants.primaryColor,
                                    fontWeight: FontWeight.w200,
                                    fontSize: 53.r),
                              ),
                              Text(
                                "Shopping Destination",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: ColorConstants.primaryColor,
                                        fontSize: 56.r,
                                        letterSpacing: 0.3.sp),
                              ),
                              const Spacer(
                                flex: 2,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Align(
                                    alignment: Alignment.bottomLeft,
                                    child: Container(
                                      width: 100.r,
                                      height: 4,
                                      decoration: BoxDecoration(
                                          color: Colors.black87,
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                  ),
                                  SizedBox(
                                      width: 150.r,
                                      child: customElevatedButton(
                                          text: "Get Started",
                                          onTap: () => Get.to(
                                              () => const NewLoginPage()),
                                          isRounded: true,
                                          isTextBold: true)),
                                ],
                              ),
                              const Spacer(
                                flex: 1,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ))
            ],
          ),
        ),
      ),
    );
  }
}
