/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// LoginPage includes a mobile number field with validation to ensure a 10-digit input, a password field.
/// buttons for signing in, signing up, and resetting passwords.
///  Users can also skip login to directly access the home page.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/constants/enum.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/otp_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../../widgets/reactive_text_field.dart';
import '../../background_screen.dart';
import '../pages/otp_page.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// Appify@123
class OtpSignin extends GetView<AuthController> {
  final bool loginReq;
  final bool isRegister;
  const OtpSignin({super.key, this.loginReq = false, this.isRegister = true});

  @override
  Widget build(BuildContext context) {
    final otpMobileNoController = TextEditingController();

    final form = FormGroup({
      'otpMobileNo': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^\d{10}$'),
        ],
      ),
    });

    final otpMobileNo = form.control('otpMobileNo');

    Widget sendOTPBtn() {
      // return Obx(
      //   () => controller.startLoading
      //       ? customLoading()
      //       :
      return Container(
        width: 170,
        constraints: const BoxConstraints(maxWidth: 170),
        child: ReactiveFormConsumer(builder: (context, form, child) {
          return customElevatedButton(
              isRounded: true,
              backColor:
                  ColorConstants.primaryColor.withOpacity(form.valid ? 1 : 0.6),
              text: "Generate OTP",
              onTap: () {
                if (form.valid) {
                  controller.emailOrNo = otpMobileNo.value;
                  overlayLoading(controller.generateOtp(
                      onSuccess: (
                              {required OTPType otpType,
                              required bool ifNewUser}) =>
                          Get.to(() =>
                              OTPPage(ifNewUser: ifNewUser, otpType: otpType)),
                      onError: (msg) =>
                          overlaySnackBar(message: msg, error: true)));
                }
              });
        }),
      );
      // );
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Backgroundscreen(
        page: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ReactiveForm(
                    formGroup: form,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.r,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ReactiveCustomTextField(
                                  controller: otpMobileNoController,
                                  formControl: otpMobileNo,
                                  isReq: true,
                                  isNumber: true,
                                  hintText: "Mobile Number",
                                  onChange: (v) {
                                    int cP = otpMobileNoController
                                        .selection.baseOffset;
                                    String value =
                                        v.replaceAll(RegExp(r'\D'), '');
                                    List<String> allowedFirstDigits = [
                                      '6',
                                      '7',
                                      '8',
                                      '9'
                                    ];

                                    if (value.isNotEmpty &&
                                        !allowedFirstDigits
                                            .contains(value[0])) {
                                      otpMobileNoController.text = "";
                                      otpMobileNo.value = "";
                                      cP = 0;
                                    } else {
                                      otpMobileNoController.text = value;

                                      if (otpMobileNoController.text.length >
                                          10) {
                                        otpMobileNoController.text =
                                            value.substring(0, 10);
                                      }

                                      if (cP >
                                          otpMobileNoController.text.length) {
                                        cP = otpMobileNoController.text.length;
                                      }

                                      otpMobileNo.value =
                                          otpMobileNoController.text;
                                    }

                                    otpMobileNoController.selection =
                                        TextSelection.fromPosition(
                                      TextPosition(offset: cP),
                                    );
                                  },
                                ),
                                SizedBox(height: 20.r),
                                Row(
                                  children: [
                                    Expanded(
                                        //   child: Obx(() {
                                        //   return controller.startLoading
                                        //       ? customLoading()
                                        //       : sendOTPBtn();
                                        // })
                                        child: sendOTPBtn())
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
