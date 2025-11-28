// Company: ThreadNest Fashions.
// Author: Saritha
// Version: 1.0
// Date: 2024-11-14

// Description:
// The `RegisterPage` allows users to create an account or perform actions like resetting their
// password or changing their mobile number by entering an OTP sent to their phone.
// Users must agree to the terms before proceeding with the verification process.

// Modifications:

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/otp_page.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';

import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/miniwidgets.dart';
import '../../../widgets/reactive_textfield.dart';
class ForgotPasswordPage extends StatefulWidget {
  final OTPType otpType;

  const ForgotPasswordPage({super.key, this.otpType = OTPType.forgotPwd});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final AuthController controller = Get.find<AuthController>();

  late final TextEditingController mobileController;
  late final FormGroup form;

  @override
  void initState() {
    super.initState();

    mobileController = TextEditingController();

    form = FormGroup({
      'mobile': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^[0-9]{10}$'),
        ],
      ),
      'agree': FormControl<bool>(validators: [Validators.requiredTrue]),
    });

    if (widget.otpType == OTPType.forgotPwd) {
      form.control('agree').value = true;
    }
  }

  @override
  void dispose() {
    mobileController.dispose();
    super.dispose();
  }

  Widget sendOTPBtn() {
    return Obx(() => controller.startLoading
        ? customLoading()
        : ReactiveFormConsumer(builder: (context, form, child) {
            return customElevatedButton(
              backColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor.withOpacity(form.valid ? 1 : 0.6)
                  : ColorConstantsdarkTheme.primaryColor.withOpacity(form.valid ? 1 : 0.6),
              text: "Send OTP",
              textColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsdarkTheme.textColor
                  : ColorConstantsTheme.textColor,
              onTap: () {
                if (form.valid) {
                  controller.emailOrNo = form.control('mobile').value;
                  if (widget.otpType == OTPType.registration) {
                    controller.handleRegister(
                      onError: (msg) => overlaySnackBar(message: msg, error: true),
                      onSuccess: ({required OTPType otpType}) =>
                          Get.to(() => OTPPage(otpType: otpType, ifNewUser: true)),
                    );
                  } else if (widget.otpType == OTPType.forgotPwd) {
                    controller.handleForgotPwd(
                      onSuccess: ({required OTPType otpType}) =>
                          Get.to(() => OTPPage(otpType: otpType, ifNewUser: false)),
                      onError: (msg) => overlaySnackBar(
                          message: "Member with similar Mobile No. Doesn't Exist!",
                          error: true),
                    );
                  }
                }
              },
            );
          }));
  }

  @override
  Widget build(BuildContext context) {
    final mobile = form.control('mobile');

    return PopScope(
      onPopInvoked: (_) => controller.resetState(),
      child: Backgroundscreen(
        page: Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: widget.otpType == OTPType.registration
              ? null
              : AppBar(
                  leadingWidth: 75.w,
                  leading: customBackButton(context),
                ),
          body: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topCenter,
              child: ReactiveForm(
                formGroup: form,
                child: Container(
                  constraints: BoxConstraints(maxWidth: 600.r),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.r, vertical: 12.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(bottom: 5.r),
                              child: pageTitle("Forgot password", context),
                            ),
                            if (widget.otpType == OTPType.forgotPwd)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: RichText(
                                  text: TextSpan(
                                    text: 'Enter your mobile and verify the OTP to reset your password',
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          letterSpacing: 0.5,
                                          fontSize: 14.sp,
                                          color: Theme.of(context).brightness == Brightness.light
                                              ? ColorConstantsTheme.greyColor
                                              : ColorConstantsdarkTheme.textColor,
                                          fontWeight: FontWeight.w400,
                                          height: 1.5.h,
                                        ),
                                  ),
                                ),
                              ),
                            SizedBox(height: 20.h),
                            ReactiveCustomTextField(
                              label: 'Mobile number',
                              formControl: mobile,
                              controller: mobileController,
                              isReq: true,
                              isLabelBold: true,
                              hintText: "Enter your mobile number",
                              isNumber: true,
                              validationMsg: {
                                'required': (error) => 'Mobile number can’t be empty',
                                'pattern': (error) => 'Invalid mobile number',
                              },
                              onChange: (v) {
                                int cP = mobileController.selection.baseOffset;
                                final value = v.replaceAll(RegExp(r'\D'), '');
                                mobileController.text = value;
                                if (int.tryParse(mobileController.text) == null &&
                                    mobileController.text.isNotEmpty) {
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
                                    TextSelection.fromPosition(TextPosition(offset: cP));
                                mobile.value = mobileController.text;
                              },
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 18.r),
                              child: sendOTPBtn(),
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
        ),
      ),
    );
  }
}
