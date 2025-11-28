import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';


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
        color: ColorConstantsTheme.primaryColor,
        fontWeight: FontWeight.w900,
        fontSize: 12.5.sp,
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
                        "Resend code in",
                        style: TextStyle(
                            fontSize: 15.sp,
                            color: ColorConstantsTheme.primaryColor,
                            letterSpacing: 0.5),
                      ),
                      SizedBox(
                        width: 50.w,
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
                          color: ColorConstantsTheme.primaryColor,
                          letterSpacing: 0.5,
                          fontSize: 15.sp,
                        ),
                      ),
                    ],
                  ),
                )
              : Obx(() => 
             Align(
  alignment: Alignment.centerRight,
  child: RichText(
    text: TextSpan(
      text: "Resend OTP",
      style: TextStyle(
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsTheme.primaryColor
                .withOpacity(controller.startLoading ? 0.6 : 1)
            : ColorConstantsdarkTheme.primaryColor
                .withOpacity(controller.startLoading ? 0.6 : 1),
        fontWeight: FontWeight.bold,
        fontSize: 15.sp,
        letterSpacing: 0.5,
      ),
      recognizer: TapGestureRecognizer()
        ..onTap = () {
          if (controller.startLoading) return;

          textEditingController.clear();
          controller.resendOTPFn(
            onError: (msg) => overlaySnackBar(message: msg, error: true),
            onSuccess: (msg) => overlaySnackBar(message: msg),
          );
        },
    ),
  ),
)
),
        ),
      ],
    );
  }
}
