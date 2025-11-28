/// Company: AppifyRetail.
/// Author: Jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The code defines two methods for displaying notifications in a Flutter app: `customSnackBar` and `overlaySnackBar`.
/// The `customSnackBar` method uses `Get.snackbar` to show a customizable message with an optional error state, displaying a gradient background, an icon, and text, while also supporting different animations and durations.
/// The `overlaySnackBar` method creates an overlay using `OverlayEntry`, showing a custom widget with a message and an optional error state, which can be dismissed after a short delay.
///
///
/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../constants/color_constants.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final String hintText;
  final Function validator;
  final Function onSaved;
  final bool isNumber;
  final String? initalValue;
  final int maxLines;
  final bool hideText;
  final bool readOnly;
  final bool isReq;
  final int? maxLength;
  final Widget? suffix;
  final Widget? prefix;
  final bool autofocus;
  final bool isDense;
  final Widget? suffixButton;
  final Function(String)? onChange;
  final double radius;
  final TextEditingController? controller;
  final TextInputAction textInputAction;
  const CustomTextField(
      {super.key,
      required this.isReq,
      required this.hintText,
      required this.validator,
      required this.onSaved,
      this.textInputAction = TextInputAction.next,
      this.isNumber = false,
      this.initalValue,
      this.suffixButton,
      this.maxLines = 1,
      this.hideText = false,
      this.readOnly = false,
      this.maxLength,
      this.suffix,
      this.autofocus = false,
      this.isDense = false,
      this.label,
      this.onChange,
      this.controller,
      this.radius = 30,
      this.prefix});

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool isError = false;
  bool hideText = true;
  String? errorTxt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: widget.isDense ? 5.r : 8.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null)
            Semantics(
              enabled: true,
              child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                      text: widget.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isError
                              ? ColorConstants.redColor
                              : ColorConstants.isDark
                                  ? Colors.white
                                  : ColorConstants.bigTextColor,
                          // Colors.black87,
                          fontSize: 15.r),
                      children: [
                        if (widget.isReq)
                          TextSpan(
                              text: "\t\t*",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: ColorConstants.redColor))
                      ])),
            ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                // color: const Color.fromARGB(185, 255, 255, 255),
                color: ColorConstants.boxColor,
                // border: Border.all(color: Colors.white),
                // gradient: ColorConstants.whiteGradient,
                boxShadow: ColorConstants.boxShadow),
            child: Semantics(
              identifier: "input_${widget.hintText}",
              child: TextFormField(
                key: Key("${widget.label}"),
                autofocus: widget.autofocus,
                readOnly: widget.readOnly,
                obscureText: widget.hideText ? hideText : false,
                cursorColor: ColorConstants.primaryTextColor,
                initialValue: widget.initalValue,
                maxLines: widget.maxLines,
                maxLength: widget.maxLength,
                controller: widget.controller,
                onChanged: widget.onChange,
                validator: (value) {
                  final msg = widget.validator(value);
                  if (msg != null) {
                    setState(() {
                      isError = true;
                    });
                    errorTxt = msg;
                  } else if (msg == null && isError) {
                    setState(() {
                      isError = false;
                    });
                    errorTxt = null;
                  }
                  return msg;
                },
                onSaved: (value) => widget.onSaved(value),
                keyboardType:
                    widget.isNumber ? TextInputType.number : TextInputType.text,
                textInputAction: widget.textInputAction,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.isDark ? Colors.white : Colors.black,
                    letterSpacing: 0.3.r,
                    fontSize: 12.5.r),
                decoration: InputDecoration(
                  // labelText: widget.label,
                  suffixIcon: widget.suffixButton != null
                      ? Padding(
                          padding: EdgeInsets.only(right: 20.r, top: 12.5.r),
                          child: widget.suffixButton)
                      : (widget.hideText
                          ? Semantics(
                              enabled: true,
                              button: true,
                              focusable: true,
                              child: GestureDetector(
                                  child: Transform.scale(
                                      scale: 0.5,
                                      child: SvgPicture.asset(
                                        !hideText
                                            ? "lib/assets/icons/Show.svg"
                                            : "lib/assets/icons/Hide.svg",
                                        width: 20.r,
                                        height: 20.r,
                                      )),
                                  onTap: () {
                                    setState(() {
                                      hideText = !hideText;
                                    });
                                  }),
                            )
                          : null),
                  prefixIcon: widget.prefix != null
                      ? Transform.scale(scale: 0.37, child: widget.prefix)
                      : null,
                  // suffix: widget.suffix,
                  labelStyle: TextStyle(
                      color: isError
                          ? ColorConstants.redColor
                          : ColorConstants.primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 13),
                  contentPadding: EdgeInsets.only(
                      left: 22.r, right: 22.r, top: 16.r, bottom: 15.r),
                  hintText: widget.hintText,
                  hintStyle: TextStyle(
                      color: ColorConstants.textNeutral.withOpacity(0.7),
                      fontWeight: FontWeight.w400,
                      fontSize: 12.r),
                  errorStyle: const TextStyle(
                    fontSize: 0.001,
                    height: 0,
                    decoration: TextDecoration.none,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  errorMaxLines: 1,
                  isDense: true,
                ),
              ),
            ),
          ),
          if (errorTxt != null)
            Padding(
              padding: EdgeInsets.only(left: 22.r, top: 5.r),
              child: Text(
                errorTxt!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.redColor,
                    letterSpacing: 0.3,
                    fontSize: 11.r),
              ),
            )
        ],
      ),
    );
  }
}
