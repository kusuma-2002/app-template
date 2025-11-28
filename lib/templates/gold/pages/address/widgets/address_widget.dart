import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/pages/address/pages/save_address_page.dart';
import 'package:new_big_boss/templates/gold/widgets/modal_sheets.dart';

import 'package:path/path.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/address_model.dart';
import '../../../widgets/cutom_snackbar.dart';

class AddressWidget extends GetView<AddressController> {
  final AddressModel address;
  final bool isAddChange;
  final BuildContext pageContext;
  int index;

  AddressWidget(
      {super.key,
      required this.address,
      required this.pageContext,
      this.isAddChange = false,
      this.index = 0});

  @override
  Widget build(BuildContext context) {
    final bool isLightTheme = Theme.of(context).brightness == Brightness.light;
    final addType = controller.addressTypes
        .firstWhereOrNull((add) => add.lookupID == address.addressType)
        ?.lookupCode;

    return GetBuilder<CartController>(
      id: 'changed-add',
      builder: (cartController) {
        // Check if this address is selected
        bool isSelected = isAddChange
            ? cartController.changedAddress?.addressID == address.addressID
            : address.isDefault;

        return Container(
          margin: EdgeInsets.symmetric(vertical: 8.r),
          child: _AddressWithActions(
            address: address,
            pageContext: pageContext,
            isSelected: isSelected,
            isLightTheme: isLightTheme,
            addType: addType,
            isAddChange: isAddChange,
            controller: controller,
          ),
        );
      },
    );
  }
}

class _AddressWithActions extends StatefulWidget {
  final AddressModel address;
  final BuildContext pageContext;
  final bool isSelected;
  final bool isLightTheme;
  final String? addType;
  final bool isAddChange;
  final AddressController controller;

  const _AddressWithActions({
    required this.address,
    required this.pageContext,
    required this.isSelected,
    required this.isLightTheme,
    required this.addType,
    required this.isAddChange,
    required this.controller,
  });

  @override
  State<_AddressWithActions> createState() => _AddressWithActionsState();
}

class _AddressWithActionsState extends State<_AddressWithActions>
    with SingleTickerProviderStateMixin {
  bool _showActions = false;
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleActions() {
    setState(() {
      _showActions = !_showActions;
    });

    if (_showActions) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            // Add gradient background for selected address
            gradient: widget.isSelected
                ?  LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: Theme.of(context).brightness==Brightness.light? [
                      ColorConstantsThemeT4.primaryColor.withOpacity(0.5),
                      ColorConstantsThemeT4.secondary.withOpacity(0.5),
                    ]:[
                      ColorConstantsdarkThemeT4.primaryColor,
                      ColorConstantsdarkThemeT4.secondary,
                    ],
                  )
                : null,
          ),
          padding: EdgeInsets.all(16.r),
          child: Row(
            children: [
              // Address content
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (widget.isAddChange) {
                      widget.controller.handleAddChange(
                        address: widget.address,
                        context: context,
                      );
                    } else {
                      if (!widget.address.isDefault) {
                        showNewDefaultAddress(context, widget.address);
                      }
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${widget.addType != null ? '${widget.addType}\t' : ''}${widget.address.isDefault ? "\t(Default Address)" : ""}",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                height: 1.05.h,
                                color: widget.isLightTheme
                                    ? ColorConstantsThemeT4.primaryColorBottom
                                    : ColorConstantsdarkThemeT4
                                        .primaryColorBottom,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.r,
                                letterSpacing: 0.5.r,
                              ),
                        ),

                        SizedBox(height: 8.h),

                        Text(
                          "${widget.address.houseNo}\t,${widget.address.address1},${widget.address.address2},\t${widget.address.city},\t${widget.address.state},\t${widget.address.country}.",
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  height: 1.05.h,
                                  letterSpacing: 0.32.r,
                                  fontSize: 12.sp,
                                  color: widget.isLightTheme
                                      ? ColorConstantsTheme.textColor
                                      : ColorConstantsdarkThemeT2.textColor,
                                  fontWeight: FontWeight.w400),
                        ),

                        SizedBox(height: 4.h),

                        // Pincode
                        Text(
                          'Pincode: ${widget.address.zipCode}',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w400,
                            color: widget.isLightTheme
                                ? ColorConstantsTheme.subtextColor
                                : ColorConstantsdarkThemeT2.subtextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Toggle button (chevron left/right)
              GestureDetector(
                onTap: _toggleActions,
                child: Container(
                  padding: EdgeInsets.all(8.r),
                  child: AnimatedRotation(
                    duration: const Duration(milliseconds: 300),
                    turns: _showActions ? 0.5 : 0.0, // 180 degrees rotation
                    child: Icon(
                      Icons.chevron_left,
                      color: Colors.grey.shade600,
                      size: 24.r,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Close button when actions are shown (positioned in the middle)
        if (_showActions)
          Positioned(
            top: 0,
            bottom: 0,
            right: 80.r, // Position it between address and action buttons
            child: AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: Center(
                    child: GestureDetector(
                      onTap: _toggleActions,
                      child: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.chevron_right,
                          color: Colors.grey.shade600,
                          size: 20.r,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

        // Replace the action buttons section (inside the Positioned widget) with this code:

        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          child: AnimatedBuilder(
            animation: _slideAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(
                  (1 - _slideAnimation.value) * 100,
                  0,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(2, 2),
                        ),
                      ],
                    ),
                    child: IntrinsicHeight(
                      // This ensures equal height distribution
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _toggleActions();
                                Get.to(() => SaveAddressPage(
                                    address: widget.address,
                                    pageContext: widget.pageContext));
                              },
                              child: Container(
                                width: 60.r,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    end: Alignment(-0.999, -0.017),
                                    begin: Alignment(0.999, 0.017),
                                    stops: [0.2224, 0.9977],
                                    colors:Theme.of(context).brightness==Brightness.light? [
                                      ColorConstantsThemeT4.primaryColor,
                      ColorConstantsThemeT4.secondary,
                                    ]:[
                                      ColorConstantsdarkThemeT4.primaryColor,
                      ColorConstantsdarkThemeT4.secondary,
                                    ],
                                  ),
                                ),
                                child: Center(
                                  // Center the icon
                                  child: SvgPicture.asset(
                                    "lib/assets/icons/gold/edit.svg",
                                    width: 20,
                                    height: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Delete button
                          Expanded(
                            // This makes both buttons take equal space
                            child: GestureDetector(
                              onTap: () {
                                _toggleActions();
                                if (widget.address.isDefault) {
                                  overlaySnackBar(
                                      message:
                                          "Unable to delete default address. Set another address as default to delete this one.",
                                      error: true);
                                  return;
                                }
                                showNewDeleteAddress(context, widget.address);
                              },
                              child: Container(
                                width: 60.r,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                ),
                                child: Center(
                                  child: SvgPicture.asset(
                                    "lib/assets/icons/gold/delete_forever.svg",
                                    width: 20,
                                    height: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
