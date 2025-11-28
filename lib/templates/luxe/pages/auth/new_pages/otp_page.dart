import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:url_launcher/link.dart';

import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/mini_widget.dart';
import '../../home/home_page.dart';
import '../widgets/otp_counter.dart';
import '../widgets/otp_textfield.dart';
import 'set_password_page.dart';

class OTPPage extends StatefulWidget {
  final OTPType otpType;
  final bool ifNewUser;

  const OTPPage({
    super.key,
    required this.otpType,
    required this.ifNewUser,
  });

  @override
  State<OTPPage> createState() => _OTPPageState();
}

class _OTPPageState extends State<OTPPage> {
  late AuthController controller;
  late MainPageController mainPageController;
  late TextEditingController textEditingController;
  late FormGroup form;
  late FormControl<bool> isAgree;
  late FormControl otp;

  // Add this state variable for error message
  String? otpErrorMessage;
  // Add this state variable for error state
  bool hasOtpError = false;

  @override
  void initState() {
    super.initState();

    // Initialize controllers
    controller = Get.find<AuthController>();
    mainPageController = Get.find<MainPageController>();
    textEditingController = TextEditingController();

    // Initialize form
    form = controller.otpForm(otpType: widget.otpType);
    isAgree = form.control('agree') as FormControl<bool>;
    final otp = form.control('otp');

    // Set initial values
    if (!widget.ifNewUser) {
      isAgree.value = true;
    }

    // Add listener to text controller
    textEditingController.addListener(() {
      otp.value = textEditingController.text;
      // Clear error message and error state when user starts typing
      if (otpErrorMessage != null || hasOtpError) {
        setState(() {
          otpErrorMessage = null;
          hasOtpError = false;
        });
      }
    });

    // Delayed initialization
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        controller.setLoading = false;
        controller.otp.value = "";
      }
    });
  }

  @override
  void dispose() {
    textEditingController.dispose();
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.emptyscreenColor
              : ColorConstantsdarkThemeT3.subtexdarktColor,
          child: Padding(
            padding: EdgeInsets.only(top: 26.h),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.backgroundBoxColor
                    : ColorConstantsdarkThemeT3.backgroundBoxColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.h)),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 600.w),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8.0.r),
                        child: Column(
                          children: [
                            customBackButton(context),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: title("Verify your number", context),
                      ),
                      SizedBox(height: 5.h),
                      Stack(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Text(
                              "Please enter the verification code we've sent you on \n+91 ${controller.emailOrNo}",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    height: 1.2.r,
                                    letterSpacing: -0.2.r,
                                    fontSize: 13.6.sp,
                                    fontFamily: "Lato",
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3.subtextColor
                                        : ColorConstantsdarkThemeT3
                                            .subtextColor,
                                  ),
                            ),
                          ),
                          Positioned(
                            right: 4.w,
                            top: 15.h,
                            child: GestureDetector(
                              onTap: () => Get.back(),
                              child: Text(
                                "Edit",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13.r,
                                      fontFamily: "Lato",
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.primaryColor
                                          : ColorConstantsdarkThemeT3
                                              .primaryColor,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Theme.of(context)
                                                  .brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.primaryColor
                                          : ColorConstantsdarkThemeT3
                                              .primaryColor,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Add error message display here
                      if (otpErrorMessage != null)
                        Padding(
                          padding: EdgeInsets.only(left: 24.w, top: 8.h),
                          child: Text(
                            otpErrorMessage!,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 13.sp,
                              fontFamily: "Lato",
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      SizedBox(height: 15.h),
                      Semantics(
                        identifier: "input_otp_field",
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: OTPTextField(
                            textEditingController: textEditingController,
                            hasError: hasOtpError, // Pass the error state
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: OtpCounter(
                          otpType: widget.otpType,
                          textEditingController: textEditingController,
                        ),
                      ),
                      if (widget.ifNewUser)
                        Padding(
                          padding: EdgeInsets.only(left: 10.w),
                          child: ListTile(
                            horizontalTitleGap: 0,
                            contentPadding: EdgeInsets.zero,
                            minLeadingWidth: 0,
                            leading: ReactiveCheckbox(
                              formControl: isAgree,
                              key: const ValueKey("checkbx_tc"),
                              checkColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.backgroundBoxColor
                                  : ColorConstantsdarkThemeT3
                                      .backgroundBoxColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              activeColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.primaryColor
                                  : ColorConstantsdarkThemeT3.primaryColor,
                            ),
                            title: Link(
                              uri: Uri.parse(StringConstants.termsAndCon),
                              target: LinkTarget.self,
                              builder: (context, openLink) {
                                return RichText(
                                  key: const ValueKey("link_tc"),
                                  text: TextSpan(
                                    text: "I agree with the \t",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsThemeT3.textColor
                                              : ColorConstantsdarkThemeT3
                                                  .textColor,
                                          fontSize: 11.r,
                                          fontFamily: "Lato",
                                        ),
                                    children: [
                                      TextSpan(
                                        text: "Terms of Services",
                                        style: const TextStyle(
                                          fontFamily: "Lato",
                                          decoration: TextDecoration.underline,
                                          fontWeight: FontWeight.bold,
                                          height: 1.4,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () => openLink != null
                                              ? openLink()
                                              : () {},
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      SizedBox(height: 15.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: ReactiveForm(
                          formGroup: form,
                          child: ReactiveFormConsumer(
                            builder: (context, formGroup, child) {
                              final otpLength = controller.otp.value.length;
                              final bool isFormValid = formGroup.valid;
                              final bool isActive =
                                  otpLength == 6 && isFormValid;

                              return customElevatedButton(
                                backColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.primaryColor
                                        .withOpacity(isActive ? 1 : 0.5)
                                    : ColorConstantsdarkThemeT3.primaryColor
                                        .withOpacity(isActive ? 1 : 0.5),
                                text: "Verify",
                                textColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.buttontextcolor
                                    : ColorConstantsdarkThemeT3.buttontextcolor,
                                onTap: () {
                                  if (isActive) {
                                    final isVerified =
                                        (controller.verifyAppifyOTP(
                                      onError: (msg) {
                                        setState(() {
                                          otpErrorMessage = "Invalid OTP";
                                          hasOtpError = true;
                                        });
                                      },
                                    ));
                                    if (!isVerified) return;

                                    if (widget.otpType == OTPType.signIn) {
                                      controller.getMemberInfo(
                                        onSuccess: () =>
                                            Get.offAll(() => HomePage()),
                                      );
                                    } else {
                                      Get.off(() => SetPasswordPage(
                                          otpType: widget.otpType));
                                    }
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: 50.h),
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
