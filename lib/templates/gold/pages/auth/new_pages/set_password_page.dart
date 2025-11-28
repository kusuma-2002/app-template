import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/constants/string_constants.dart';
import 'package:new_big_boss/controller/auth_controller.dart';

import 'package:new_big_boss/templates/gold/background_screen.dart';
import 'package:new_big_boss/templates/gold/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/gold/pages/home/home_page.dart';
import 'package:new_big_boss/templates/gold/pages/profile/account_page.dart';
import 'package:new_big_boss/templates/gold/pages/profile/pages/edit_profile_page.dart';

import 'package:new_big_boss/templates/gold/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/gold/widgets/reactive_textfield.dart';
import 'package:reactive_forms/reactive_forms.dart';

class SetPasswordPage extends StatefulWidget {
  final OTPType otpType;
  
  const SetPasswordPage({super.key, required this.otpType});

  @override
  State<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends State<SetPasswordPage> {
  late final AuthController controller;
  late final TextEditingController pwdController;
  late final TextEditingController confirmPwdController;
  late final FormGroup form;
  late final FormControl<String> pwd;
  late final FormControl<String> confirmPwd;
  bool isFormValid = false;

  // Custom validator for password matching
  Map<String, dynamic>? passwordsMatch(AbstractControl<dynamic> control) {
    final password = control.value['password'] as String?;
    final confirmPassword = control.value['confirmPassword'] as String?;

    if (password != confirmPassword) {
      return {'passwordMismatch': true};
    }
    return null;
  }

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
            Validators.pattern(StringConstants.pwdPattern)
          ],
        ),
      },
      validators: [Validators.delegate(passwordsMatch)],
    );

    pwd = form.control('password') as FormControl<String>;
    confirmPwd = form.control('confirmPassword') as FormControl<String>;
    
    // Listen to form changes and update button state
    form.statusChanged.listen((status) {
      setState(() {
        isFormValid = form.valid;
      });
    });
  }

  @override
  void dispose() {
    pwdController.dispose();
    confirmPwdController.dispose();
    form.dispose();
    super.dispose();
  }

  // Skip button widget from the first file
  Widget skipBtn(OTPType otpType, BuildContext context) {
    return GestureDetector(
      child: Text(
        "Skip for now",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT4.textPrimary
              : ColorConstantsdarkThemeT4.textPrimary,
          fontSize: 13.sp,
          fontWeight: FontWeight.w400,
          fontFamily: 'Montserrat',
          decoration: TextDecoration.underline,
          decorationColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT4.textPrimary
              : ColorConstantsdarkThemeT4.textPrimary,
        ),
      ),
      onTap: () {
        if (otpType == OTPType.registration) {
          controller.password = "";
          overlayLoading(controller.registerPhoneUser(
            isSkip: true,
            onError: (msg) => overlaySnackBar(message: msg, error: true),
            onSuccess: () => Get.offAll(() => ProfileEditScreen(isNewUser: true,)),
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
    return Scaffold(
      body: Backgroundscreen(
        page: Center(
          child: SingleChildScrollView(
            child: Container(
              width: 318.w,
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness==Brightness.light? Colors.white:ColorConstantsdarkThemeT4.backgroundColor,
                borderRadius: BorderRadius.circular(28.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: ReactiveForm(
                formGroup: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back Button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: Text(
                          "Back",
                          style: TextStyle(
                            color: Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT4.textPrimary
                                : ColorConstantsdarkThemeT4.textPrimary,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Montserrat',
                            decoration: TextDecoration.underline,
                            decorationColor: Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT4.textPrimary
                                : ColorConstantsdarkThemeT4.textPrimary,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 15.h),

                    // Title
                    Text(
                      widget.otpType == OTPType.registration || widget.otpType == OTPType.setNewPwd
                          ? "Create Password"
                          : "New Password",
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT4.textPrimary
                            : ColorConstantsdarkThemeT4.textPrimary,
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // Subtitle
                    Text(
                      "Password must be at least 8 characters, uppercase, lowercase and special characters",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontFamily: 'Montserrat',
                        color: ColorConstantsThemeT4.greyColor,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Semantics(
                      identifier: "input_password",
                      child: ReactiveCustomTextField(
                        label: 'Password',
                        formControl: pwd,
                        isReq: true,
                        hintText: "Enter your password",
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
                      )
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

                          confirmPwdController.selection = TextSelection.fromPosition(
                            TextPosition(offset: cP),
                          );
                          confirmPwd.value = confirmPwdController.text;
                        },
                      )
                    ),

                    // Password Mismatch Validation
                    ReactiveFormConsumer(
                      builder: (context, form, child) {
                        if (form.hasErrors && 
                            form.errors.containsKey('passwordMismatch') &&
                            confirmPwd.touched && pwd.touched) {
                          return Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Text(
                              'Passwords do not match',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 12.sp,
                              ),
                            ),
                          );
                        }
                        return SizedBox.shrink();
                      },
                    ),

                    SizedBox(height: 20.h),

                    // Set Password Button Row
                    Semantics(
                      identifier: "btn_set_pwd",
                      child: Container(
                        child: customElevatedButton(
                          useGradient: true,
                          isDisabled: !isFormValid,
                          text: "Set Password",
                          onTap: () {
                            if (!isFormValid) return;
                            
                            controller.password = confirmPwd.value ?? '';
                            if (widget.otpType == OTPType.registration) {
                              overlayLoading(controller.registerPhoneUser(
                                  onError: (msg) => overlaySnackBar(
                                      message: msg, error: true),
                                  onSuccess: () => Get.offAll(
                                      () => const ProfileEditScreen(isNewUser: true,)),
                                  isSkip: false));
                            } else {
                              overlayLoading(controller.setMobilePassword(
                                  otpType: widget.otpType,
                                  onError: (msg) => overlaySnackBar(
                                      message: msg, error: true),
                                  onSuccess: (msg) {
                                    if (widget.otpType == OTPType.setNewPwd) {
                                      Get.offAll(() => HomePage());
                                    } else {
                                      Get.offAll(() => const NewLoginPage(
                                            loginpage: true,
                                          ));
                                      overlaySnackBar(message: msg);
                                    }
                                  }));
                            }
                          },
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 10.h),
                  
                    Center(child: skipBtn(widget.otpType, context))
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}