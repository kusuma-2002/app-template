import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/custom_textform_field.dart';
import '../../../widgets/mini_widget.dart';
import 'otp_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  final OTPType otpType;

  const ForgotPasswordPage({super.key, this.otpType = OTPType.forgotPwd});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  TextEditingController? mobileController;
  FormGroup? form;
  FormControl<String>? mobile;
  FormControl<bool>? isAgree;
  AuthController? controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeComponents();
    });
  }

  void _initializeComponents() {
    try {
      // Initialize the controller
      controller = Get.find<AuthController>();

      // Initialize the text controller
      mobileController = TextEditingController();

      // Initialize the form
      form = FormGroup({
        'mobile': FormControl<String>(
          validators: [
            Validators.required,
            Validators.pattern(r'^[0-9]{10}$'),
          ],
        ),
        'agree': FormControl<bool>(validators: [Validators.requiredTrue]),
      });

      // Get the form controls
      mobile = form!.control('mobile') as FormControl<String>;
      isAgree = form!.control('agree') as FormControl<bool>;

      // Set initial values based on otpType
      if (widget.otpType == OTPType.forgotPwd) {
        isAgree!.value = true;
      }

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      // Handle initialization error
      debugPrint('Error initializing components: $e');
    }
  }

  @override
  void dispose() {
    mobileController?.dispose();
    form?.dispose();
    super.dispose();
  }

  Widget sendOTPBtn() {
    if (!_isInitialized ||
        form == null ||
        controller == null ||
        mobile == null) {
      return const SizedBox.shrink();
    }

    return Obx(
      () => controller!.startLoading
          ? customLoading()
          : ReactiveFormConsumer(
              builder: (context, formGroup, child) {
                return Container(
                  width: 320.w,
                  constraints: BoxConstraints(maxWidth: 310.w),
                  child: customElevatedButton(
                    isRounded: true,
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryColor
                            .withOpacity(formGroup.valid ? 1 : 0.5)
                        : ColorConstantsdarkThemeT3.primaryColor
                            .withOpacity(formGroup.valid ? 1 : 0.5),
                    text: "Send OTP",
                    textColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.buttontextcolor
                        : ColorConstantsdarkThemeT3.buttontextcolor,
                    onTap: () {
                      if (formGroup.valid &&
                          controller != null &&
                          mobile != null) {
                        controller!.emailOrNo = mobile!.value!;
                        if (widget.otpType == OTPType.registration) {
                          controller!.handleRegister(
                            onError: (msg) =>
                                overlaySnackBar(message: msg, error: true),
                            onSuccess: ({required OTPType otpType}) => Get.to(
                              () => OTPPage(otpType: otpType, ifNewUser: true),
                            ),
                          );
                        } else if (widget.otpType == OTPType.forgotPwd) {
                          controller!.handleForgotPwd(
                            onSuccess: ({required OTPType otpType}) => Get.to(
                              () => OTPPage(otpType: otpType, ifNewUser: false),
                            ),
                            onError: (msg) => overlaySnackBar(
                              message:
                                  "Member with similar Mobile No. Doesn't Exist!",
                              error: true,
                            ),
                          );
                        }
                      }
                    },
                  ),
                );
              },
            ),
    );
  }

  void _handleMobileNumberChange(String value) {
    if (!_isInitialized || mobileController == null || mobile == null) {
      return;
    }

    String cleanedValue = value.replaceAll(RegExp(r'\D'), '');
    int cursorPosition = mobileController!.selection.baseOffset;

    mobileController!.text = cleanedValue;

    if (int.tryParse(mobileController!.text) == null) {
      mobileController!.text = cleanedValue.substring(
        0,
        cleanedValue.length - 1 != -1 ? cleanedValue.length - 1 : 0,
      );
    }

    if (mobileController!.text.length > 10) {
      mobileController!.text = cleanedValue.substring(0, 10);
    }

    if (cursorPosition > mobileController!.text.length) {
      cursorPosition = mobileController!.text.length;
    }

    mobileController!.selection = TextSelection.fromPosition(
      TextPosition(offset: cursorPosition),
    );

    mobile!.value = mobileController!.text;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized ||
        form == null ||
        mobileController == null ||
        mobile == null ||
        controller == null) {
      return Scaffold(
        body: SafeArea(
          child: Container(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.emptyscreenColor
                : ColorConstantsdarkThemeT3.subtexdarktColor,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }

    return PopScope(
      onPopInvoked: (_) {
        controller?.resetState();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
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
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(24.r)),
                ),
                child: SingleChildScrollView(
                  child: ReactiveForm(
                    formGroup: form!,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: 600.w),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                customBackButton(context),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 20.w, vertical: 10.h),
                                  child: title("Forgot password", context),
                                ),
                                if (widget.otpType == OTPType.forgotPwd)
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20.w,
                                    ),
                                    child: RichText(
                                      text: TextSpan(
                                        text:
                                            'Enter your mobile and verify the OTP to reset your password',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              letterSpacing: -0.5,
                                              fontSize: 14.r,
                                              fontFamily: "Lato",
                                              color: Theme.of(context)
                                                          .brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT3
                                                      .subtextColor
                                                  : ColorConstantsdarkThemeT3
                                                      .subtextColor,
                                              fontWeight: FontWeight.w400,
                                              // height: 1.5.h,
                                            ),
                                      ),
                                    ),
                                  ),
                                SizedBox(height: 20.h),
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 20.w),
                                  child: CustomTextFormField(
                                    label: 'Mobile number',
                                    controller: mobileController!,
                                    keyboardType: TextInputType.number,
                                    onChanged: _handleMobileNumberChange,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 28.h),
                                  child: Row(
                                    mainAxisAlignment:
                                        widget.otpType == OTPType.registration
                                            ? MainAxisAlignment.spaceBetween
                                            : MainAxisAlignment.center,
                                    children: [
                                      if (widget.otpType == OTPType.forgotPwd)
                                        sendOTPBtn(),
                                      if (widget.otpType != OTPType.forgotPwd)
                                        Expanded(child: sendOTPBtn()),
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
          ),
        ),
      ),
    );
  }
}
