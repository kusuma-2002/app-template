import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/background_screen.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/set_password_page.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:url_launcher/link.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/miniwidgets.dart';
import '../../home/home_page.dart';
import '../widgets/otp_counter.dart';
import '../widgets/otp_textfield.dart';

class OTPPage extends StatefulWidget {
  final OTPType otpType;
  final bool ifNewUser;

  const OTPPage({super.key, required this.otpType, required this.ifNewUser});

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

  @override
  void initState() {
    super.initState();

    controller = Get.find<AuthController>();
    mainPageController = Get.find<MainPageController>();
    textEditingController = TextEditingController();

    form = controller.otpForm(otpType: widget.otpType);
    isAgree = form.control('agree') as FormControl<bool>;
    otp = form.control('otp') as dynamic;

    if (!widget.ifNewUser) {
      isAgree.value = true;
    }

    textEditingController.addListener(() {
      otp.value = textEditingController.text;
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Align(
        alignment: Alignment.topCenter,
        child: Container(
          constraints: BoxConstraints(maxWidth: 600.w),
          child: Scaffold(
            appBar: AppBar(
              leadingWidth: 65.w,
              leading: customBackButton(context),
            ),
            body: SafeArea(
              child: Stack(
                children: [
                  ListView(
                    padding: EdgeInsets.symmetric(horizontal: 20.r),
                    children: [
                      // Image.asset("lib/assets/images/minimalist/icon_tr.png",
                      //     width: 120.r, height: 120.r),
                      Padding(
                          padding: EdgeInsets.symmetric(vertical: 10.r),
                          child: pageTitle("OTP Verification", context)),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: RichText(
                            textAlign: TextAlign.start,
                            text: TextSpan(
                                text:
                                    "We've just send you 6 digits OTP to your\n",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      height: 1.4.h,
                                      letterSpacing: 0.3.r,
                                      fontSize: 15.sp,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.greyColor
                                          : ColorConstantsdarkTheme.textColor,
                                    ),
                                children: [
                                  TextSpan(
                                      text: "+91\t${controller.emailOrNo}\t",
                                      style: TextStyle(
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsTheme.greyColor
                                            : ColorConstantsdarkTheme.textColor,
                                      )),
                                  TextSpan(
                                    text: 'OTP is valid for 15mins only.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          height: 1.4.h,
                                          letterSpacing: 0.3.r,
                                          fontSize: 15.sp,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsTheme.greyColor
                                              : ColorConstantsdarkTheme
                                                  .textColor,
                                        ),
                                  )
                                ])),
                      ),
                      Semantics(
                          identifier: "input_otp_field",
                          child: OTPTextField(
                              textEditingController: textEditingController)),
                      Padding(
                        padding: const EdgeInsets.only(left: 100, bottom: 30),
                        child: OtpCounter(
                            otpType: widget.otpType,
                            textEditingController: textEditingController),
                      ),
                      if (widget.ifNewUser)
                        Transform.translate(
                          offset: Offset(-10.w, 0),
                          child: ListTile(
                            horizontalTitleGap: -10,
                            contentPadding: EdgeInsets.zero,
                            minLeadingWidth: 0,
                            leading: ReactiveCheckbox(
                              formControl: isAgree,
                              key: const ValueKey("checkbx_tc"),
                              checkColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.backgroundBoxColor
                                  : ColorConstantsdarkTheme.backgroundBoxColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                              activeColor: ColorConstantsTheme.primaryColor,
                              side: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? const BorderSide(
                                      color: Colors.white, width: 2)
                                  : null,
                            ),
                            title: Link(
                                uri: Uri.parse(StringConstants.termsAndCon),
                                target: LinkTarget.self,
                                builder: (context, openLink) {
                                  return RichText(
                                      key: const ValueKey("link_tc"),
                                      text: TextSpan(
                                          text: "I agree with the \t",
                                          children: [
                                            TextSpan(
                                                text: "Terms and conditions",
                                                style: const TextStyle(
                                                    decoration: TextDecoration
                                                        .underline,
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.4),
                                                recognizer:
                                                    TapGestureRecognizer()
                                                      ..onTap = () =>
                                                          openLink != null
                                                              ? openLink()
                                                              : () {})
                                          ],
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  color: Theme.of(context)
                                                              .brightness ==
                                                          Brightness.light
                                                      ? ColorConstantsTheme
                                                          .greyColor
                                                      : ColorConstantsdarkTheme
                                                          .textColor,
                                                  fontSize: 11.r)));
                                }),
                          ),
                        ),
                      SizedBox(
                        height: 20.h,
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ReactiveForm(
                              formGroup: form,
                              child: ReactiveFormConsumer(
                                builder: (context, formGroup, child) {
                                  final otpLength = controller.otp.value.length;

                                  final bool isFormValid = formGroup.valid;

                                  final bool isActive =
                                      otpLength == 6 && isFormValid;

                                  return customElevatedButton(
                                      isRounded: true,
                                      backColor: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.primaryColor
                                              .withOpacity(isActive ? 1 : 0.7)
                                          : ColorConstantsdarkTheme.primaryColor
                                              .withOpacity(
                                              isActive ? 1 : 0.7,
                                            ),
                                      text: "Proceed",
                                      textColor: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsdarkTheme.textColor
                                          : ColorConstantsTheme.textColor,
                                      onTap: () {
                                        // if (isActive) {
                                        // if (mainPageController
                                        //     .getSystemConfig!.bulkSms) {
                                        //   overlayLoading(
                                        //       controller.verifyAppifyOTP(
                                        //           otpType: otpType));
                                        // } else {
                                        //   overlayLoading(controller
                                        //       .verifyOTP(otpType));
                                        // }
                                        // }
                                        // Get.to(() => EcommerceSetPasswordPage(
                                        //       otpType: OTPType.signIn,
                                        //     ));
                                        if (isActive) {
                                          final isVerified =
                                              controller.verifyAppifyOTP(
                                                  onError: (msg) =>
                                                      overlaySnackBar(
                                                          error: true,
                                                          message: msg));
                                          if (!isVerified) return;

                                          if (widget.otpType ==
                                              OTPType.signIn) {
                                            controller.getMemberInfo(
                                                onSuccess: () => Get.offAll(
                                                    () => HomePage()));
                                            return;
                                          }
                                          Get.off(() => SetPasswordPage(
                                              otpType: widget.otpType));
                                        }
                                      });
                                },
                              )),
                        ),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
