import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../constants/color_constants.dart';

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
      padding: EdgeInsets.symmetric(vertical: 8.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null)
            Semantics(
              enabled: true,
              child: Row(
                children: [
                  RichText(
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
                                      ? ColorConstantsTheme.redColor
                                      : Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
                                  fontSize: 14.sp),
                          children: [
                            TextSpan(
                                text: widget.subLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsTheme.subtextColor
                                            : ColorConstantsdarkTheme
                                                .subtextColor,
                                        fontSize: 12.sp)),
                            if (widget.isReq)
                              TextSpan(
                                  text: "\t\t*",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                          color: ColorConstantsTheme.redColor))
                          ])),
                  if (widget.labelWidget != null) widget.labelWidget!
                ],
              ),
            ),
          SizedBox(height: 10.h),
          ReactiveTextField(
            formControl: widget.formControl as FormControl<String>,
            readOnly: widget.readOnly,
            obscureText: widget.hideText ? hideText : false,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            controller: widget.controller,
            cursorColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.primaryColor
                : ColorConstantsdarkTheme.primaryColor,
            validationMessages: widget.validationMsg,
            onChanged: (v) {
              if (v.value != null && widget.onChange != null) {
                widget.onChange!(v.value!);
              }
            },
            keyboardType:
                widget.isNumber ? TextInputType.number : TextInputType.text,
            textInputAction: widget.textInputAction,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 15.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.primaryColor
                      : ColorConstantsdarkTheme.primaryColor,
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1,
                ),
              ),
              suffixIcon: widget.suffixButton ??
                  (widget.hideText
                      ? IconButton(
                          icon: SvgPicture.asset(
                            width: 24.w,
                            height: 24.h,
                              hideText
                                  ? "lib/assets/icons/Show.svg"
                                  : "lib/assets/icons/Hide.svg",
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? Colors.black
                                  : Colors.white),
                          //  Icon(
                          //   hideText ? Icons.visibility : Icons.visibility_off,
                          //   size: 20.r,
                          // ),
                          onPressed: () {
                            setState(() {
                              hideText = !hideText;
                            });
                          },
                        )
                      : null),
              prefixIcon: widget.prefix,
              isDense: true,
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.backgroundBoxColor
                  : ColorConstantsdarkTheme.backgroundBoxColor,
            ),
          ),
          // ReactiveValueListenableBuilder<String>(
          //   formControl: widget.formControl as FormControl<String>,
          //   builder: (context, control, _) {
          //     String? errorMsg;
          //     if (control.invalid && control.dirty && widget.validationMsg != null) {
          //       final errorKey = control.errors.keys.first;
          //       errorMsg = widget.validationMsg![errorKey]?.call(control.errors[errorKey]!);
          //     }
          //     return errorMsg != null
          //         ? Padding(
          //             padding: EdgeInsets.only(top: 4.r),
          //             child: Text(
          //               errorMsg,
          //               style: Theme.of(context).textTheme.bodySmall?.copyWith(
          //                     color: Colors.red,
          //                   ),
          //             ),
          //           )
          //         : const SizedBox();
          //   },
          // ),
        ],
      ),
    );
  }
}
