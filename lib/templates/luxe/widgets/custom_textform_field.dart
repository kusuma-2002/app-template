import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../constants/color_constants.dart';

class CustomTextFormField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final bool isReq;
  final bool isPassword;
  final TextInputType keyboardType;
  final int? maxLength;
  final void Function(String)? onChanged;
  final bool showPrefix91;
  final Map<String, String Function(Object)>? validationMsg;
  final Function(String)? onChange;
  final bool isNumber;
  final bool readOnly;
  final Function(String?)? validator;
  final Function(String?)? onSaved;
  final bool autofocus;
  final TextInputAction textInputAction;
  const CustomTextFormField({
    super.key,
    required this.controller,
    this.isReq = true,
    required this.label,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.maxLength,
    this.onChanged,
    this.showPrefix91 = false,
    this.validationMsg,
    this.onChange,
    this.isNumber = false,
    this.readOnly = false,
    this.validator,
    this.onSaved,
    this.autofocus = false,
    this.textInputAction = TextInputAction.next,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _obscureText = true;
  bool _isFocused = false;
  bool isError = false;
  String? errorTxt;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    final Color unfocusedColor = isLight
        ? ColorConstantsThemeT3.smalltextColor
        : ColorConstantsdarkThemeT3.subtextColor;

    final Color focusedColor = isLight
        ? ColorConstantsThemeT3.primaryColor
        : ColorConstantsdarkThemeT3.primaryColor;

    return Focus(
      onFocusChange: (hasFocus) {
        setState(() {
          _isFocused = hasFocus;
        });
      },
      child: TextFormField(
        controller: widget.controller,
        obscureText: widget.isPassword ? _obscureText : false,
        maxLength: widget.isNumber ? 10 : widget.maxLength,
        onChanged: (value) {
          if (widget.onChanged != null) {
            widget.onChanged!(value);
          }
          if (widget.onChange != null) {
            widget.onChange!(value);
          }
        },
        autofocus: widget.autofocus,
        readOnly: widget.readOnly,
        inputFormatters: widget.isNumber
            ? [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
                TextInputFormatter.withFunction((oldValue, newValue) {
                  if (newValue.text.length <= 10) {
                    return newValue;
                  }
                  return TextEditingValue(
                    text: newValue.text.substring(0, 10),
                    selection: TextSelection.collapsed(
                      offset: oldValue.selection.baseOffset,
                    ),
                  );
                }),
              ]
            : widget.maxLength != null
                ? [LengthLimitingTextInputFormatter(widget.maxLength)]
                : null,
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
            widget.isNumber ? TextInputType.number : widget.keyboardType,
        textInputAction: widget.textInputAction,
        style: TextStyle(
          fontSize: 14.sp,
          fontFamily: "Lato",
        ),
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: TextStyle(
            fontFamily: "Lato",
            fontWeight: FontWeight.w600,
            fontSize: 12.sp,
            color: _isFocused ? focusedColor : unfocusedColor,
          ),
          prefixText: widget.showPrefix91 ? '+91 ' : null,
          prefixStyle: TextStyle(
              fontFamily: "Lato",
              color: _isFocused ? focusedColor : unfocusedColor,
              fontSize: 13.sp,
              letterSpacing: 0.5.h),
          counterText: '',
          contentPadding: EdgeInsets.symmetric(vertical: 5.h),
          suffixIcon: widget.isPassword
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                  icon: SvgPicture.asset(
                    _obscureText
                        ? "lib/assets/icons/luxe/visibility.svg"
                        : "lib/assets/icons/luxe/visibility_off.svg",
                    color: isLight
                        ? ColorConstantsThemeT3.smalltextColor
                        : ColorConstantsdarkThemeT3.subtextColor,
                  ),
                )
              : null,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: isError
                  ? Colors.red
                  : isLight
                      ? ColorConstantsThemeT3.disabledColor.withOpacity(0.3.r)
                      : ColorConstantsThemeT3.backgroundBoxColor,
            ),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: isError
                  ? Colors.red
                  : isLight
                      ? ColorConstantsThemeT3.disabledColor.withOpacity(0.3.r)
                      : ColorConstantsThemeT3.backgroundBoxColor,
              width: 1.w,
            ),
          ),
          errorBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Colors.red,
              width: 1.w,
            ),
          ),
          focusedErrorBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Colors.red,
              width: 1.w,
            ),
          ),
        ),
      ),
    );
  }
}
