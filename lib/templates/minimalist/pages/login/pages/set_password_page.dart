/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The SetPasswordPage is a Flutter screen designed for setting a new password, applicable to both registration and password recovery.
///  Password rules are displayed to guide users, highlighting requirements like a minimum of 8 characters, uppercase, lowercase, and special symbols.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/home/home_page.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/new_login_page.dart';
// import 'package:new_big_boss/templates/base/pages/profile/edit_profile_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../../widgets/reactive_text_field.dart';
import '../../background_screen.dart';
import '../../home/home_page.dart';
import '../../profile/edit_profile_page.dart';
import 'new_login_page.dart';

class SetPasswordPage extends GetView<AuthController> {
  final OTPType otpType;
  const SetPasswordPage({super.key, required this.otpType});

  Widget skipButton(OTPType otpType) {
    return customOutlineButton(
        text: 'Skip',
        isRounded: true,
        isSmall: true,
        outlineColor: ColorConstants.primaryColor,
        onTap: () {
          if (otpType == OTPType.setNewPwd) {
            overlayLoading(controller.getMemberInfo(
                onSuccess: () => Get.offAll(() => const HomePage())));
            print("==============Sign in ==> HomePage");
          } else if (otpType == OTPType.registration) {
            controller.password = "";
            overlayLoading(controller.registerPhoneUser(
                onError: (msg) => overlaySnackBar(message: msg, error: true),
                onSuccess: () =>
                    Get.offAll(() => const EditProfilePage(isNewUser: true)),
                isSkip: true));
            print("==============registration ==> Profile page");
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final pwdController = TextEditingController();
    final confirmPwdController = TextEditingController();

    Map<String, dynamic>? passwordsMatch(AbstractControl<dynamic> control) {
      final password = control.value['password'] as String?;
      final confirmPassword = control.value['confirmPassword'] as String?;

      if (password != confirmPassword) {
        return {'passwordMismatch': true};
      }
      return null;
    }

    final form = FormGroup(
      {
        'password': FormControl<String>(
          validators: [
            Validators.required,
            Validators.minLength(8),
            Validators.pattern(StringConstants.pwdPattern),
          ],
        ),
        'confirmPassword': FormControl<String>(
          validators: [
            Validators.required,
            Validators.minLength(8),
            Validators.pattern(StringConstants.pwdPattern)
          ],
        ),
      },
      validators: [Validators.delegate(passwordsMatch)],
    );

    final pwd = form.control('password');
    final confirmPwd = form.control('confirmPassword');

    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          leading: customBackButton(context),
        ),
        body: SafeArea(
          child: ReactiveForm(
            formGroup: form,
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 15.r),
              children: [
                title(
                    otpType == OTPType.registration ||
                            otpType == OTPType.setNewPwd
                        ? "Create Password"
                        : "Set New Password",
                    context),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "lib/assets/icons/minimalist/Checked.png",
                        width: 15.r,
                        height: 15.r,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(
                        "Password must be at least 8 character, uppercase, lowercase, and unique code like @#%!",
                        style: TextStyle(
                            color:
                                ColorConstants.bigTextColor.withOpacity(0.54),
                            // color: Colors.black54,
                            fontSize: 15.r,
                            height: 1.1.r,
                            letterSpacing: 0.3.r),
                      ))
                    ],
                  ),
                ),
                Semantics(
                    identifier: "input_password",
                    // textField: true,
                    child: ReactiveCustomTextField(
                      formControl: pwd,
                      prefix: SvgPicture.asset(
                          "lib/assets/icons/minimalist/Lock.svg",
                          width: 15.r,
                          height: 15.r),
                      isReq: true,
                      hintText: "Password",
                      hideText: true,
                      maxLines: 1,
                      controller: pwdController,
                      suffix: const SizedBox(),
                      onChange: (v) {
                        v.trim();
                        int cP = pwdController.selection.baseOffset;
                        final value = v.replaceAll(RegExp(r'\s'), '');
                        pwdController.text = value;
                        if (pwdController.text.length > 16) {
                          pwdController.text = value.substring(0, 16);
                        }
                        if (cP > pwdController.text.length) {
                          cP = pwdController.text.length;
                        }

                        pwdController.selection = TextSelection.fromPosition(
                          TextPosition(offset: cP),
                        );
                        pwd.value = pwdController.text;
                      },
                      //       validationMsg: {
                      //         ValidationMessage.pattern: (_) => "Enter a valid password",
                      // }
                    )),
                Semantics(
                    identifier: "input_confirm_password",
                    child: ReactiveCustomTextField(
                      formControl: confirmPwd,
                      prefix: SvgPicture.asset(
                          "lib/assets/icons/minimalist/Lock.svg",
                          width: 15.r,
                          height: 15.r),
                      isReq: true,
                      suffix: const SizedBox(),
                      hintText: "Confirm Password",
                      controller: confirmPwdController,
                      hideText: true,
                      maxLines: 1,
                      onChange: (v) {
                        v.trim();
                        int cP = confirmPwdController.selection.baseOffset;
                        final value = v.replaceAll(RegExp(r'\s'), '');
                        confirmPwdController.text = value;
                        if (confirmPwdController.text.length > 16) {
                          confirmPwdController.text = value.substring(0, 16);
                        }
                        if (cP > confirmPwdController.text.length) {
                          cP = confirmPwdController.text.length;
                        }

                        confirmPwdController.selection =
                            TextSelection.fromPosition(
                          TextPosition(offset: cP),
                        );
                        confirmPwd.value = confirmPwdController.text;
                      },
                    )),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: otpType != OTPType.forgotPwd
                          ? skipButton(otpType)
                          : const SizedBox(),
                    ),
                    const SizedBox(
                      width: 15,
                    ),
                    Expanded(
                      child: Semantics(
                        identifier: "btn_set_pwd",
                        child:
                            ReactiveFormConsumer(builder: (context, _, child) {
                          return customElevatedButton(
                              isRounded: true,
                              text: "Set Password",
                              backColor: ColorConstants.primaryColor
                                  .withOpacity(form.valid ? 1 : 0.6),
                              onTap: () {
                                if (form.valid) {
                                  controller.password = confirmPwd.value;
                                  if (otpType == OTPType.registration) {
                                    overlayLoading(controller.registerPhoneUser(
                                        onError: (msg) => overlaySnackBar(
                                            message: msg, error: true),
                                        onSuccess: () => Get.offAll(() =>
                                            const EditProfilePage(
                                                isNewUser: true)),
                                        isSkip: false));
                                  } else {
                                    overlayLoading(controller.setMobilePassword(
                                        otpType: otpType,
                                        onError: (msg) => overlaySnackBar(
                                            message: msg, error: true),
                                        onSuccess: (msg) {
                                          if (otpType == OTPType.setNewPwd) {
                                            Get.offAll(() => const HomePage());
                                          } else {
                                            Get.offAll(
                                                () => const NewLoginPage());
                                            overlaySnackBar(message: msg);
                                          }
                                        }));
                                  }
                                } else {
                                  form.markAllAsTouched();
                                  form.updateValueAndValidity();
                                }
                              });
                        }),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
