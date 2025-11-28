import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class PaymentMethodDropdown extends StatefulWidget {
  final bool selectedValue;
  final Function(bool?) onChanged;
  final bool showOnlineOption;
  final GlobalKey<_PaymentMethodDropdownState>? dropdownKey;

  const PaymentMethodDropdown({
    Key? key,
    required this.selectedValue,
    required this.onChanged,
    required this.showOnlineOption,
    this.dropdownKey,
  }) : super(key: key ?? dropdownKey);

  @override
  _PaymentMethodDropdownState createState() => _PaymentMethodDropdownState();
}
class _PaymentMethodDropdownState extends State<PaymentMethodDropdown>
    with WidgetsBindingObserver {
  final LayerLink _layerLink = LayerLink();
  bool _isOpen = false;
  late OverlayEntry _overlayEntry;

  @override
  void initState() {
    super.initState();
    // Observe app lifecycle to handle navigation
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
   
    if (state == AppLifecycleState.paused && _isOpen) {
      _closeOverlay();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _closeOverlay();
    super.dispose();
  }

  void _closeOverlay() {
    if (_isOpen) {
      _overlayEntry.remove();
      _isOpen = false;
    }
  }

  void _toggleDropdown() {
    if (!_mounted()) return;

    if (_isOpen) {
      _closeOverlay();
      return;
    }

    
    _overlayEntry = _createOverlayEntry();
    try {
      Overlay.of(context)?.insert(_overlayEntry);
      _isOpen = true;
    } catch (e) {
     
      debugPrint("Failed to insert overlay: $e");
    }
  }

 
  bool _mounted() => Overlay.of(context) != null;

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.attached) {
      throw FlutterError('RenderBox not attached');
    }

    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx,
        top: offset.dy + size.height,
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0.0, size.height),
          child: Material(
            elevation: 4.0,
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT4.primaryColorBottom
                : ColorConstantsdarkThemeT4.primaryColorBottom,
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
        if (!_mounted()) return;
        widget.onChanged(value);
        _closeOverlay();
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.r, horizontal: 16.r),
        child: RichText(
          text: TextSpan(
            text: title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 15.r,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
            children: subtitle != null
                ? [
                    TextSpan(
                      text: "\n$subtitle",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 11.r,
                            fontWeight: FontWeight.w400,
                          ),
                    )
                  ]
                : [],
          ),
        ),
      ),
    );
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
                    ? ColorConstantsThemeT4.primaryColorBottom
                    : Colors.grey.shade300,
                width: _isOpen ? 1.5 : 1.0,
              ),
              borderRadius: BorderRadius.circular(14),
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT4.backgroundColor
                  : ColorConstantsdarkThemeT4.backgroundColor,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Semantics(
                  child: widget.selectedValue
                      ? RichText(
                          text: TextSpan(
                            text: "Online Payment",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 15.r,
                                  fontWeight: FontWeight.w600,
                                ),
                            children: [
                              TextSpan(
                                text: "\n(UPI, Netbanking, Cards, Wallets...)",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontSize: 11.r,
                                      fontWeight: FontWeight.w400,
                                    ),
                              )
                            ],
                          ),
                        )
                      : Text(
                          "Cash on delivery",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                fontSize: 15.r,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                ),
                Icon(
                  _isOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.primaryColorBottom
                      : ColorConstantsdarkThemeT4.primaryColorBottom,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}