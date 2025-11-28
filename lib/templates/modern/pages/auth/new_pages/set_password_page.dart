import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/modern/pages/profile/pages/edit_profile_page.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/miniwidgets.dart';
import '../../../widgets/reactive_textfield.dart';
import '../../home/home_page.dart';
class SetPasswordPage extends StatefulWidget {
  final OTPType otpType;

  const SetPasswordPage({super.key, required this.otpType});

  @override
  State<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends State<SetPasswordPage> {
  final AuthController controller = Get.find<AuthController>();

  late final TextEditingController pwdController;
  late final TextEditingController confirmPwdController;
  late final FormGroup form;

  @override
  void initState() {
    super.initState();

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
            Validators.pattern(StringConstants.pwdPattern),
          ],
        ),
      },
      validators: [
        Validators.delegate((control) {
          final form = control as FormGroup;
          final password = form.control('password').value as String?;
          final confirmPassword = form.control('confirmPassword').value as String?;
          if (password == null || confirmPassword == null) return null;
          return password != confirmPassword ? {'passwordMismatch': true} : null;
        })
      ],
    );
  }

  @override
  void dispose() {
    pwdController.dispose();
    confirmPwdController.dispose();
    super.dispose();
  }

  Widget skipBtn(BuildContext context) {
    final primaryColor = Theme.of(context).brightness == Brightness.light
        ? ColorConstantsTheme.primaryColor
        : ColorConstantsdarkTheme.primaryColor;

    return InkWell(
      onTap: () {
        if (widget.otpType == OTPType.registration) {
          controller.password = "";
          overlayLoading(controller.registerPhoneUser(
            isSkip: true,
            onError: (msg) => overlaySnackBar(message: msg, error: true),
            onSuccess: () => Get.offAll(() => const EditProfilePage(isNewUser: true)),
          ));
        } else {
          overlayLoading(controller.getMemberInfo(
            onSuccess: () => Get.offAll(() => HomePage()),
          ));
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.r, horizontal: 20.r),
        child: Text(
          'Skip for now',
          style: TextStyle(
            decoration: TextDecoration.underline,
            fontSize: 16.sp,
            color: primaryColor,
            decorationColor: primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pwd = form.control('password');
    final confirmPwd = form.control('confirmPassword');

    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: ReactiveForm(
            formGroup: form,
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 30.r),
              children: [
                pageTitle(
                    widget.otpType == OTPType.registration || widget.otpType == OTPType.setNewPwd
                        ? "Create Password"
                        : "New Password",
                    context),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Password must be at least 8 characters, uppercase, lowercase and special characters',
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.greyColor
                          : ColorConstantsdarkTheme.textColor,
                      fontSize: 14.r,
                      height: 1.1.r,
                      letterSpacing: 0.3.r,
                    ),
                  ),
                ),
                Semantics(
                  identifier: "input_password",
                  child: ReactiveCustomTextField(
                    label: 'Password',
                    formControl: pwd,
                    isReq: true,
                    isLabelBold: true,
                    hintText: "Enter your password",
                    hideText: true,
                    maxLines: 1,
                    validationMsg: {
                      'required': (_) => 'Password is required',
                      'minLength': (_) => 'Password must be at least 8 characters',
                      'pattern': (_) =>
                          'Must include uppercase, lowercase & special character',
                    },
                    controller: pwdController,
                    suffix: const SizedBox(),
                    onChange: (v) {
                      v = v.trim();
                      final clean = v.replaceAll(RegExp(r'\s'), '');
                      pwdController.text = clean.length > 16 ? clean.substring(0, 16) : clean;
                      pwdController.selection = TextSelection.fromPosition(
                        TextPosition(offset: pwdController.text.length),
                      );
                      pwd.value = pwdController.text;
                    },
                  ),
                ),
                Semantics(
                  identifier: "input_confirm_password",
                  child: ReactiveCustomTextField(
                    label: 'Confirm password',
                    formControl: confirmPwd,
                    isLabelBold: true,
                    isReq: true,
                    suffix: const SizedBox(),
                    hintText: "Enter your password",
                    controller: confirmPwdController,
                    hideText: true,
                    validationMsg: {
                      'required': (_) => 'Please confirm your password',
                      'passwordMismatch': (_) => 'Passwords do not match',
                      'minLength': (_) => 'Password must be at least 8 characters',
                      'pattern': (_) =>
                          'Must include uppercase, lowercase & special character',
                    },
                    maxLines: 1,
                    onChange: (v) {
                      v = v.trim();
                      final clean = v.replaceAll(RegExp(r'\s'), '');
                      confirmPwdController.text =
                          clean.length > 16 ? clean.substring(0, 16) : clean;
                      confirmPwdController.selection = TextSelection.fromPosition(
                        TextPosition(offset: confirmPwdController.text.length),
                      );
                      confirmPwd.value = confirmPwdController.text;
                    },
                  ),
                ),
                const SizedBox(height: 30),
                Column(
                  children: [
                    Semantics(
                      identifier: "btn_set_pwd",
                      child: ReactiveFormConsumer(
                        builder: (context, _, child) {
                          return customElevatedButton(
                            isRounded: true,
                            text: "Set Password",
                            textColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsdarkTheme.textColor
                                    : ColorConstantsTheme.textColor,
                            backColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.primaryColor.withOpacity(form.valid ? 1 : 0.6)
                                    : ColorConstantsdarkTheme.primaryColor.withOpacity(form.valid ? 1 : 0.6),
                            onTap: () {
                              if (form.valid) {
                                controller.password = confirmPwd.value;
                                if (widget.otpType == OTPType.registration) {
                                  overlayLoading(controller.registerPhoneUser(
                                    onError: (msg) => overlaySnackBar(message: msg, error: true),
                                    onSuccess: () => Get.offAll(() => const EditProfilePage(isNewUser: true)),
                                    isSkip: false,
                                  ));
                                } else {
                                  overlayLoading(controller.setMobilePassword(
                                    otpType: widget.otpType,
                                    onError: (msg) => overlaySnackBar(message: msg, error: true),
                                    onSuccess: (msg) {
                                      if (widget.otpType == OTPType.setNewPwd) {
                                        Get.offAll(() => HomePage());
                                      } else {
                                        Get.offAll(() => const NewLoginPage());
                                        overlaySnackBar(
                                            message: "Your password has been successfully updated");
                                      }
                                    },
                                  ));
                                }
                              } else {
                                form.markAllAsTouched();
                                form.updateValueAndValidity();
                              }
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    skipBtn(context),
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
