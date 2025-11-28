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
            ReactiveValueListenableBuilder(
              formControl: widget.formControl,
              builder: (context, control, child) {
                final bool showError =
                    control.invalid && (control.dirty || control.touched);

                return Row(
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: widget.label,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: widget.isLabelBold
                                  ? FontWeight.w900
                                  : FontWeight.w500,
                              color: showError
                                  ? (Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.deleteIconColor
                                      : ColorConstantsdarkThemeT2
                                          .deleteIconColor)
                                  : Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.textColor
                                      : ColorConstantsdarkThemeT2.textColor,
                              fontSize: 13.r,
                            ),
                        children: [
                          TextSpan(
                            text: widget.subLabel,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.primaryColor
                                      : ColorConstantsdarkThemeT2.primaryColor,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12.r,
                                ),
                          ),
                          if (widget.isReq)
                            TextSpan(
                              text: "\t\t*",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT2.deleteIconColor
                                        : ColorConstantsdarkThemeT2
                                            .deleteIconColor,
                                    fontSize: 14.r,
                                  ),
                            ),
                        ],
                      ),
                    ),
                    if (widget.labelWidget != null) widget.labelWidget!,
                  ],
                );
              },
            ),
          SizedBox(height: 10.r),
          ReactiveTextField(
            formControl: widget.formControl as FormControl<String>,
            readOnly: widget.readOnly,
            obscureText: widget.hideText ? hideText : false,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            controller: widget.controller,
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
                      ? ColorConstantsThemeT4.textPrimary
                      : ColorConstantsdarkThemeT4.textPrimary,
                ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.disabledColor
                        : ColorConstantsdarkThemeT4.subtextColor,
                  ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.r,
                vertical: 13.r,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.subtextColor
                      : ColorConstantsdarkThemeT4.subtextColor,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.disabledColor
                      : ColorConstantsdarkThemeT4.subtextColor,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.textPrimary
                      : ColorConstantsdarkThemeT4.primaryColorTop,
                  width: 1,
                ),
              ),
              errorStyle: TextStyle(fontSize: 0, height: 0),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.deleteIconColor
                      : ColorConstantsdarkThemeT4.deleteIconColor,
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1,
                ),
              ),
              suffixIcon: widget.suffixButton ??
                  (widget.hideText
                      ? IconButton(
                          icon: SvgPicture.asset(
                              hideText
                                  ? "lib/assets/icons/modern/eye.svg"
                                  : "lib/assets/icons/modern/close-eye.svg",
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? Colors.black
                                  : Colors.white),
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
                  ? ColorConstantsThemeT4.backgroundBoxColor
                  : ColorConstantsdarkThemeT4.backgroundBoxColor,
            ),
          ),
        ],
      ),
    );
  }
}
