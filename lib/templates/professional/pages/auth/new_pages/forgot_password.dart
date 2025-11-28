// Company: AppifyRetail.
// Author: Saritha
// Version: 1.0
// Date: 2024-11-14

// Description:
// The `RegisterPage` allows users to create an account or perform actions like resetting their
// password or changing their mobile number by entering an OTP sent to their phone.
// Users must agree to the terms before proceeding with the verification process.

// Modifications: Converted from GetView to StatefulWidget

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';

import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/reactive_textfield.dart';
import 'otp_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  final OTPType otpType;

  const ForgotPasswordPage({super.key, this.otpType = OTPType.forgotPwd});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final AuthController controller;
  late final TextEditingController mobileController;
  late final FormGroup form;
  late final FormControl<String> mobile;
  late final FormControl<bool> isAgree;

  @override
  void initState() {
    super.initState();

    // Initialize controller
    controller = Get.find<AuthController>();

    // Initialize text controller
    mobileController = TextEditingController();

    // Initialize form
    form = FormGroup({
      'mobile': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^[0-9]{10}$'),
        ],
      ),
      'agree': FormControl<bool>(validators: [Validators.requiredTrue]),
    });

    mobile = form.control('mobile') as dynamic;
    isAgree = form.control('agree') as dynamic;

    if (widget.otpType == OTPType.forgotPwd) {
      isAgree.value = true;
    }
  }

  @override
  void dispose() {
    mobileController.dispose();
    form.dispose();
    super.dispose();
  }

  Widget sendOTPBtn() {
    return Obx(
      () => controller.startLoading
          ? customLoading()
          : ReactiveFormConsumer(builder: (context, form, child) {
              return Container(
                width: 320.r,
                constraints: BoxConstraints(maxWidth: 310.r),
                child: customElevatedButton(
                    isRounded: true,
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.primaryColor
                            .withOpacity(form.valid ? 1 : 0.3)
                        : ColorConstantsdarkThemeT2.primaryColor
                            .withOpacity(form.valid ? 1 : 0.3),
                    text: "Send OTP",
                    textColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.buttontextcolor
                        : ColorConstantsdarkThemeT2.buttontextcolor,
                    onTap: () {
                      if (form.valid) {
                        controller.emailOrNo = mobile.value!;
                        if (widget.otpType == OTPType.registration) {
                          controller.handleRegister(
                            onError: (msg) =>
                                overlaySnackBar(message: msg, error: true),
                            onSuccess: ({required OTPType otpType}) => Get.to(
                                () =>
                                    OTPPage(otpType: otpType, ifNewUser: true)),
                          );
                        } else if (widget.otpType == OTPType.forgotPwd) {
                          controller.handleForgotPwd(
                              onSuccess: ({required OTPType otpType}) => Get.to(
                                  () => OTPPage(
                                      otpType: otpType, ifNewUser: false)),
                              onError: (msg) => overlaySnackBar(
                                  message:
                                      "Member with similar Mobile No. Doesn't Exist!",
                                  error: true));
                        }
                      }
                    }),
              );
            }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (_) {
        controller.resetState();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT2.loginColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        resizeToAvoidBottomInset: true,
        appBar: widget.otpType == OTPType.registration
            ? null
            : AppBar(
                backgroundColor:
                    Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.loginColor
                        : ColorConstantsdarkThemeT2.backgroundBoxColor,
                leading: Padding(
                  padding: EdgeInsets.only(left: 12.r),
                  child: customBackButton(context),
                ),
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
                    SvgPicture.asset(
                      Theme.of(context).brightness == Brightness.light
                          ? "lib/assets/icons/professional/forgot.svg"
                          : "lib/assets/icons/professional/forgot_dark.svg",

                      // color: Theme.of(context).brightness == Brightness.light
                      //     ? ColorConstantsThemeT2.subtextColor
                      //     : ColorConstantsdarkThemeT2.textColor,
                    ),
                    const SizedBox(
                      height: 24,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.r,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(bottom: 5.r),
                            child: title("Forgot password", context),
                          ),
                          if ((widget.otpType == OTPType.forgotPwd))
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 1),
                              child: RichText(
                                  text: TextSpan(
                                text:
                                    'Enter the your mobile and  verify the OTP to reset your password',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                        letterSpacing: -0.5,
                                        fontSize: 13.r,
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.subtextColor
                                            : ColorConstantsdarkThemeT2
                                                .subtextColor,
                                        fontWeight: FontWeight.w400,
                                        height: 1.5),
                              )),
                            ),
                          const SizedBox(
                            height: 15,
                          ),
                          ReactiveCustomTextField(
                              label: 'Mobile number',
                              formControl: mobile,
                              controller: mobileController,
                              isReq: true,
                              hintText: "Enter your mobile number",
                              isNumber: true,
                              validationMsg: {
                                'required': (error) =>
                                    'Mobile number cant be empty',
                                'pattern': (error) => 'Invalid mobile number',
                              },
                              onChange: (v) {
                                v.numericOnly();
                                int cP = mobileController.selection.baseOffset;
                                final value = v.replaceAll(RegExp(r'\D'), '');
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

                                mobile.value = mobileController.text;
                              }),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 18.r),
                            child: Row(
                              mainAxisAlignment:
                                  widget.otpType == OTPType.registration
                                      ? MainAxisAlignment.spaceBetween
                                      : MainAxisAlignment.center,
                              children: [
                                if (widget.otpType == OTPType.forgotPwd)
                                  sendOTPBtn(),
                                if (widget.otpType != OTPType.forgotPwd)
                                  Expanded(
                                    child: sendOTPBtn(),
                                  ),
                              ],
                            ),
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
    );
  }
}
