/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// OTPPage includes an input field, a countdown timer, and buttons for cancellation or verification.

/// Modifications:
///
///

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/home/home_page.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/set_password_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:url_launcher/link.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../background_screen.dart';
import '../../home/home_page.dart';
import '../widgets/otp_boxes.dart';
import '../widgets/otp_counter.dart';
import 'set_password_page.dart';

class OTPPage extends GetView<AuthController> {
  final OTPType otpType;

  final bool ifNewUser;
  const OTPPage({super.key, required this.otpType, required this.ifNewUser});

  @override
  Widget build(BuildContext context) {
    final TextEditingController textEditingController = TextEditingController();

    Future.delayed(const Duration(milliseconds: 100), () {
      controller.setLoading = false;
      controller.otp.value = "";
    });

    var form = controller.otpForm(otpType: otpType);
    final isAgree = form.control('agree') as FormControl<bool>;
    final otp = form.control('otp');

    if (!ifNewUser) {
      isAgree.value = true;
    }
    textEditingController.addListener(() {
      otp.value = textEditingController.text;

      // controller.otp.value = textEditingController.text;
    });

    Future<void> verifyOTP() async {
      final isVerified = controller.verifyAppifyOTP(
          onError: (msg) => overlaySnackBar(message: msg, error: true));
      if (!isVerified) return;

      if (otpType == OTPType.signIn) {
        overlayLoading(controller.getMemberInfo(
            onSuccess: () => Get.offAll(() => const HomePage())));
        return;
      }
      Get.off(() => SetPasswordPage(otpType: otpType));
    }

    return Backgroundscreen(
      page: Align(
        alignment: Alignment.topCenter,
        child: Container(
          constraints: BoxConstraints(maxWidth: 600.r),
          child: Scaffold(
            appBar: AppBar(
              leading: customBackButton(context),
            ),
            body: SafeArea(
              child: Stack(
                children: [
                  ListView(
                    padding: EdgeInsets.symmetric(horizontal: 22.r),
                    children: [
                      Image.asset("lib/assets/images/icon_tr.png",
                          width: 120.r, height: 120.r),
                      Padding(
                          padding: EdgeInsets.symmetric(vertical: 10.r),
                          child: title("OTP Verification", context)),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: RichText(
                            textAlign: TextAlign.start,
                            text: TextSpan(
                                text:
                                    "We’ve just send you 6 digits OTP to your\n",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        height: 1.4.r,
                                        letterSpacing: 0.3.r,
                                        fontSize: 15.r,
                                        color: ColorConstants.bigTextColor
                                            .withOpacity(0.54)
                                        // color: Colors.black54
                                        ),
                                children: [
                                  TextSpan(
                                      text: "+91\t${controller.emailOrNo}\t",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: ColorConstants.bigTextColor
                                              .withOpacity(0.87)
                                          //  Colors.black87
                                          )),
                                  TextSpan(
                                    text: 'OTP is valid for 15mins only',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                            height: 1.4.r,
                                            letterSpacing: 0.3.r,
                                            fontSize: 15.r,
                                            color: ColorConstants.boxColor
                                                .withOpacity(0.54)
                                            // color: Colors.black54
                                            ),
                                  )
                                ])),
                      ),
                      Semantics(
                          identifier: "input_otp_field",
                          child: OTPTextField(
                              textEditingController: textEditingController)),
                      OtpCounter(
                          otpType: otpType,
                          textEditingController: textEditingController),
                      if (ifNewUser)
                        ListTile(
                          horizontalTitleGap: 0,
                          contentPadding: const EdgeInsets.all(0),
                          leading: Theme(
                            data: Theme.of(context).copyWith(
                                unselectedWidgetColor:
                                    ColorConstants.primaryColor),
                            child: ReactiveCheckbox(
                              formControl: isAgree,
                              key: const ValueKey("checkbx_tc"),
                              checkColor: ColorConstants.primaryTextColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                              activeColor: ColorConstants.primaryColor,
                            ),
                          ),
                          title: Link(
                              uri: Uri.parse(StringConstants.termsAndCon),
                              target: LinkTarget.self,
                              builder: (context, openLink) {
                                return RichText(
                                    key: const ValueKey("link_tc"),
                                    text: TextSpan(
                                        text: "I agree with the \t",
                                        children: [
                                          TextSpan(
                                              text: "Terms of Services",
                                              style: TextStyle(
                                                  color: ColorConstants
                                                      .primaryColor,
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.4),
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = () => openLink != null
                                                    ? openLink()
                                                    : () {})
                                        ],
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                color:
                                                    ColorConstants.bigTextColor,
                                                // color: Colors.black,
                                                fontSize: 11.r)));
                              }),
                        ),
                      const SizedBox(
                        height: 20,
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ReactiveForm(
                              formGroup: form,
                              child: ReactiveFormConsumer(
                                builder: (context, formGroup, child) {
                                  final otpLength = controller.otp.value.length;

                                  final bool isFormValid = formGroup.valid;

                                  final bool isActive =
                                      otpLength == 6 && isFormValid;

                                  return SizedBox(
                                    width: 157.r,
                                    child: customElevatedButton(
                                        isRounded: true,
                                        backColor: ColorConstants.primaryColor
                                            .withOpacity(
                                          isActive ? 1 : 0.7,
                                        ),
                                        text: "Verify OTP",
                                        onTap: () {
                                          if (isActive) {
                                            verifyOTP();
                                          }
                                        }),
                                  );
                                },
                              )),
                        ),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
