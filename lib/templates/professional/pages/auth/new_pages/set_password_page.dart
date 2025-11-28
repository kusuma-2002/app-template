import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/professional/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/professional/pages/profile/pages/edit_profile_page.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/reactive_textfield.dart';
import '../../home/home_page.dart';
import '../../profile/account_page.dart';

class SetPasswordPage extends StatefulWidget {
  final OTPType otpType;
  const SetPasswordPage({super.key, required this.otpType});

  @override
  State<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends State<SetPasswordPage> {
  late AuthController controller;
  late TextEditingController pwdController;
  late TextEditingController confirmPwdController;
  late FormGroup form;
  late FormControl<String> pwd;
  late FormControl<String> confirmPwd;

  @override
  void initState() {
    super.initState();
    controller = Get.find<AuthController>();
    pwdController = TextEditingController();
    confirmPwdController = TextEditingController();

    form = FormGroup(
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

    pwd = form.control('password') as dynamic;
    confirmPwd = form.control('confirmPassword') as dynamic;
  }

  @override
  void dispose() {
    pwdController.dispose();
    confirmPwdController.dispose();
    form.dispose();
    super.dispose();
  }

  Map<String, dynamic>? passwordsMatch(AbstractControl<dynamic> control) {
    final password = control.value['password'] as String?;
    final confirmPassword = control.value['confirmPassword'] as String?;

    if (password != confirmPassword) {
      return {'passwordMismatch': true};
    }
    return null;
  }

  // Widget skipButton(OTPType otpType, BuildContext context) {
  //   return customOutlineButton(
  //       outlineColor: Theme.of(context).brightness == Brightness.light
  //           ? ColorConstantsThemeT2.primaryColor
  //           : ColorConstantsdarkThemeT2.primaryColor,
  //       text: "Skip",
  //       onTap: () {
  //         if (otpType == OTPType.setNewPwd) {
  //           overlayLoading(controller.getMemberInfo(
  //               onSuccess: () => Get.offAll(() => HomePage())));
  //           print("==============Sign in ==> HomePage");
  //         } else if (otpType == OTPType.registration) {
  //           controller.password = "";
  //           overlayLoading(controller.registerPhoneUser(
  //               onError: (msg) => overlaySnackBar(message: msg, error: true),
  //               onSuccess: () => Get.offAll(() => const AccountPage()),
  //               isSkip: true));
  //           print("==============registration ==> Profile page");
  //         }
  //       });
  // }

  Widget skipBtn(OTPType otpType) {
    return customOutlineButton(
      text: "Skip",
      isRoundedHaf: true,
      outlineColor: ColorConstantsThemeT2.primaryColor,
      onTap: () {
        if (otpType == OTPType.registration) {
          controller.password = "";
          overlayLoading(controller.registerPhoneUser(
            isSkip: true,
            onError: (msg) => overlaySnackBar(message: msg, error: true),
            // onSuccess: () => Get.offAll(() => HomePage()),
            onSuccess: () => Get.offAll(() => const ProfileEditScreen(
                  isNewUser: true,
                )),
          ));
        } else {
          overlayLoading(controller.getMemberInfo(
            onSuccess: () => Get.offAll(() => HomePage()),
          ));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: ReactiveForm(
            formGroup: form,
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 15.r),
              children: [
                title(
                    widget.otpType == OTPType.registration ||
                            widget.otpType == OTPType.setNewPwd
                        ? "Create Password"
                        : "New Password",
                    context),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                          child: Text(
                        'Password must be at least 8 characters, uppercase, lowercase and special characters',
                        style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.subtextColor
                                    : ColorConstantsdarkThemeT2.subtextColor,
                            fontSize: 12.6.r,
                            height: 1.1.r,
                            letterSpacing: 0.3.r),
                      ))
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Semantics(
                    identifier: "input_password",
                    // textField: true,
                    child: ReactiveCustomTextField(
                      label: 'Password',
                      formControl: pwd,
                      isReq: true,
                      hintText: "Enter your password",
                      hideText: true,
                      maxLines: 1,
                      autofocus: false,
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
                const SizedBox(
                  height: 20,
                ),
                Semantics(
                    identifier: "input_confirm_password",
                    child: ReactiveCustomTextField(
                      label: 'Confirm password',
                      formControl: confirmPwd,
                      isReq: true,
                      suffix: const SizedBox(),
                      hintText: "Enter your password",
                      controller: confirmPwdController,
                      hideText: true,
                      maxLines: 1,
                      autofocus: false,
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
                    Semantics(
                      identifier: "btn_set_pwd",
                      child: ReactiveFormConsumer(builder: (context, _, child) {
                        return SizedBox(
                          width: 224.w,
                          child: customElevatedButton(
                              isRounded: true,
                              // isRoundedHaf: true,
                              text: "Set password",
                              backColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                      .withOpacity(form.valid ? 1 : 0.3)
                                  : ColorConstantsdarkThemeT2.primaryColor
                                      .withOpacity(form.valid ? 1 : 0.3),
                              onTap: () {
                                if (form.valid) {
                                  controller.password = confirmPwd.value!;
                                  if (widget.otpType == OTPType.registration) {
                                    overlayLoading(controller.registerPhoneUser(
                                        onError: (msg) => overlaySnackBar(
                                            message: msg, error: true),
                                        onSuccess: () => Get.offAll(
                                            () => const ProfileEditScreen(
                                                  isNewUser: true,
                                                )),
                                        isSkip: false));
                                  } else {
                                    overlayLoading(controller.setMobilePassword(
                                        otpType: widget.otpType,
                                        onError: (msg) => overlaySnackBar(
                                            message: msg, error: true),
                                        onSuccess: (msg) {
                                          if (widget.otpType ==
                                              OTPType.setNewPwd) {
                                            Get.offAll(() => HomePage());
                                          } else {
                                            Get.offAll(() => const NewLoginPage(
                                                  loginpage: true,
                                                ));
                                            overlaySnackBar(
                                                message:
                                                    "Your password has been successfully updated");
                                          }
                                        }));
                                  }
                                } else {
                                  form.markAllAsTouched();
                                  form.updateValueAndValidity();
                                }
                              }),
                        );
                      }),
                    ),
                    const SizedBox(
                      width: 20,
                    ),
                    SizedBox(width: 76.r, child: skipBtn(widget.otpType)),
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
