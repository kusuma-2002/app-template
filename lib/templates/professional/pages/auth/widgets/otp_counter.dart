import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/template2/widgets/custom_snackbar.dart';
import '../../../widgets/cutom_snackbar.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
// import '../../../widgets/custom_snackbar.dart';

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
            ? ColorConstantsThemeT2.subtextColor
            : ColorConstantsdarkThemeT2.subtextColor,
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
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Obx(
          () => controller.showTimer.value
              ? Padding(
                  padding: EdgeInsets.only(left: 80.r, bottom: 10.r),
                  child: Row(
                    children: [
                      Text(
                        textAlign: TextAlign.center,
                        "Resend code after",
                        style: TextStyle(
                            fontSize: 14.r,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.textColor
                                    : ColorConstantsdarkThemeT2.textColor,
                            letterSpacing: 0.5),
                      ),
                      SizedBox(
                        width: 50.r,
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
                                return text(
                                    ' 00 : 0${seconds.toInt()}', context);
                              }

                              return text(' 00 : ${seconds.toInt()}', context);
                            }),
                      ),
                      Text(
                        '\tsecs',
                        style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.textColor
                                    : ColorConstantsdarkThemeT2.textColor,
                            letterSpacing: 0.5,
                            fontSize: 14.r,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                )
              : Obx(() => RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: "Resend code",
                      style: TextStyle(
                        fontSize: 14.r,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.deleteIconColor
                                .withOpacity(controller.startLoading ? 0.6 : 1)
                            : ColorConstantsdarkThemeT2.deleteIconColor
                                .withOpacity(controller.startLoading ? 0.6 : 1),
                        fontWeight: FontWeight.bold,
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
