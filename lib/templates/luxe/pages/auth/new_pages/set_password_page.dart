import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/luxe/pages/profile/pages/edit_profile_page.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/custom_textform_field.dart';
import '../../../widgets/mini_widget.dart';
import '../../home/home_page.dart';
import 'login_page.dart';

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

  @override
  void initState() {
    super.initState();

    // Initialize controllers
    controller = Get.find<AuthController>();
    pwdController = TextEditingController();
    confirmPwdController = TextEditingController();

    // Initialize form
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
            Validators.pattern(StringConstants.pwdPattern),
          ],
        ),
      },
      validators: [Validators.delegate(passwordsMatch)],
    );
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

  Widget skipBtn(OTPType otpType, BuildContext context) {
    return TextButton(
      onPressed: () {
        if (otpType == OTPType.registration) {
          controller.password = "";
          overlayLoading(controller.registerPhoneUser(
            isSkip: true,
            onError: (msg) => overlaySnackBar(message: msg, error: true),
            onSuccess: () => Get.offAll(() => const EditProfilePage(
                  isNewUser: true,
                )),
          ));
        } else {
          overlayLoading(controller.getMemberInfo(
            onSuccess: () => Get.offAll(() => HomePage()),
          ));
        }
      },
      child: Text(
        'Skip for now',
        style: TextStyle(
          decoration: TextDecoration.underline,
          fontSize: 12.r,
          fontFamily: "Lato",
          fontWeight: FontWeight.w500,
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.textColor
              : ColorConstantsdarkThemeT3.textColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Container(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.emptyscreenColor
                : ColorConstantsdarkThemeT3.subtexdarktColor,
            child: Padding(
              padding: EdgeInsets.only(top: 26.h),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.backgroundBoxColor
                      : ColorConstantsdarkThemeT3.backgroundBoxColor,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(24.r)),
                ),
                child: ReactiveForm(
                  formGroup: form,
                  child: ListView(
                    padding: const EdgeInsets.all(8.0),
                    children: [
                      Padding(
                        padding: EdgeInsets.only(bottom: 3.h, top: 10.h),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: customBackButton(context),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: title(
                          widget.otpType == OTPType.registration ||
                                  widget.otpType == OTPType.setNewPwd
                              ? "Create Password"
                              : "New Password",
                          context,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 18.w, vertical: 5.h),
                        child: Text(
                          'Password must be at least 8 characters, uppercase, lowercase and special characters',
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3.subtextColor,
                            fontFamily: "Lato",
                            fontSize: 12.r,
                            height: 1.1.h,
                            letterSpacing: 0.3.r,
                          ),
                        ),
                      ),
                      SizedBox(height: 15.h),
                      Semantics(
                        identifier: "input_password",
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18.w),
                          child: CustomTextFormField(
                            label: 'Password',
                            controller: pwdController,
                            isPassword: true,
                            onChanged: (v) {
                              v = v.trim();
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

                              form.control('password').value =
                                  pwdController.text;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Semantics(
                        identifier: "input_confirm_password",
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18.w),
                          child: CustomTextFormField(
                            label: 'Confirm password',
                            controller: confirmPwdController,
                            isPassword: true,
                            onChanged: (v) {
                              v = v.trim();
                              int cP =
                                  confirmPwdController.selection.baseOffset;

                              final value = v.replaceAll(RegExp(r'\s'), '');
                              confirmPwdController.text = value;

                              if (confirmPwdController.text.length > 16) {
                                confirmPwdController.text =
                                    value.substring(0, 16);
                              }

                              if (cP > confirmPwdController.text.length) {
                                cP = confirmPwdController.text.length;
                              }

                              confirmPwdController.selection =
                                  TextSelection.fromPosition(
                                TextPosition(offset: cP),
                              );

                              form.control('confirmPassword').value =
                                  confirmPwdController.text;
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: 25.h),
                      Column(
                        children: [
                          Semantics(
                            identifier: "btn_set_pwd",
                            child: ReactiveFormConsumer(
                              builder: (context, _, child) {
                                return Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 18.w),
                                  child: customElevatedButton(
                                    isRounded: true,
                                    text: "Set Password",
                                    backColor: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3.primaryColor
                                            .withOpacity(form.valid ? 1 : 0.5)
                                        : ColorConstantsdarkThemeT3.primaryColor
                                            .withOpacity(form.valid ? 1 : 0.5),
                                    onTap: () {
                                      if (form.valid) {
                                        controller.password = form
                                            .control('confirmPassword')
                                            .value;

                                        if (widget.otpType ==
                                            OTPType.registration) {
                                          overlayLoading(
                                            controller.registerPhoneUser(
                                              onError: (msg) => overlaySnackBar(
                                                  message: msg, error: true),
                                              onSuccess: () => Get.offAll(
                                                  () => const EditProfilePage(
                                                        isNewUser: true,
                                                      )),
                                              isSkip: false,
                                            ),
                                          );
                                        } else {
                                          overlayLoading(
                                            controller.setMobilePassword(
                                              otpType: widget.otpType,
                                              onError: (msg) => overlaySnackBar(
                                                  message: msg, error: true),
                                              onSuccess: (msg) {
                                                if (widget.otpType ==
                                                    OTPType.setNewPwd) {
                                                  Get.offAll(() => HomePage());
                                                } else {
                                                  Get.offAll(() =>
                                                      const NewLoginPage(
                                                          loginpage: true));
                                                  overlaySnackBar(message: msg);
                                                }
                                              },
                                            ),
                                          );
                                        }
                                      } else {
                                        form.markAllAsTouched();
                                        form.updateValueAndValidity();
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(height: 8.h),
                          skipBtn(widget.otpType, context),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
