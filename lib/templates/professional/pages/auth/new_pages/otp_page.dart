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
// import '../../../../../controller/main_page_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/cutom_snackbar.dart';
// import '../../../widgets/mini_widget.dart';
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

    Future.delayed(const Duration(milliseconds: 100), () {
      controller.setLoading = false;
      controller.otp.value = "";
    });

    form = controller.otpForm(otpType: widget.otpType);
    isAgree = form.control('agree') as FormControl<bool>;
    otp = form.control('otp') as dynamic;

    if (!widget.ifNewUser) {
      isAgree.value = true;
    }

    textEditingController.addListener(() {
      otp.value = textEditingController.text;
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
    return Backgroundscreen(
      page: Align(
        alignment: Alignment.topCenter,
        child: Container(
          constraints: BoxConstraints(maxWidth: 600.r),
          child: Scaffold(
            appBar: AppBar(
              leading: Padding(
                padding: EdgeInsets.only(left: 12.r),
                child: customBackButton(context),
              ),
            ),
            body: SafeArea(
              child: Stack(
                children: [
                  ListView(
                    padding: EdgeInsets.symmetric(horizontal: 22.r),
                    children: [
                      SvgPicture.asset(
                        "lib/assets/icons/professional/otpPage.svg",
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.subtextColor
                            : ColorConstantsdarkThemeT2.textColor,
                      ),
                      SizedBox(
                        height: 50.h,
                      ),
                      title("Verify your number", context),
                      SizedBox(
                        height: 8.h,
                      ),
                      SizedBox(
                        height: 53.r,
                        child: Stack(
                          children: [
                            Text(
                              "Please enter the verification code we've sent you on +91 ${controller.emailOrNo}",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    height: 1.2.r,
                                    letterSpacing: -0.2.r,
                                    fontSize: 13.r,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT2.subtextColor
                                        : ColorConstantsdarkThemeT2
                                            .subtextColor,
                                  ),
                            ),
                            Positioned(
                              right: 11.w,
                              top: 18.h,
                              child: GestureDetector(
                                onTap: () => Get.back(),
                                child: Text("Edit",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.r,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsThemeT2
                                                  .primaryColor
                                              : ColorConstantsdarkThemeT2
                                                  .primaryColor,
                                          decoration: TextDecoration.underline,
                                          decorationColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT2
                                                      .primaryColor
                                                  : ColorConstantsdarkThemeT2
                                                      .primaryColor,
                                        )),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Semantics(
                          identifier: "input_otp_field",
                          child: OTPTextField(
                              textEditingController: textEditingController)),
                      OtpCounter(
                          otpType: widget.otpType,
                          textEditingController: textEditingController),
                      if (widget.ifNewUser)
                        ListTile(
                          horizontalTitleGap: 0,
                          contentPadding: const EdgeInsets.all(0),
                          minLeadingWidth: 0,
                          leading: ReactiveCheckbox(
                              formControl: isAgree,
                              key: const ValueKey("checkbx_tc"),
                              checkColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                              activeColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor),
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
                                              text: "Terms of Services",
                                              style: const TextStyle(
                                                  decoration:
                                                      TextDecoration.underline,
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.4),
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = () => openLink != null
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
                                                    ? ColorConstantsThemeT2
                                                        .textColor
                                                    : ColorConstantsdarkThemeT2
                                                        .textColor,
                                                fontSize: 11.r)));
                              }),
                        ),
                      const SizedBox(
                        height: 20,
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

                                  return SizedBox(
                                    width: double.infinity,
                                    child: customElevatedButton(
                                        backColor: Theme.of(context)
                                                    .brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.primaryColor
                                                .withOpacity(isActive ? 1 : 0.6)
                                            : ColorConstantsdarkThemeT2
                                                .primaryColor
                                                .withOpacity(
                                                isActive ? 1 : 0.5,
                                              ),
                                        text: "Verify",
                                        textColor: Theme.of(context)
                                                    .brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2
                                                .buttontextcolor
                                            : ColorConstantsdarkThemeT2
                                                .buttontextcolor,
                                        onTap: () {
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
                                        }),
                                  );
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
