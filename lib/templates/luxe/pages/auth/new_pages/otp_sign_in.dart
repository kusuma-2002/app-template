import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/custom_textform_field.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import 'otp_page.dart';

class OtpSignin extends StatefulWidget {
  final bool loginReq;
  final bool isRegister;
  const OtpSignin({super.key, this.loginReq = false, this.isRegister = true});

  @override
  State<OtpSignin> createState() => _OtpSigninState();
}

class _OtpSigninState extends State<OtpSignin> {
  TextEditingController? otpMobileNoController;
  FormGroup? form;
  FormControl<String>? otpMobileNo;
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
      otpMobileNoController = TextEditingController();

      // Initialize the form
      form = FormGroup({
        'otpMobileNo': FormControl<String>(
          validators: [
            Validators.required,
            Validators.pattern(r'^\d{10}$'),
          ],
        ),
      });

      // Get the form control
      otpMobileNo = form!.control('otpMobileNo') as FormControl<String>;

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
    otpMobileNoController?.dispose();
    form?.dispose();
    super.dispose();
  }

  Widget sendOTPBtn() {
    if (!_isInitialized ||
        form == null ||
        controller == null ||
        otpMobileNo == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: ReactiveFormConsumer(
        builder: (context, formGroup, child) {
          return customElevatedButton(
            backColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.primaryColor
                    .withOpacity(formGroup.valid ? 1 : 0.5)
                : ColorConstantsdarkThemeT3.primaryColor
                    .withOpacity(formGroup.valid ? 1 : 0.5),
            text: "Generate OTP",
            textColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.buttontextcolor
                : ColorConstantsdarkThemeT3.buttontextcolor,
            onTap: () {
              if (formGroup.valid &&
                  controller != null &&
                  otpMobileNo != null) {
                controller!.emailOrNo = otpMobileNo!.value!;
                overlayLoading(controller!.generateOtp(
                  onSuccess: ({
                    required OTPType otpType,
                    required bool ifNewUser,
                  }) =>
                      Get.to(() =>
                          OTPPage(ifNewUser: ifNewUser, otpType: otpType)),
                  onError: (msg) => overlaySnackBar(message: msg, error: true),
                ));
              }
            },
          );
        },
      ),
    );
  }

  void _handlePhoneNumberChange(String value) {
    if (!_isInitialized ||
        otpMobileNoController == null ||
        otpMobileNo == null) {
      return;
    }

    int cursorPosition = otpMobileNoController!.selection.baseOffset;
    String cleanedValue = value.replaceAll(RegExp(r'\D'), '');
    List<String> allowedFirstDigits = ['6', '7', '8', '9'];

    if (cleanedValue.isNotEmpty &&
        !allowedFirstDigits.contains(cleanedValue[0])) {
      otpMobileNoController!.text = "";
      otpMobileNo!.value = "";
      cursorPosition = 0;
    } else {
      String finalValue = cleanedValue.length > 10
          ? cleanedValue.substring(0, 10)
          : cleanedValue;

      otpMobileNoController!.text = finalValue;

      if (cursorPosition > finalValue.length) {
        cursorPosition = finalValue.length;
      }

      otpMobileNo!.value = finalValue;
    }

    otpMobileNoController!.selection = TextSelection.fromPosition(
      TextPosition(offset: cursorPosition),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized ||
        form == null ||
        otpMobileNoController == null ||
        otpMobileNo == null) {
      return const Scaffold(
        body: Backgroundscreen(
          page: SafeArea(
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Backgroundscreen(
        page: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ReactiveForm(
                    formGroup: form!,
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 25.w,
                          vertical: 10.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextFormField(
                              label: 'Mobile number',
                              controller: otpMobileNoController!,
                              keyboardType: TextInputType.phone,
                              onChanged: _handlePhoneNumberChange,
                            ),
                            SizedBox(height: 25.h),
                            sendOTPBtn(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
