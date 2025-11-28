import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class PaymentMethodDropdown extends StatefulWidget {
  final bool? selectedValue; // nullable to support 'no selection'
  final Function(bool?) onChanged;
  final bool showOnlineOption;

  const PaymentMethodDropdown({
    Key? key,
    required this.selectedValue,
    required this.onChanged,
    required this.showOnlineOption,
  }) : super(key: key);

  @override
  State<PaymentMethodDropdown> createState() => _PaymentMethodDropdownState();
}

class _PaymentMethodDropdownState extends State<PaymentMethodDropdown> {
  final LayerLink _layerLink = LayerLink();
  bool _isOpen = false;
  late OverlayEntry _overlayEntry;

  String get _selectedText {
    if (widget.selectedValue == null) return "Payment methods";
    return widget.selectedValue! ? "Online Payment" : "Cash on delivery";
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          offset: Offset(0.0, size.height),
          child: Material(
            elevation: 4.0,
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.backgroundBoxColor
                : ColorConstantsdarkThemeT3.backgroundBoxColor,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.showOnlineOption)
                    _buildDropdownItem(true, "Online Payment",
                        "(UPI, Netbanking, Cards, Wallets...)"),
                  _buildDropdownItem(false, "Cash on delivery", null),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownItem(bool value, String title, String? subtitle) {
    return InkWell(
      onTap: () {
        widget.onChanged(value);
        _toggleDropdown();
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
        child: RichText(
          text: TextSpan(
            text: title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 15.r,
                fontFamily: "Lato",
                fontWeight: FontWeight.w600),
            children: subtitle != null
                ? [
                    TextSpan(
                      text: "\n$subtitle",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 11.r,
                            fontWeight: FontWeight.w400,
                            fontFamily: "Lato",
                          ),
                    )
                  ]
                : [],
          ),
        ),
      ),
    );
  }

  void _toggleDropdown() {
    setState(() {
      if (_isOpen) {
        _overlayEntry.remove();
      } else {
        _overlayEntry = _createOverlayEntry();
        Overlay.of(context).insert(_overlayEntry);
      }
      _isOpen = !_isOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6.h),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: ColorConstantsThemeT3.borderColor,
              width: 1,
            ),
          ),
        ),
        child: InkWell(
          onTap: _toggleDropdown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Semantics(
                  enabled: true,
                  child: widget.selectedValue == null
                      ? Text(
                          "Payment methods",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                fontSize: 15.r,
                                fontWeight: FontWeight.w400,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3.subtextColor,
                              ),
                        )
                      : widget.selectedValue!
                          ? RichText(
                              text: TextSpan(
                                text: "Online Payment",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT3.subtextColor
                                            : ColorConstantsdarkThemeT3
                                                .subtextColor,
                                        fontSize: 15.r,
                                        fontFamily: "Lato",
                                        fontWeight: FontWeight.w600),
                                children: [
                                  TextSpan(
                                      text:
                                          "\n(UPI, Netbanking, Cards, Wallets...)",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                              color: Theme.of(context)
                                                          .brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT3
                                                      .subtextColor
                                                  : ColorConstantsdarkThemeT3
                                                      .subtextColor,
                                              fontSize: 11.r,
                                              fontFamily: "Lato",
                                              fontWeight: FontWeight.w400))
                                ],
                              ),
                            )
                          : Text(
                              "Cash on delivery",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.subtextColor
                                          : ColorConstantsdarkThemeT3
                                              .subtextColor,
                                      fontFamily: "Lato",
                                      fontSize: 15.r,
                                      fontWeight: FontWeight.w600),
                            ),
                ),
              ),
              Icon(
                size: 30.r,
                _isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.subtextColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    if (_isOpen) {
      _overlayEntry.remove();
    }
    super.dispose();
  }
}
