import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import 'package:reactive_forms/reactive_forms.dart';
import 'package:url_launcher/link.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../home/home_page.dart';
import '../widgets/otp_counter.dart';
import '../widgets/otp_textfield.dart';
import 'set_password_page.dart';

class OTPPage extends StatefulWidget {
  final OTPType otpType;
  final bool ifNewUser;

  const OTPPage({super.key, required this.otpType, required this.ifNewUser});

  @override
  State<OTPPage> createState() => _OTPPageState();
}

class _OTPPageState extends State<OTPPage> {
  late final AuthController controller;
  late final MainPageController mainPageController;
  late final TextEditingController textEditingController;
  late final FormGroup form;
  late final FormControl<bool> isAgree;
  late final FormControl<dynamic> otp;
  bool isFormValid = false;
  bool isOTPInvalid = false; 

  @override
  void initState() {
    super.initState();
    
    controller = Get.find<AuthController>();
    mainPageController = Get.find<MainPageController>();
    textEditingController = TextEditingController();

    form = controller.otpForm(otpType: widget.otpType);
    isAgree = form.control('agree') as FormControl<bool>;
    otp = form.control('otp') as FormControl<dynamic>;

    if (!widget.ifNewUser) {
      isAgree.value = true;
    }

    textEditingController.addListener(() {
      otp.value = textEditingController.text;
      // Reset invalid state when user starts typing
      if (isOTPInvalid) {
        setState(() {
          isOTPInvalid = false;
        });
      }
    });

    form.statusChanged.listen((status) {
      _updateFormValidation();
    });

    otp.valueChanges.listen((value) {
      _updateFormValidation();
    });

    if (widget.ifNewUser) {
      isAgree.valueChanges.listen((value) {
        _updateFormValidation();
      });
    }

    Future.delayed(const Duration(milliseconds: 100), () {
      controller.setLoading = false;
      controller.otp.value = "";
    });
  }

  void _updateFormValidation() {
    setState(() {
      final otpLength = textEditingController.text.length;
      final otpValid = otpLength == 6;
      final agreeValid = widget.ifNewUser ? (isAgree.value == true) : true;
      
      isFormValid = otpValid && agreeValid;
    });
  }

  // Method to handle OTP verification with error state
  void _verifyOTP() {
    setState(() {
      isOTPInvalid = false; // Reset invalid state before verification
    });

    final isVerified = controller.verifyAppifyOTP(
      onError: (msg) {
        setState(() {
          isOTPInvalid = true; // Set invalid state when verification fails
        });
        overlaySnackBar(error: true, message: msg);
      },
    );
    
    if (!isVerified) return;

    if (widget.otpType == OTPType.signIn) {
      controller.getMemberInfo(
          onSuccess: () => Get.offAll(() => HomePage()));
    } else {
      Get.off(() => SetPasswordPage(otpType: widget.otpType));
    }
  }

  @override
  void dispose() {
    textEditingController.dispose();
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                width: 348.w,
                margin: EdgeInsets.symmetric(horizontal: 24.w),
                padding: EdgeInsets.all(16.w),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    Text(
                      "Verify your number",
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
                    SizedBox(height: 12.h),
                    Text.rich(
                      TextSpan(
                        text:
                            "Please enter the verification code we've sent you on +91 ${controller.emailOrNo} ",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Montserrat',
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT4.greyColor
                                  : ColorConstantsdarkThemeT4.greyColor,
                          height: 1.4,
                        ),
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: GestureDetector(
                              onTap: () => Get.back(),
                              child: Padding(
                                padding: EdgeInsets.only(left: 60),
                                child: Text(
                                  "Edit",
                                  style: TextStyle(
                                    color: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.textbtn:ColorConstantsdarkThemeT4.textbtn,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    decorationColor: const Color(0xFF8B7355),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    ReactiveForm(
                      formGroup: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OTPTextField(
                            textEditingController: textEditingController,
                            isInvalid: isOTPInvalid, // Pass the invalid state
                          ),
                          OtpCounter(
                              otpType: widget.otpType,
                              textEditingController: textEditingController),
 if (widget.ifNewUser)
  Padding(
    padding: EdgeInsets.only(top: 16.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Checkbox with proper left alignment
        Transform.translate(
          offset: Offset(-5.w, -6.h), // Adjust this value as needed
          child: SizedBox(
            width: 24.w,
            height: 24.h,
            child: ReactiveCheckbox(
              formControl: isAgree,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.r),
              ),
              activeColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT4.textbtn
                  : ColorConstantsdarkThemeT4.textbtn,
            ),
          ),
        ),
       
        Expanded(
          child: Link(
            uri: Uri.parse(StringConstants.termsAndCon),
            target: LinkTarget.self,
            builder: (context, openLink) {
              return RichText(
                text: TextSpan(
                  text: "I agree with the ",
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.textPrimary
                        : ColorConstantsdarkThemeT4.textPrimary,
                  ),
                  children: [
                    TextSpan(
                      text: "Terms of Services",
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT4.textbtn
                            : ColorConstantsdarkThemeT4.textbtn,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => openLink?.call(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ),
  ),
                          SizedBox(height: 32.h),
                          Obx(() => controller.startLoading
                              ?  Center(
                                  child: customLoading())
                              : SizedBox(
                                  width: double.infinity,
                                  height: 50.h,
                                  child: customElevatedButton(
                                    useGradient: true,
                                    isDisabled: !isFormValid,
                                    onTap: isFormValid ? _verifyOTP : () {},
                                    text: "Verify OTP",
                                  ),
                                )),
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