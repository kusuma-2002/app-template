import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final String hintText;
  final Function(String?)? validator;
  final Function(String?)? onSaved;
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

  const CustomTextField({
    Key? key,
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
    this.validator,
    this.onSaved,
    this.isLabelBold = false,
    this.subLabel = "",
    this.labelWidget,
    this.prefix,
    this.enabled = true,
  }) : super(key: key);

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
                                      ? ColorConstants.redColor
                                      : (Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT4.textPrimary
                                          : ColorConstantsdarkThemeT4
                                              .textPrimary),
                                  fontSize: 15.r),
                          children: [
                            TextSpan(
                                text: widget.subLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT4.textPrimary
                                            : ColorConstantsdarkThemeT4
                                                .textPrimary,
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
                  if (widget.labelWidget != null) widget.labelWidget!
                ],
              ),
            ),
          SizedBox(height: 10.r),
          TextFormField(
            controller: widget.controller,
            readOnly: widget.readOnly,
            obscureText: widget.hideText ? hideText : false,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            onChanged: widget.onChange,
            validator: (value) {
              if (widget.validator != null) {
                final msg = widget.validator!(value);
                if (msg != null) {
                  setState(() {
                    isError = true;
                    errorTxt = msg as String?;
                  });
                } else if (msg == null && isError) {
                  setState(() {
                    isError = false;
                    errorTxt = null;
                  });
                }
                return msg as String?;
              }
              return null;
            },
            onSaved: widget.onSaved,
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
                        ? ColorConstantsThemeT4.subtextColor
                        : ColorConstantsdarkThemeT4.subtextColor,
                  ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.r,
                vertical: 12.r,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.primaryColorBottom
                      : ColorConstantsdarkThemeT4.primaryColorBottom,
                  width: 3,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ?  ColorConstantsThemeT4.primaryColorBottom
                      : ColorConstantsdarkThemeT4.primaryColorBottom,
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: Colors.red,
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
                          icon: Icon(
                            hideText ? Icons.visibility : Icons.visibility_off,
                            size: 20.r,
                          ),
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
                  ? ColorConstantsThemeT4.backgroundColor
                  : ColorConstantsdarkThemeT4.backgroundColor,
            ),
          ),
          if (errorTxt != null)
            Padding(
              padding: EdgeInsets.only(top: 4.r),
              child: Text(
                errorTxt!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
