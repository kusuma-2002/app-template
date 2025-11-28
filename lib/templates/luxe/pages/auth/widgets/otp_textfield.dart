import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../../../controller/auth_controller.dart';

class OTPTextField extends GetView<AuthController> {
  final TextEditingController textEditingController;
  final bool hasError;

  const OTPTextField({
    super.key,
    required this.textEditingController,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLightTheme = Theme.of(context).brightness == Brightness.light;

    // Define colors based on error state and theme
    Color getActiveFillColor() {
      if (hasError) {
        return Colors.red.withOpacity(0.1);
      }
      return isLightTheme ? Colors.grey.shade100 : Colors.grey.shade800;
    }

    Color getInactiveFillColor() {
      if (hasError) {
        return Colors.red.withOpacity(0.1);
      }
      return isLightTheme ? Colors.grey.shade100 : Colors.grey.shade800;
    }

    Color getSelectedFillColor() {
      if (hasError) {
        return Colors.red.withOpacity(0.1);
      }
      return isLightTheme ? Colors.grey.shade200 : Colors.grey.shade700;
    }

    Color getBorderColor() {
      return Colors.transparent;
    }

    Color getTextColor() {
      if (hasError) {
        return ColorConstantsThemeT3.deleteIconColor;
      }
      return isLightTheme
          ? ColorConstantsThemeT3.textColor
          : ColorConstantsdarkThemeT3.textColor;
    }

    Color getCursorColor() {
      if (hasError) {
        return Colors.red;
      }
      return isLightTheme
          ? ColorConstantsThemeT3.textColor
          : ColorConstantsdarkThemeT3.textColor;
    }

    return AutofillGroup(
      child: Padding(
        padding: EdgeInsets.only(top: 1.h, bottom: 5.w),
        child: PinCodeTextField(
          appContext: context,
          length: 6,
          controller: textEditingController,
          cursorColor: getCursorColor(),
          autoFocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autoDismissKeyboard: true,
          beforeTextPaste: (text) => true,
          enableActiveFill: true,
          animationType: hasError ? AnimationType.none : AnimationType.none,
          animationDuration: hasError ? Duration.zero : Duration.zero,
          pinTheme: PinTheme(
            shape: PinCodeFieldShape.box,
            borderRadius: BorderRadius.circular(10.r),
            fieldHeight: 40.h,
            fieldWidth: 44.w,
            activeFillColor: getActiveFillColor(),
            inactiveFillColor: getInactiveFillColor(),
            selectedFillColor: getSelectedFillColor(),
            activeColor: getBorderColor(),
            inactiveColor: getBorderColor(),
            selectedColor: getBorderColor(),
            borderWidth: 1.0,
          ),
          textStyle: TextStyle(
            fontFamily: "Lato",
            fontSize: 21.r,
            color: getTextColor(),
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

// ALTERNATIVE SOLUTION 3: Use AnimatedContainer wrapper for smoother transitions
class OTPTextFieldWithAnimatedContainer extends GetView<AuthController> {
  final TextEditingController textEditingController;
  final bool hasError;

  const OTPTextFieldWithAnimatedContainer({
    super.key,
    required this.textEditingController,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLightTheme = Theme.of(context).brightness == Brightness.light;

    Color getActiveFillColor() {
      if (hasError) {
        return Colors.red.withOpacity(0.1);
      }
      return isLightTheme ? Colors.grey.shade100 : Colors.grey.shade800;
    }

    Color getInactiveFillColor() {
      if (hasError) {
        return Colors.red.withOpacity(0.1);
      }
      return isLightTheme ? Colors.grey.shade100 : Colors.grey.shade800;
    }

    Color getSelectedFillColor() {
      if (hasError) {
        return Colors.red.withOpacity(0.1);
      }
      return isLightTheme ? Colors.grey.shade200 : Colors.grey.shade700;
    }

    Color getTextColor() {
      if (hasError) {
        return ColorConstantsThemeT3.deleteIconColor;
      }
      return isLightTheme
          ? ColorConstantsThemeT3.textColor
          : ColorConstantsdarkThemeT3.textColor;
    }

    Color getCursorColor() {
      if (hasError) {
        return Colors.red;
      }
      return isLightTheme
          ? ColorConstantsThemeT3.textColor
          : ColorConstantsdarkThemeT3.textColor;
    }

    return AutofillGroup(
      child: Padding(
        padding: EdgeInsets.only(top: 1.h, bottom: 5.w),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: PinCodeTextField(
            appContext: context,
            length: 6,
            controller: textEditingController,
            cursorColor: getCursorColor(),
            autoFocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autoDismissKeyboard: true,
            beforeTextPaste: (text) => true,
            enableActiveFill: true,
            // Disable internal animation to prevent conflicts
            animationType: AnimationType.none,
            animationDuration: Duration.zero,

            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              borderRadius: BorderRadius.circular(10.r),
              fieldHeight: 40.h,
              fieldWidth: 44.w,
              activeFillColor: getActiveFillColor(),
              inactiveFillColor: getInactiveFillColor(),
              selectedFillColor: getSelectedFillColor(),
              activeColor: Colors.transparent,
              inactiveColor: Colors.transparent,
              selectedColor: Colors.transparent,
              borderWidth: 1.0,
            ),
            textStyle: TextStyle(
              fontFamily: "Lato",
              fontSize: 21.r,
              color: getTextColor(),
              fontWeight: FontWeight.w600,
            ),
            onChanged: (val) {
              controller.otp.value = val;
            },
          ),
        ),
      ),
    );
  }
}
