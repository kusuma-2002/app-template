import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:reactive_forms/reactive_forms.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/reactive_textfield.dart';
import 'otp_page.dart';

// import 'package:shared_preferences/shared_preferences.dart';

// Appify@123
class OtpSignin extends StatefulWidget {
  final bool loginReq;
  final bool isRegister;
  const OtpSignin({super.key, this.loginReq = false, this.isRegister = true});

  @override
  State<OtpSignin> createState() => _OtpSigninState();
}

class _OtpSigninState extends State<OtpSignin> {
  late AuthController controller;
  late TextEditingController otpMobileNoController;
  late FormGroup form;
  late FormControl<String> otpMobileNo;

  @override
  void initState() {
    super.initState();
    controller = Get.find<AuthController>();
    otpMobileNoController = TextEditingController();

    form = FormGroup({
      'otpMobileNo': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^\d{10}$'),
        ],
      ),
    });

    otpMobileNo = form.control('otpMobileNo') as dynamic;
  }

  @override
  void dispose() {
    otpMobileNoController.dispose();
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget sendOTPBtn() {
      // return Obx(
      //   () => controller.startLoading
      //       ? customLoading()
      //       :
      return Container(
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT2.loginColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        width: 320,
        constraints: const BoxConstraints(maxWidth: 170),
        child: ReactiveFormConsumer(builder: (context, form, child) {
          return customElevatedButton(
              isRounded: true,
              backColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.primaryColor
                      .withOpacity(form.valid ? 1 : 0.3)
                  : ColorConstantsdarkThemeT2.primaryColor
                      .withOpacity(form.valid ? 1 : 0.3),
              text: "Generate OTP",
              textColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.buttontextcolor
                  : ColorConstantsdarkThemeT2.buttontextcolor,
              onTap: () {
                if (form.valid) {
                  controller.emailOrNo = otpMobileNo.value!;
                  overlayLoading(controller.generateOtp(
                    onSuccess: ({
                      required OTPType otpType,
                      required bool ifNewUser,
                    }) {
                      overlaySnackBar(message: "OTP sent successfully");
                      Get.to(() =>
                          OTPPage(ifNewUser: ifNewUser, otpType: otpType));
                    },
                    onError: (msg) =>
                        overlaySnackBar(message: msg, error: true),
                  ));
                }
              });
        }),
      );
      // );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT2.loginColor
          : ColorConstantsdarkThemeT2.backgroundBoxColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ReactiveForm(
                  formGroup: form,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.r,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ReactiveCustomTextField(
                                label: 'Mobile number',
                                controller: otpMobileNoController,
                                formControl: otpMobileNo,
                                isReq: true,
                                isNumber: true,
                                hintText: "Mobile Number",
                                onChange: (v) {
                                  int cP = otpMobileNoController
                                      .selection.baseOffset;
                                  String value =
                                      v.replaceAll(RegExp(r'\D'), '');
                                  List<String> allowedFirstDigits = [
                                    '6',
                                    '7',
                                    '8',
                                    '9'
                                  ];

                                  if (value.isNotEmpty &&
                                      !allowedFirstDigits.contains(value[0])) {
                                    otpMobileNoController.text = "";
                                    otpMobileNo.value = "";
                                    cP = 0;
                                  } else {
                                    otpMobileNoController.text = value;

                                    if (otpMobileNoController.text.length >
                                        10) {
                                      otpMobileNoController.text =
                                          value.substring(0, 10);
                                    }

                                    if (cP >
                                        otpMobileNoController.text.length) {
                                      cP = otpMobileNoController.text.length;
                                    }

                                    otpMobileNo.value =
                                        otpMobileNoController.text;
                                  }

                                  otpMobileNoController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(offset: cP),
                                  );
                                },
                              ),
                              SizedBox(height: 20.r),
                              Row(
                                children: [
                                  Expanded(
                                      //   child: Obx(() {
                                      //   return controller.startLoading
                                      //       ? customLoading()
                                      //       : sendOTPBtn();
                                      // })
                                      child: sendOTPBtn())
                                ],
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
          ],
        ),
      ),
    );
  }
}
