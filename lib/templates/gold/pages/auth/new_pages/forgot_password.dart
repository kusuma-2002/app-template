import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/gold/background_screen.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/gold/widgets/reactive_textfield.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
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
  late final FormControl<String> mobileNo;
  bool isFormValid = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers
    controller = Get.find<AuthController>();
    mobileController = TextEditingController();

    // Initialize form
    form = FormGroup({
      'mobile': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^\d{10}$'),
        ],
      ),
    });

    mobileNo = form.control('mobile') as FormControl<String>;
    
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
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Golden background matching the UI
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
                            color:
                                Theme.of(context).brightness == Brightness.light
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

                    SizedBox(height: 15.h),

                    // Title
                    Text(
                      "Forgot password",
                      textAlign: TextAlign.center,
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
                      "Enter your mobile number and verify the OTP to reset your password",
                      // textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Theme.of(context).brightness==Brightness.light? Color(0xFF666666):ColorConstantsdarkThemeT4.textPrimary,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Montserrat',
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ReactiveCustomTextField(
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
                        ReactiveStatusListenableBuilder(
                          formControl: mobileNo,
                          builder: (context, control, child) {
                            if (control.hasErrors && control.touched) {
                              String errorMessage = '';
                              if (control.errors.containsKey('required')) {
                                errorMessage = 'Mobile number cannot be empty';
                              } else if (control.errors
                                  .containsKey('pattern')) {
                                errorMessage =
                                    'Please enter a valid 10-digit mobile number';
                              }

                              return Padding(
                                padding: EdgeInsets.only(top: 8.h),
                                child: Text(
                                  errorMessage,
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
                        Obx(() => controller.startLoading
                            ?  Center(
                                child: customLoading())
                            : customElevatedButton(
                              useGradient: true,
                              isDisabled: !isFormValid,
                              onTap: () async {
                                if (!isFormValid) return;
                                
                                controller.emailOrNo = mobileNo.value ?? '';
                            
                                // Handle forgot password logic
                                controller.handleForgotPwd(
                                  onSuccess: ({required OTPType otpType}) {
                                    Get.to(() => OTPPage(
                                        otpType: otpType,
                                        ifNewUser: false));
                                  },
                                  onError: (msg) => overlaySnackBar(
                                    message:
                                        "Member with similar Mobile No. Doesn't Exist!",
                                    error: true,
                                  ),
                                );
                              },
                              text: "Generate OTP",
                            )),
                      ],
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