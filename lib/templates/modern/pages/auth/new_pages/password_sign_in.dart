import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/background_screen.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/forgot_password.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';
import 'package:new_big_boss/templates/modern/widgets/reactive_textfield.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../home/home_page.dart';

class PasswordSignIn extends StatefulWidget {
  final bool loginReq;
  const PasswordSignIn({super.key, this.loginReq = false});

  @override
  State<PasswordSignIn> createState() => _PasswordSignInState();
}

class _PasswordSignInState extends State<PasswordSignIn> {
  final AuthController controller = Get.find();

  final mobileController = TextEditingController();
  final pwdController = TextEditingController();

  static const String pwdPattern = r'^.{8,16}$';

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
        Validators.pattern(pwdPattern),
      ],
    ),
  });

  final RxBool isFormValid = false.obs;

  @override
  void initState() {
    super.initState();

    // Listen to form changes and update RxBool
    form.valueChanges.listen((_) {
      isFormValid.value = form.valid;
    });

    // Initial validity
    isFormValid.value = form.valid;
  }

  @override
  Widget build(BuildContext context) {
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
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          identifier: "input_mobile_no",
                          child: ReactiveCustomTextField(
                            label: 'Mobile number',
                            validationMsg: {
                              'required': (error) =>
                                  'Mobile number cannot be empty',
                              'pattern': (error) => 'Invalid mobile number',
                            },
                            controller: mobileController,
                            formControl: mobileNo,
                            isReq: true,
                            isNumber: true,
                            isLabelBold: true,
                            hintText: "Enter your mobile number",
                            onChange: (v) {
                              int cP =
                                  mobileController.selection.baseOffset;
                              final value =
                                  v.replaceAll(RegExp(r'\D'), '');

                              mobileController.text = value;
                              if (int.tryParse(mobileController.text) == null &&
                                  value.isNotEmpty) {
                                mobileController.text = value.substring(
                                    0, value.length - 1 != -1 ? value.length - 1 : 0);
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
                            },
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
                            validationMsg: {
                              'required': (error) =>
                                  'Password cannot be empty',
                              'pattern': (error) =>
                                  'Password must be 8-16 characters long',
                            },
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: TextButton(
                            onPressed: () => Get.to(() => const ForgotPasswordPage()),
                            child: Text(
                              "Forgot password",
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.textColor
                                        : ColorConstantsdarkTheme.primaryColor,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.textColor
                                        : ColorConstantsdarkTheme.primaryColor,
                                  ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        Obx(() => controller.startLoading
                            ? customLoading()
                            : Obx(() => customElevatedButton(
                                  isRounded: true,
                                  backColor:
                                      Theme.of(context).brightness == Brightness.light
                                          ? ColorConstantsTheme.primaryColor
                                              .withOpacity(
                                                  isFormValid.value ? 1 : 0.6)
                                          : ColorConstantsdarkTheme.primaryColor
                                              .withOpacity(
                                                  isFormValid.value ? 1 : 0.6),
                                  text: "Sign In",
                                  textColor:
                                      Theme.of(context).brightness == Brightness.light
                                          ? ColorConstantsdarkTheme.textColor
                                          : ColorConstantsTheme.textColor,
                                  onTap: () async {
                                    if (form.valid) {
                                      overlayLoading(
                                        controller.handleSignIn(
                                          mobileNo: mobileNo.value,
                                          password: pwd.value,
                                          onSuccess: () => Get.offAll(() => HomePage()),
                                          onError: (msg) => overlaySnackBar(
                                              message: msg, error: true),
                                        ),
                                      );
                                    }
                                  },
                                ))),
                      ],
                    ),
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
