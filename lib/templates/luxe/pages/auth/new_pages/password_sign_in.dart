import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/custom_textform_field.dart';
import '../../../widgets/mini_widget.dart';
import '../../home/home_page.dart';
import 'forgot_password.dart';

class PasswordSignIn extends StatefulWidget {
  final bool loginReq;
  const PasswordSignIn({super.key, this.loginReq = false});

  @override
  State<PasswordSignIn> createState() => _PasswordSignInState();
}

class _PasswordSignInState extends State<PasswordSignIn> {
  final AuthController controller = Get.find<AuthController>();

  late final TextEditingController mobileController;
  late final TextEditingController pwdController;
  late final FormGroup form;

  @override
  void initState() {
    super.initState();
    mobileController = TextEditingController();
    pwdController = TextEditingController();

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
          Validators.pattern(
              r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&#]).{8,16}$'),
        ],
      ),
    });
  }

  @override
  void dispose() {
    mobileController.dispose();
    pwdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobileNo = form.control('mobile');
    final pwd = form.control('password');

    return Backgroundscreen(
      page: Column(
        children: [
          Expanded(
            child: ReactiveForm(
              formGroup: form,
              child: SingleChildScrollView(
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 25.r, vertical: 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextFormField(
                        controller: mobileController,
                        keyboardType: TextInputType.phone,
                        onChanged: (v) {
                          final value = v
                              .replaceAll(RegExp(r'\D'), '')
                              .substring(0, v.length > 10 ? 10 : v.length);
                          mobileController.text = value;
                          mobileController.selection =
                              TextSelection.fromPosition(
                                  TextPosition(offset: value.length));
                          mobileNo.value = value;
                        },
                        label: 'Mobile number',
                      ),
                      SizedBox(height: 10.h),
                      CustomTextFormField(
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

                          pwdController.selection = TextSelection.fromPosition(
                            TextPosition(offset: cP),
                          );

                          form.control('password').value = pwdController.text;
                        },
                      ),
                      SizedBox(height: 13.h),
                      TextButton(
                        onPressed: () =>
                            Get.to(() => const ForgotPasswordPage()),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        child: Text(
                          "Forgot password?",
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      SizedBox(height: 23.h),
                      Obx(() => controller.startLoading
                          ? customLoading()
                          : ReactiveFormConsumer(
                              builder: (context, form, child) {
                              return customElevatedButton(
                                textColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.buttontextcolor
                                    : ColorConstantsdarkThemeT3.buttontextcolor,
                                backColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.primaryColor
                                        .withOpacity(form.valid ? 1 : 0.5)
                                    : ColorConstantsdarkThemeT3.primaryColor
                                        .withOpacity(form.valid ? 1 : 0.5),
                                text: "Login",
                                onTap: () async {
                                  if (form.valid) {
                                    overlayLoading(controller.handleSignIn(
                                        mobileNo: mobileNo.value,
                                        password: pwd.value,
                                        onSuccess: () =>
                                            Get.offAll(() => HomePage()),
                                        onError: (msg) => overlaySnackBar(
                                            message: msg, error: true)));
                                  }
                                },
                              );
                            })),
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
