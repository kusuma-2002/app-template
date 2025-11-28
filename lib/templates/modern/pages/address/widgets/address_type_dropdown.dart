import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/models/lookup_model.dart';

class AddressTypeDropdown extends StatefulWidget {
  final LookUpModel? selectedValue;
  final Function(LookUpModel?) onChanged;
  final List<LookUpModel> addressTypes;

  const AddressTypeDropdown({
    Key? key,
    required this.selectedValue,
    required this.onChanged,
    required this.addressTypes,
  }) : super(key: key);

  @override
  State<AddressTypeDropdown> createState() => _AddressTypeDropdownState();
}

class _AddressTypeDropdownState extends State<AddressTypeDropdown> {
  final LayerLink _layerLink = LayerLink();
  bool _isOpen = false;
  OverlayEntry? _overlayEntry;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      _closeDropdown();
    }
  }

  String get _selectedText {
    return widget.selectedValue?.lookupDescription ?? "Select Address Type";
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

   
    final screenSize = MediaQuery.of(context).size;
    
    
    
    const itemHeight = 50.0;
    const maxItems = 5; 
    final dropdownHeight = math.min(widget.addressTypes.length * itemHeight, maxItems * itemHeight);
    
    
    final double leftPosition = (screenSize.width - size.width) / 2;
    
   
    final double topPosition = (screenSize.height - dropdownHeight) / 2;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
       
        left: leftPosition,
        top: topPosition,
        child: Material(
          elevation: 8.0,
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsTheme.backgroundBoxColor
              : ColorConstantsdarkTheme.backgroundBoxColor,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: dropdownHeight,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: widget.addressTypes.map(_buildDropdownItem).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownItem(LookUpModel type) {
    final bool isSelected = widget.selectedValue?.lookupID == type.lookupID;
    return InkWell(
      onTap: () {
        widget.onChanged(type);
        _closeDropdown();
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.r, horizontal: 16.r),
        child: Text(
          type.lookupDescription,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 15.r,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.primaryColor
                        : ColorConstantsdarkTheme.primaryColor
                    : null,
              ),
        ),
      ),
    );
  }

  void _openDropdown() {
    if (!_isOpen) {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
      setState(() {
        _isOpen = true;
      });
      _focusNode.requestFocus();
    }
  }

  void _closeDropdown() {
    if (_isOpen && _overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
      setState(() {
        _isOpen = false;
      });
    }
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      child: CompositedTransformTarget(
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
                          ? ColorConstantsTheme.primaryColor
                          : ColorConstantsdarkTheme.primaryColor
                      : Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.subtextColor
                          : ColorConstantsdarkTheme.subtextColor,
                  width: _isOpen ? 1.5 : 1.0,
                ),
                borderRadius: BorderRadius.circular(14),
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.backgroundBoxColor
                    : ColorConstantsdarkTheme.backgroundBoxColor,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _selectedText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 15.r,
                            fontWeight: FontWeight.w600,
                            overflow: TextOverflow.ellipsis,
                          ),
                    ),
                  ),
                  Icon(
                    _isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.subtextColor
                        : ColorConstantsdarkTheme.subtextColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }
}