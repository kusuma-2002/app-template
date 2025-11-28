import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/gold/widgets/reactive_textfield.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../home/home_page.dart';
import 'forgot_password.dart';

class PasswordSignIn extends StatefulWidget {
  final bool loginReq;
  const PasswordSignIn({super.key, this.loginReq = false});

  @override
  State<PasswordSignIn> createState() => _PasswordSignInState();
}

class _PasswordSignInState extends State<PasswordSignIn> {
  late final AuthController controller;
  late final TextEditingController mobileController;
  late final TextEditingController pwdController;
  late final RxBool obscurePwd;
  late final FormGroup form;
  late final FormControl<String> mobileNo;
  late final FormControl<String> pwd;
  bool isFormValid = false;

  static const String pwdPattern =
      r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&#])[A-Za-z\d@$!%*?&#]{8,16}$';

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers
    controller = Get.find<AuthController>();
    mobileController = TextEditingController();
    pwdController = TextEditingController();
    obscurePwd = false.obs;

    // Initialize form
    form = FormGroup({
      'mobile': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^\d{10}$'),
        ],
      ),
      'password': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(pwdPattern),
        ],
      ),
    });

    mobileNo = form.control('mobile') as FormControl<String>;
    pwd = form.control('password') as FormControl<String>;
    
    // Listen to form changes and update button state
    form.statusChanged.listen((status) {
      setState(() {
        isFormValid = form.valid;
      });
    });
  }

  @override
  void dispose() {
    mobileController.dispose();
    pwdController.dispose();
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          width: 318.w,
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : ColorConstantsdarkThemeT4.backgroundColor,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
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
                        decorationColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT4.textPrimary
                                : ColorConstantsdarkThemeT4.textPrimary,
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  height: 15.h,
                ),

                Text(
                  "Login with password",
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.textPrimary
                        : ColorConstantsdarkThemeT4.textPrimary,
                  ),
                ),

                SizedBox(height: 20.h),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      identifier: "input_mobile_no",
                      child: ReactiveCustomTextField(
                          label: 'Mobile number',
                          controller: mobileController,
                          formControl: mobileNo,
                          isReq: true,
                          isNumber: true,
                          hintText: "Enter your mobile number",
                          onChange: (v) {
                            int cP = mobileController.selection.baseOffset;
                            final value = v.replaceAll(RegExp(r'\D'), '');

                            mobileController.text = value;
                            if (int.tryParse(mobileController.text) == null) {
                              mobileController.text = value.substring(
                                  0,
                                  value.length - 1 != -1
                                      ? value.length - 1
                                      : 0);
                            }

                            if (mobileController.text.length > 10) {
                              mobileController.text = value.substring(0, 10);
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
                        label: 'Password',
                        formControl: pwd,
                        isReq: true,
                        hintText: "Enter your password",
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

                          pwdController.selection = TextSelection.fromPosition(
                            TextPosition(offset: cP),
                          );
                          pwd.value = pwdController.text;
                        },
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Forgot Password
                    GestureDetector(
                      onTap: () => Get.to(() => const ForgotPasswordPage()),
                      child: Text(
                        "Forgot password?",
                        style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT4.textPrimary
                                  : ColorConstantsdarkThemeT4.textPrimary,
                          fontSize: 13.sp,
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w400,
                          decoration: TextDecoration.underline,
                          decorationColor:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT4.textPrimary
                                  : ColorConstantsdarkThemeT4.textPrimary,
                        ),
                      ),
                    ),

                    SizedBox(height: 40.h),

                    // Login Button
                    Obx(() => controller.startLoading
                        ?  Center(
                            child: customLoading())
                        : customElevatedButton(
                          useGradient: true,
                          isDisabled: !isFormValid,
                          onTap: () async {
                            if (!isFormValid) return;
                            overlayLoading(controller.handleSignIn(
                              mobileNo: mobileNo.value ?? '',
                              password: pwd.value ?? '',
                              onSuccess: () =>
                                  Get.offAll(() => HomePage()),
                              onError: (msg) => overlaySnackBar(
                                message: msg,
                                error: true,
                              ),
                            ));
                          },
                          text: "Login",
                        )),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}