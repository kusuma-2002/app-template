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
// import 'package:new_big_boss/utils/mini_func.dart';
// import 'package:new_big_boss/templates/base/pages/home/home_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';

import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';

import '../../../widgets/reactive_text_field.dart';
import '../../background_screen.dart';
import '../../home/home_page.dart';
import '../pages/forgot_password_page.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// Appify@123
class PasswordSignIn extends GetView<AuthController> {
  final bool loginReq;
  const PasswordSignIn({super.key, this.loginReq = false});

  @override
  Widget build(BuildContext context) {
    final mobileController = TextEditingController();
    final pwdController = TextEditingController();
    const String pwdPattern =
        r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&#])[A-Za-z\d@$!%*?&#]{8,16}$';
    final form = FormGroup({
      'mobile': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^\d{10}$'),
        ],
      ),
      'password': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(
            pwdPattern,
          ),
        ],
      ),
    });

    final mobileNo = form.control('mobile');
    final pwd = form.control('password');

    return Backgroundscreen(
      page: Column(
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
                            Semantics(
                              identifier: "input_mobile_no",
                              child: ReactiveCustomTextField(
                                  controller: mobileController,
                                  formControl: mobileNo,
                                  isReq: true,
                                  isNumber: true,
                                  hintText: "Mobile Number",
                                  onChange: (v) {
                                    int cP =
                                        mobileController.selection.baseOffset;
                                    final value =
                                        v.replaceAll(RegExp(r'\D'), '');

                                    mobileController.text = value;
                                    if (int.tryParse(mobileController.text) ==
                                        null) {
                                      mobileController.text = value.substring(
                                          0,
                                          value.length - 1 != -1
                                              ? value.length - 1
                                              : 0);
                                    }

                                    if (mobileController.text.length > 10) {
                                      mobileController.text =
                                          value.substring(0, 10);
                                    }
                                    if (cP > mobileController.text.length) {
                                      cP = mobileController.text.length;
                                    }

                                    mobileController.selection =
                                        TextSelection.fromPosition(
                                      TextPosition(offset: cP),
                                    );

                                    mobileNo.value = mobileController.text;
                                  }),
                            ),
                            Semantics(
                              identifier: "input_password",
                              child: ReactiveCustomTextField(
                                formControl: pwd,
                                isReq: true,
                                hintText: "Password",
                                hideText: true,
                                maxLines: 1,
                                controller: pwdController,
                                suffix: const SizedBox(),
                                onChange: (v) {
                                  int cP = pwdController.selection.baseOffset;
                                  final value = v.replaceAll(RegExp(r'\s'), '');
                                  pwdController.text = value;
                                  if (pwdController.text.length > 16) {
                                    pwdController.text = value.substring(0, 16);
                                  }
                                  if (cP > pwdController.text.length) {
                                    cP = pwdController.text.length;
                                  }

                                  pwdController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(offset: cP),
                                  );
                                  pwd.value = pwdController.text;
                                },
                              ),
                            ),
                            Align(
                                alignment: Alignment.topRight,
                                child: TextButton(
                                    onPressed: () => Get.to(
                                        () => const ForgotPasswordPage()),
                                    child: Text("Forgot Password ?",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                                color: ColorConstants
                                                    .primaryColor)))),
                            SizedBox(height: 20.r),
                            Obx(() => controller.startLoading
                                ? customLoading()
                                : ReactiveFormConsumer(
                                    builder: (context, form, child) {
                                    return customElevatedButton(
                                        isRounded: true,
                                        backColor: ColorConstants.primaryColor
                                            .withOpacity(form.valid ? 1 : 0.6),
                                        text: "Sign In",
                                        onTap: () async {
                                          if (form.valid) {
                                            overlayLoading(
                                                controller.handleSignIn(
                                                    mobileNo: mobileNo.value,
                                                    password: pwd.value,
                                                    onSuccess: () => Get.offAll(
                                                        () => const HomePage()),
                                                    onError: (msg) =>
                                                        overlaySnackBar(
                                                            message: msg,
                                                            error: true)));
                                          }
                                        });
                                  })),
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
    );
  }
}
