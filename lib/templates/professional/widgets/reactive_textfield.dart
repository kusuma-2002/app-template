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
  final FocusNode? focusNode;
  final bool enabled;
  final Function(String)? onInit;

  final TextInputAction textInputAction;

  const ReactiveCustomTextField(
      {super.key,
      required this.formControl,
      required this.hintText,
      this.isReq = true,
      this.isNumber = false,
      this.focusNode,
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
      this.onInit,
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

  late FocusNode _focusNode; // Persistent focus node

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose(); // Dispose only if we created it
    }
    super.dispose();
  }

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
                                  ? ColorConstantsThemeT2.redColor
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
            cursorColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.primaryColor
                : ColorConstantsdarkThemeT2.primaryColor,
            formControl: widget.formControl as FormControl<String>,
            readOnly: widget.readOnly,
            obscureText: widget.hideText ? hideText : false,
            maxLines: widget.maxLines,
            // focusNode: widget.focusNode ?? FocusNode(),
            focusNode: _focusNode,
            maxLength: widget.maxLength,
            controller: widget.controller,
            showCursor: true,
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
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor,
                ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.disabledColor
                        : ColorConstantsdarkThemeT2.subtextColor,
                  ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.r,
                vertical: 13.r,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.subtextColor
                      : ColorConstantsdarkThemeT2.subtextColor,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.disabledColor
                      : ColorConstantsdarkThemeT2.subtextColor,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor,
                  width: 1,
                ),
              ),
              errorStyle:
                  const TextStyle(fontSize: 0, height: 0, color: Colors.red),

              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.deleteIconColor
                      : ColorConstantsdarkThemeT2.deleteIconColor,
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

              // errorText: "",
              suffixIcon: widget.suffixButton ??
                  (widget.hideText
                      ? IconButton(
                          icon: SvgPicture.asset(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.borderColor
                                    : ColorConstantsdarkThemeT2.textColor,
                            hideText
                                ? "lib/assets/icons/Show.svg"
                                : "lib/assets/icons/Hide.svg",
                            height: 20.r,
                            width: 20.r,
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
                  ? ColorConstantsThemeT2.backgroundBoxColor
                  : ColorConstantsdarkThemeT2.backgroundBoxColor,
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
                    ? SizedBox(
                        width: double.infinity,
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: Text(
                            errorMsg,
                            // textAlign: te,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    color: Colors.red,
                                    letterSpacing: 0.3,
                                    fontSize: 12.r),
                          ),
                        ),
                      )
                    : const SizedBox();
              })
        ],
      ),
    );
  }
}
