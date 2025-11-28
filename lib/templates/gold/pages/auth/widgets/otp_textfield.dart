import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';

class OTPTextField extends GetView<AuthController> {
  final TextEditingController textEditingController;
  final bool isInvalid; // Add this parameter to track invalid state

  const OTPTextField({
    super.key,
    required this.textEditingController,
    this.isInvalid = false, // Default to false
  });

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Padding(
        padding: EdgeInsets.only(top: 12.r, bottom: 20.r),
        child: PinCodeTextField(
          appContext: context,
          length: 6,
          controller: textEditingController,
          cursorColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT2.textColor
              : ColorConstantsdarkThemeT2.textColor,
          autoFocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autoDismissKeyboard: true,
          beforeTextPaste: (text) => true,
          enableActiveFill: true,
          animationType: AnimationType.fade,
          pinTheme: PinTheme(
            shape: PinCodeFieldShape.box,
            borderRadius: BorderRadius.circular(8.r),
            fieldHeight: 50.r,
            fieldWidth: 45.r,
            borderWidth: isInvalid ? 2.r : 1.r, // Thicker border when invalid
            // Dynamic colors based on invalid state
            activeFillColor: isInvalid
                ? Colors.red.shade50 // Light red background when invalid
                : Colors.white, // Clean white background when valid
            inactiveFillColor: isInvalid
                ? Colors.red.shade50 // Light red background when invalid
                : Colors.white, // Clean white background when valid
            selectedFillColor: isInvalid
                ? Colors.red.shade50 // Light red background when invalid
                : Colors.white, // Clean white background when valid
            activeColor: isInvalid
                ? Colors.red.shade400 // Red border when invalid and active
                : Colors
                    .grey.shade400, // Light grey border when valid and active
            inactiveColor: isInvalid
                ? Colors.red.shade300 // Red border when invalid and inactive
                : Colors.grey.shade300, // Lighter grey when valid and inactive
            selectedColor: isInvalid
                ? Colors.red.shade600 // Dark red when invalid and selected
                : Colors.grey.shade600, // Darker grey when valid and selected
            disabledColor: isInvalid
                ? Colors.red.shade200 // Light red when invalid and disabled
                : Colors.grey.shade200, // Light grey when valid and disabled
          ),
          animationDuration: const Duration(milliseconds: 300),
          textStyle: TextStyle(
            fontSize: 21.r,
            color: isInvalid
                ? Colors.red.shade700 // Red text when invalid
                : (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.textColor
                    : ColorConstantsdarkThemeT4.backgroundColor),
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
