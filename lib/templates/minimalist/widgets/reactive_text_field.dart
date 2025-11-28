/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The `ReactiveCustomTextField` widget is a customizable text input field built with Flutter and the `reactive_forms` package.
/// It supports custom error messages, a text visibility toggle, and integrates with `FormControl<String>` for form handling and validation.
/// The widget is customizable with options for prefix/suffix icons, flexible styling, and support for both required and optional fields.
///
/// Modifications:
///
///   FocusScope.of(context).nextFocus(); added this line

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../constants/color_constants.dart';
import '../../../utils/custom_logger.dart';

class ReactiveCustomTextField extends StatefulWidget {
  final AbstractControl<dynamic> formControl;
  final String? label;
  final String hintText;
  final bool isNumber;
  final int maxLines;
  final bool hideText;
  final bool readOnly;
  final bool isReq;
  final int? maxLength;
  final Widget? suffix;
  final Widget? prefix;
  final bool autofocus;
  final bool isDense;
  final Map<String, String Function(Object)>? validationMsg;
  final Widget? suffixButton;
  final Function(String)? onChange;
  final TextEditingController? controller;
  final Widget? labelWidget;
  final bool isLabelBold;
  final String? subLabel;
  final bool enabled;
  final TextInputAction textInputAction;

  const ReactiveCustomTextField(
      {super.key,
      required this.formControl,
      required this.hintText,
      this.isReq = true,
      this.isNumber = false,
      this.textInputAction = TextInputAction.next,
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
      this.validationMsg,
      this.isLabelBold = false,
      this.subLabel = "",
      this.labelWidget,
      this.prefix,
      this.enabled = true});

  @override
  State<ReactiveCustomTextField> createState() =>
      _ReactiveCustomTextFieldState();
}

class _ReactiveCustomTextFieldState extends State<ReactiveCustomTextField> {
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
            Row(
              children: [
                Semantics(
                  enabled: true,
                  child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                          text: widget.label,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  fontWeight: widget.isLabelBold
                                      ? FontWeight.w900
                                      : FontWeight.w500,
                                  color: isError
                                      ? ColorConstants.redColor
                                      : ColorConstants.bigTextColor,
                                  // Colors.black,
                                  fontSize: 15.r),
                          children: [
                            TextSpan(
                                text: widget.subLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: ColorConstants.bigTextColor,
                                        //  Colors.black,
                                        fontSize: 12.r)),
                            if (widget.isReq)
                              TextSpan(
                                  text: "\t\t*",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                          color: ColorConstants.redColor))
                          ])),
                ),
                if (widget.labelWidget != null) widget.labelWidget!
              ],
            ),
          SizedBox(height: 8.r),
          Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: ColorConstants.boxColor,
                // color: const Color.fromARGB(185, 255, 255, 255),
                // border: Border.all(color: Colors.white),{kusuma}
                // gradient: ColorConstants.whiteGradient,
                boxShadow: ColorConstants.boxShadow),
            child: Opacity(
              opacity: widget.readOnly ? 0.5 : 1,
              child: Semantics(
                identifier: "input_${widget.hintText}",
                child: ReactiveTextField(
                  // key: Key("${widget.label}"),
                  onEditingComplete: (_) {},
                  onSubmitted: (_) {
                    //Added this line ,when clicking on next arrow in keyboard it goes to next field.{kusuma}
                    FocusScope.of(context).nextFocus();
                  },

                  formControl: widget.formControl as FormControl<String>,
                  // formControlName:widget.formName ,
                  autofocus: widget.autofocus,

                  readOnly: widget.readOnly,
                  obscureText: widget.hideText ? hideText : false,
                  cursorColor: ColorConstants.primaryTextColor,

                  maxLines: widget.maxLines,
                  maxLength: widget.maxLength,
                  controller: widget.controller,
                  validationMessages: widget.validationMsg,
                  onChanged: (v) {
                    CustomLogger.debug(v.value);
                    if (v.value != null && widget.onChange != null) {
                      widget.onChange!(v.value!);
                    }
                  },
                  keyboardType: widget.isNumber
                      ? TextInputType.number
                      : TextInputType.text,
                  textInputAction: widget.textInputAction,

                  // textInputAction: widget.textInputAction,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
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
                                identifier: "btn_${hideText ? "hide" : "show"}",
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
                        ? Semantics(
                            excludeSemantics: true,
                            child: Transform.scale(
                                scale: 0.37, child: widget.prefix))
                        : null,
                    // suffix: widget.suffix,
                    labelStyle: TextStyle(
                        color: isError
                            ? ColorConstants.redColor
                            : ColorConstants.bigTextColor,
                        // ColorConstants.primaryColor,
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
          ),
          ReactiveValueListenableBuilder<String>(
              formControl: widget.formControl as FormControl<String>,
              builder: (context, control, _) {
                String? errorMsg;

                CustomLogger.debug("IS DIRTY : ${control.dirty}");

                CustomLogger.debug("IS TOUCHED : ${control.touched}");
                if (control.invalid &&
                    control.dirty &&
                    widget.validationMsg != null) {
                  final errorKey = control.errors.keys.first;

                  CustomLogger.debug("error key : $errorKey");
                  errorMsg = widget.validationMsg![errorKey]
                      ?.call(control.errors[errorKey]!);

                  CustomLogger.debug("error key : $errorMsg");
                }

                return errorMsg != null
                    ? Padding(
                        padding: EdgeInsets.only(left: 22.r, top: 5.r),
                        child: Text(
                          errorMsg,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstants.redColor,
                                  letterSpacing: 0.3,
                                  fontSize: 11.r),
                        ),
                      )
                    : const SizedBox();
              })
        ],
      ),
    );
  }
}
