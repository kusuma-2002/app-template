/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The OTPTextField widget uses the Pinput package for a customizable, animated OTP input field with autofill, validation, and styling features.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';

class OTPTextField extends GetView<AuthController> {
  final TextEditingController textEditingController;

  const OTPTextField({super.key, required this.textEditingController});

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Padding(
        padding: EdgeInsets.only(top: 12.r, bottom: 20.r),
        child: PinCodeTextField(
          appContext: context,
          length: 6,
          controller: textEditingController,
          cursorColor: ColorConstants.primaryColor,
          autoFocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autoDismissKeyboard: true,
          hintCharacter: "*",
          // obscuringWidget: Text(
          //   '*',
          //   textAlign: TextAlign.center,
          //   style: Theme.of(context)
          //       .textTheme
          //       .bodyMedium
          //       ?.copyWith(fontSize: 22.r, color: Colors.black38),
          // ),
          enableActiveFill: true,
          animationType: AnimationType.fade,
          pinTheme: PinTheme(
            shape: PinCodeFieldShape.underline,
            fieldOuterPadding: EdgeInsets.symmetric(horizontal: 2.r),
            fieldHeight: 45.r,
            fieldWidth: 45.r,
            activeFillColor: Colors.transparent,
            inactiveFillColor: Colors.transparent,
            selectedFillColor: Colors.transparent,
            activeColor: ColorConstants.primaryColor,
            inactiveColor: Colors.black45,
            selectedColor: ColorConstants.primaryColor,
          ),
          animationDuration: const Duration(milliseconds: 300),
          textStyle: TextStyle(
            fontSize: 21.r,
            color: ColorConstants.bigTextColor,
            // color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
          onChanged: (val) {
            controller.otp.value = val;
          },
        ),
      ),
    );
  }
}
