import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class PaymentMethodDropdown extends StatefulWidget {
  final bool selectedValue;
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
    return widget.selectedValue ? "Online Payment" : "Cash on delivery";
  }

  OverlayEntry _createOverlayEntry() {
    // Determine the render box of the dropdown button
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
                ? ColorConstantsThemeT2.backgroundBoxColor
                : ColorConstantsdarkThemeT2.primaryColor,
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
        padding: EdgeInsets.symmetric(vertical: 12.r, horizontal: 16.r),
        child: RichText(
          text: TextSpan(
            text: title,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 15.r, fontWeight: FontWeight.w600),
            children: subtitle != null
                ? [
                    TextSpan(
                        text: "\n$subtitle",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 11.r, fontWeight: FontWeight.w400))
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
        margin: EdgeInsets.symmetric(vertical: 6.r),
        child: InkWell(
          onTap: _toggleDropdown,
          child: Container(
           
            
            padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 12.r),
            decoration: BoxDecoration(
              
              border: Border.all(
                color: _isOpen
                    ? Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.primaryColor
                        : ColorConstantsdarkThemeT2.primaryColor
                    : Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.subtextColor
                        : ColorConstantsdarkThemeT2.subtextColor,
                width: _isOpen ? 1.5 : 1.0,
              ),
              borderRadius: BorderRadius.circular(14),
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.backgroundBoxColor
                  : ColorConstantsdarkThemeT2.backgroundBoxColor,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Semantics(
                  enabled: true,
                  child: widget.selectedValue
                      ? RichText(
                          text: TextSpan(
                            text: "Online Payment",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    fontSize: 15.r,
                                    fontWeight: FontWeight.w600),
                            children: [
                              TextSpan(
                                  text:
                                      "\n(UPI, Netbanking, Cards, Wallets...)",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                          fontSize: 11.r,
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
                                  fontSize: 15.r, fontWeight: FontWeight.w600),
                        ),
                ),
                Icon(
                  _isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.subtextColor
                      : ColorConstantsdarkThemeT2.subtextColor,
                ),
              ],
            ),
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
