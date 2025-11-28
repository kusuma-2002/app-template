import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/cutom_snackbar.dart';

class OtpCounter extends StatelessWidget {
  // final bool isRegister;
  final OTPType otpType;
  final TextEditingController textEditingController;
  const OtpCounter(
      {super.key, required this.otpType, required this.textEditingController});

  Widget text(String time, BuildContext context) {
    return Text(
      time,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT3.subtextColor
            : ColorConstantsdarkThemeT3.subtextColor,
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
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: RichText(
                    textAlign: TextAlign.left,
                    text: TextSpan(
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontSize: 12.r,
                        letterSpacing: 0.2,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.textColor
                            : ColorConstantsdarkThemeT3.textColor,
                      ),
                      children: [
                        const TextSpan(text: "Resend OTP after "),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: TweenAnimationBuilder(
                            tween: Tween<double>(begin: 60, end: 0.0),
                            duration: const Duration(seconds: 60),
                            builder: (_, double seconds, child) {
                              if (seconds.toInt() <= 1) {
                                Future.delayed(
                                    const Duration(milliseconds: 900),
                                    () => controller.showTimer.value = false);
                              }

                              final timeText = seconds.toInt() <= 9
                                  ? '00 : 0${seconds.toInt()}'
                                  : '00 : ${seconds.toInt()}';

                              return Text(
                                timeText,
                                style: TextStyle(
                                  // decoration: TextDecoration.underline,
                                  fontSize: 12.r,
                                  letterSpacing: 0.2,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.textColor
                                      : ColorConstantsdarkThemeT3.textColor,
                                ),
                              );
                            },
                          ),
                        ),
                        const TextSpan(text: " secs"),
                      ],
                    ),
                  ),
                )
              : Obx(() => RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: "Resend OTP",
                      style: TextStyle(
                        fontFamily: "Lato",
                        letterSpacing: 0.1.w,
                        decoration: TextDecoration.underline,
                        fontSize: 12.r,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.deleteIconColor
                                .withOpacity(controller.startLoading ? 0.6 : 1)
                            : ColorConstantsdarkThemeT3.deleteIconColor
                                .withOpacity(controller.startLoading ? 0.6 : 1),
                        fontWeight: FontWeight.w400,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          if (controller.startLoading) return;

                          textEditingController.clear();
                          controller.resendOTPFn(
                            onError: (msg) =>
                                overlaySnackBar(message: msg, error: true),
                            onSuccess: (msg) => overlaySnackBar(message: msg),
                          );
                        },
                    ),
                  )),
        ),
      ],
    );
  }
}
