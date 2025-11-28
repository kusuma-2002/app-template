/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The OtpCounter widget displays a countdown timer for OTP resend functionality.
/// It shows a 60-second countdown, after which the "Resend OTP" button becomes clickable.
///  The timer updates dynamically using TweenAnimationBuilder, and the "Resend OTP" option reappears when the timer finishes.

/// Modifications:
///
///

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/custom_snackbar.dart';

class OtpCounter extends StatelessWidget {
  // final bool isRegister;
  final OTPType otpType;
  final TextEditingController textEditingController;
  const OtpCounter(
      {super.key, required this.otpType, required this.textEditingController});

  Widget text(String time) {
    return Text(
      time,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: ColorConstants.primaryColor,
        fontWeight: FontWeight.w900,
        fontSize: 12.5.r,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find();
    Future.delayed(
        const Duration(milliseconds: 100), () => controller.resetLoading());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => controller.showTimer.value
              ? Padding(
                  padding: EdgeInsets.only(left: 12.r),
                  child: Row(
                    children: [
                      Text(
                        "Didn't Receive? Resend in",
                        style: TextStyle(
                            fontSize: 15.r,
                            color:
                                ColorConstants.bigTextColor.withOpacity(0.54),
                            // color: Colors.black54,
                            letterSpacing: 0.5),
                      ),
                      SizedBox(
                        width: 45.r,
                        child: TweenAnimationBuilder(
                            tween: Tween<double>(begin: 60, end: 0.0),
                            duration: const Duration(seconds: 60),
                            builder: (_, double seconds, child) {
                              if (seconds.toInt() <= 1) {
                                Future.delayed(
                                    const Duration(milliseconds: 900),
                                    () => controller.showTimer.value = false);
                                // Timer(const Duration(milliseconds: 900),
                                //     () => controller.showTimer.value = false);
                              }

                              if (seconds.toInt() <= 9) {
                                return text(' 00 : 0${seconds.toInt()}');
                              }

                              return text(' 00 : ${seconds.toInt()}');
                            }),
                      ),
                      Text(
                        '\tsec',
                        style: TextStyle(
                          color: ColorConstants.bigTextColor.withOpacity(0.54),
                          // color: Colors.black54,
                          letterSpacing: 0.5,
                          fontSize: 15.r,
                        ),
                      ),
                    ],
                  ),
                )
              : Obx(() => RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                      text: "Didn't received the OTP?\t\t",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 15.r,
                          color: ColorConstants.bigTextColor.withOpacity(0.54),
                          // color: Colors.black54,
                          letterSpacing: 0.5),
                      children: [
                        TextSpan(
                            text: "Resend OTP",
                            style: TextStyle(
                                color: ColorConstants.primaryColor.withOpacity(
                                    controller.startLoading ? 0.6 : 1),
                                fontWeight: FontWeight.bold),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () async {
                                if (controller.startLoading) {
                                  return;
                                }
                                textEditingController.clear();
                                await controller.resendOTPFn(
                                  onError: (msg) => overlaySnackBar(
                                      message: msg, error: true),
                                  onSuccess: (msg) =>
                                      overlaySnackBar(message: msg),
                                );
                              })
                      ]))),
        ),
      ],
    );
  }
}
