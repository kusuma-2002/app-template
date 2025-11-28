// Company: AppifyRetail.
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
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/otp_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
// import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../../widgets/reactive_text_field.dart';
import '../../background_screen.dart';
import 'otp_page.dart';

class ForgotPasswordPage extends GetView<AuthController> {
  final OTPType otpType;

  const ForgotPasswordPage({super.key, this.otpType = OTPType.forgotPwd});

  @override
  Widget build(BuildContext context) {
    final mobileController = TextEditingController();

    final form = FormGroup({
      'mobile': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^[0-9]{10}$'),
        ],
      ),
      'agree': FormControl<bool>(validators: [Validators.requiredTrue]),
    });

    final mobile = form.control('mobile');
    final isAgree = form.control('agree');

    if (otpType == OTPType.forgotPwd) {
      isAgree.value = true;
    }

    Widget sendOTPBtn() {
      return Obx(
        () => controller.startLoading
            ? customLoading()
            : ReactiveFormConsumer(builder: (context, form, child) {
                return Container(
                  width: 170.r,
                  constraints: BoxConstraints(maxWidth: 170.r),
                  child: customElevatedButton(
                      isRounded: true,
                      backColor: ColorConstants.primaryColor
                          .withOpacity(form.valid ? 1 : 0.6),
                      text: "Send OTP",
                      onTap: () {
                        if (form.valid) {
                          controller.emailOrNo = mobile.value;
                          if (otpType == OTPType.registration) {
                            controller.handleRegister(
                              onError: (msg) =>
                                  overlaySnackBar(message: msg, error: true),
                              onSuccess: ({required OTPType otpType}) => Get.to(
                                  () => OTPPage(
                                      otpType: otpType, ifNewUser: true)),
                            );
                          } else if (otpType == OTPType.forgotPwd) {
                            controller.handleForgotPwd(
                                onSuccess: ({required OTPType otpType}) =>
                                    Get.to(() => OTPPage(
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

    return PopScope(
      onPopInvoked: (_) {
        controller.resetState();
      },
      child: Backgroundscreen(
        page: Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: otpType == OTPType.registration
              ? null
              : AppBar(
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
                      // if (otpType == OTPType.registration)
                      //   Padding(
                      //       padding:
                      //           EdgeInsets.only(top: 0.095.sh, bottom: 40.r),
                      //       child: appIconWidget()),
                      if (!(otpType == OTPType.registration))
                        Image.asset("lib/assets/images/icon_tr.png",
                            height: 120.r),
                      SizedBox(
                        height: 0.45.sh,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 24.r, vertical: 12.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding:
                                    EdgeInsets.only(top: 20.r, bottom: 5.r),
                                child: title("Forgot Password", context),
                              ),
                              if ((otpType == OTPType.forgotPwd))
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  child: RichText(
                                      text: TextSpan(
                                          text:
                                              "Enter your phone number for the verification process. We will send you\t",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                  letterSpacing: 0.5,
                                                  fontSize: 14.5.r,
                                                  color: ColorConstants
                                                      .bigTextColor,
                                                  // color: Colors.black54,
                                                  height: 1.5),
                                          children: const [
                                        TextSpan(
                                            text: "6 digit OTP\t",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        TextSpan(text: "to your"),
                                        TextSpan(
                                            text: "\tphone number",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold))
                                      ])),
                                ),
                              ReactiveCustomTextField(
                                  formControl: mobile,
                                  controller: mobileController,
                                  isReq: true,
                                  hintText: "Mobile Number",
                                  isNumber: true,
                                  prefix: SvgPicture.asset(
                                    "lib/assets/icons/minimalist/Phone.svg",
                                    alignment: Alignment.bottomRight,
                                    height: 12,
                                    width: 15,
                                  ),
                                  onChange: (v) {
                                    int cP =
                                        mobileController.selection.baseOffset;
                                    final value =
                                        v.replaceAll(RegExp(r'\D'), '');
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
                              // if (otpType == OTPType.registration)
                              //   ListTile(
                              //     horizontalTitleGap: 0,
                              //     contentPadding: const EdgeInsets.all(0),
                              //     leading: ReactiveCheckbox(
                              //       formControl: isAgree as FormControl<bool>,
                              //       key: const ValueKey("checkbx_tc"),
                              //       checkColor: Colors.white,
                              //       shape: RoundedRectangleBorder(
                              //           borderRadius: BorderRadius.circular(4)),
                              //       activeColor: ColorConstants.primaryColor,
                              //     ),
                              //     title: Link(
                              //         uri: Uri.parse(
                              //             StringConstants.termsAndCon),
                              //         target: LinkTarget.self,
                              //         builder: (context, openLink) {
                              //           return RichText(
                              //               key: const ValueKey("link_tc"),
                              //               text: TextSpan(
                              //                   text: "I agree with the \t",
                              //                   children: [
                              //                     TextSpan(
                              //                         text:
                              //                             "Terms of Services & Privacy Policy",
                              //                         style: const TextStyle(
                              //                             color: ColorConstants
                              //                                 .primaryColor,
                              //                             fontWeight:
                              //                                 FontWeight.bold,
                              //                             height: 1.4),
                              //                         recognizer:
                              //                             TapGestureRecognizer()
                              //                               ..onTap = () =>
                              //                                   openLink != null
                              //                                       ? openLink()
                              //                                       : () {})
                              //                   ],
                              //                   style: Theme.of(context)
                              //                       .textTheme
                              //                       .bodySmall
                              //                       ?.copyWith(
                              //                           color: Colors.black,
                              //                           fontSize: 11.r)));
                              //         }),
                              //   ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 18.r),
                                child: Row(
                                  mainAxisAlignment:
                                      otpType == OTPType.registration
                                          ? MainAxisAlignment.spaceBetween
                                          : MainAxisAlignment.center,
                                  children: [
                                    // if (otpType == OTPType.registration)
                                    //   Expanded(
                                    //     child: customElevatedButton(
                                    //       key: const ValueKey(
                                    //           "btn_signIn_registerPage"),
                                    //       isRounded: true,
                                    //       text: "Sign In",
                                    //       onTap: () => Get.back(),
                                    //       backColor: Colors.white,
                                    //       textColor: Colors.black,
                                    //     ),
                                    //   ),
                                    // if (otpType != OTPType.forgotPwd)
                                    //   SizedBox(
                                    //       width: otpType == OTPType.changeNumber
                                    //           ? 0
                                    //           : otpType == OTPType.registration
                                    //               ? 20
                                    //               : 65),
                                    if (otpType == OTPType.forgotPwd)
                                      sendOTPBtn(),
                                    if (otpType != OTPType.forgotPwd)
                                      Expanded(
                                        child: sendOTPBtn(),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
