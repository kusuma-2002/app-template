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
          cursorColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsTheme.primaryColor
              : ColorConstantsdarkTheme.primaryColor,
          autoFocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autoDismissKeyboard: true,
          beforeTextPaste: (text) => true,
          // onChanged: (value) {},
          // pastedTextStyle: TextStyle(color: Colors.black),
          // textStyle: TextStyle(color: Colors.black),
          // decorate each box
          boxShadows: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.subtextColor
                  : ColorConstantsdarkTheme.subtextColor,
              blurRadius: 5,
              offset: const Offset(0, 1),
            ),
          ],
          // hintCharacter: "*",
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
            shape: PinCodeFieldShape.box,
            borderRadius: BorderRadius.circular(8.r),
            fieldOuterPadding: EdgeInsets.symmetric(horizontal: 2.r),
            fieldHeight: 45.r,
            fieldWidth: 45.r,
            activeFillColor: Colors.transparent,
            inactiveFillColor: Colors.transparent,
            selectedFillColor: Colors.transparent,
            activeColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.primaryColor
                : ColorConstantsdarkTheme.primaryColor,
            inactiveColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.subtextColor
                : ColorConstantsdarkTheme.subtextColor,
            selectedColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.primaryColor
                : ColorConstantsdarkTheme.primaryColor,
          ),
          animationDuration: const Duration(milliseconds: 300),
          textStyle: TextStyle(
            fontSize: 21.r,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor
                : ColorConstantsdarkTheme.textColor,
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
