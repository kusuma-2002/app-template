import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/auth_controller.dart';
import 'package:new_big_boss/templates/gold/background_screen.dart';
import 'package:new_big_boss/templates/gold/pages/auth/new_pages/otp_page.dart';
import 'package:new_big_boss/templates/gold/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/gold/widgets/reactive_textfield.dart';
import 'package:reactive_forms/reactive_forms.dart';

/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// LoginPage includes a mobile number field with validation to ensure a 10-digit input, a password field.
/// buttons for signing in, signing up, and resetting passwords.
///  Users can also skip login to directly access the home page.

/// Modifications:
///
///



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
  late final AuthController controller;
  late final TextEditingController otpMobileNoController;
  late final FormGroup form;
  late final FormControl<String> otpMobileNo;
  bool isFormValid = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize controller
    controller = Get.find<AuthController>();
    otpMobileNoController = TextEditingController();

    // Initialize form
    form = FormGroup({
      'otpMobileNo': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^\d{10}$'),
        ],
      ),
    });

    otpMobileNo = form.control('otpMobileNo') as FormControl<String>;
    
    // Listen to form changes and update button state
    form.statusChanged.listen((status) {
      setState(() {
        isFormValid = form.valid;
      });
    });
  }

  @override
  void dispose() {
    otpMobileNoController.dispose();
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Backgroundscreen(
        page: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                width: 348.w,
                margin: EdgeInsets.symmetric(horizontal: 24.w),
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
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT4.textPrimary
                                  : ColorConstantsdarkThemeT4.textPrimary,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'Montserrat',
                              decoration: TextDecoration.underline,
                              decorationColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT4.textPrimary
                                  : ColorConstantsdarkThemeT4.textPrimary,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 15.h),

                      // OTP Icon

                      // Title
                      Text(
                        "Login / signup with OTP",
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w600,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT4.textPrimary
                                  : ColorConstantsdarkThemeT4.textPrimary,
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Mobile Number Field
                      Column(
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
                        ],
                      ),

                      SizedBox(height: 20.h),

                      // Generate OTP Button
                      customElevatedButton(
                        
                        useGradient: true,
                        isDisabled: !isFormValid,
                        onTap: isFormValid
                            ? () {
                                controller.emailOrNo = otpMobileNo.value ?? '';
                                overlayLoading(controller.generateOtp(
                                  onSuccess: (
                                      {required OTPType otpType,
                                      required bool ifNewUser}) {
                                    overlaySnackBar(
                                        message: "OTP sent successfully");
                                    Get.to(() => OTPPage(
                                          ifNewUser: ifNewUser,
                                          otpType: otpType,
                                        ));
                                  },
                                  onError: (msg) => overlaySnackBar(
                                    message: msg,
                                    error: true,
                                  ),
                                ));
                              }
                            : (){},
                        text: "Generate OTP",
                      ),

                      SizedBox(height: 16.h),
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