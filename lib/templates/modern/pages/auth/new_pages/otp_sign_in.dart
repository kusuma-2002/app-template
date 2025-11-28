import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/templates/modern/background_screen.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/otp_page.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';
import 'package:new_big_boss/templates/modern/widgets/reactive_textfield.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/cutom_snackbar.dart';

class OtpSignin extends StatefulWidget {
  final bool loginReq;
  final bool isRegister;

  const OtpSignin({super.key, this.loginReq = false, this.isRegister = true});

  @override
  State<OtpSignin> createState() => _OtpSigninState();
}

class _OtpSigninState extends State<OtpSignin> {
  final AuthController controller = Get.find();

  final mobileController = TextEditingController();

  final form = FormGroup({
    'otpMobileNo': FormControl<String>(
      validators: [
        Validators.required,
        Validators.pattern(r'^[6-9]\d{9}$'),
      ],
    ),
  });

  final RxBool isFormValid = false.obs;

  @override
  void initState() {
    super.initState();

    form.valueChanges.listen((_) {
      isFormValid.value = form.valid;
    });

    isFormValid.value = form.valid;
  }

  @override
  Widget build(BuildContext context) {
    final otpMobileNo = form.control('otpMobileNo');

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
                    formGroup: form,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ReactiveCustomTextField(
                            label: 'Mobile number',
                            controller: mobileController,
                            formControl: otpMobileNo,
                            isLabelBold: true,
                            isReq: true,
                            isNumber: true,
                            hintText: "Enter your mobile number",
                            validationMsg: {
                              'required': (_) => 'Mobile number cannot be empty',
                              'pattern': (_) => 'Enter a valid 10-digit mobile number starting with 6-9',
                            },
                            onChange: (value) {
                              String cleaned = value.replaceAll(RegExp(r'\D'), '');
                              if (cleaned.length > 10) {
                                cleaned = cleaned.substring(0, 10);
                              }
                              if (cleaned.isNotEmpty && !RegExp(r'^[6-9]').hasMatch(cleaned)) {
                                cleaned = '';
                              }

                              mobileController.value = TextEditingValue(
                                text: cleaned,
                                selection: TextSelection.collapsed(offset: cleaned.length),
                              );
                              otpMobileNo.value = cleaned;
                            },
                          ),
                          SizedBox(height: 20.h),
                          Obx(() {
                           
                            return  customElevatedButton(
                                    isRounded: true,
                                    backColor: Theme.of(context).brightness == Brightness.light
                                        ? ColorConstantsTheme.primaryColor.withOpacity(isFormValid.value ? 1 : 0.6)
                                        : ColorConstantsdarkTheme.primaryColor.withOpacity(isFormValid.value ? 1 : 0.6),
                                    text: "Generate OTP",
                                    textColor: Theme.of(context).brightness == Brightness.light
                                        ? ColorConstantsdarkTheme.textColor
                                        : ColorConstantsTheme.textColor,
                                    onTap: isFormValid.value
                                        ? () {
                                            controller.emailOrNo = otpMobileNo.value;
                                            overlayLoading(controller.generateOtp(
                                              onSuccess: ({
                                                required OTPType otpType,
                                                required bool ifNewUser,
                                              }) {
                                                overlaySnackBar(message: "OTP sent successfully");
                                                Get.to(() => OTPPage(ifNewUser: ifNewUser, otpType: otpType));
                                              },
                                              onError: (msg) => overlaySnackBar(message: msg, error: true),
                                            ));
                                          }
                                        : (){},
                                  );
                          }),
                        ],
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
