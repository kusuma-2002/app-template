/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The AddressWidget displays a user's address with details such as address type, phone number, and more.
///It allows for selecting the address as the default, editing, or deleting it using the Radio button, Edit and Delete icons.

/// Modifications:

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/professional/widgets/modal_sheets.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/address_model.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../pages/save_address_page.dart';

class AddressWidget extends StatefulWidget {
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
  State<AddressWidget> createState() => _AddressWidgetState();
}

class _AddressWidgetState extends State<AddressWidget> {
  @override
  Widget build(BuildContext context) {
    final AddressController controller = Get.find();
    final bool isLightTheme = Theme.of(context).brightness == Brightness.light;
    final addType = controller.addressTypes
        .firstWhereOrNull((add) => add.lookupID == widget.address.addressType)
        ?.lookupCode;

    return GestureDetector(
      onTap: () {
        if (widget.isAddChange) {
          controller.handleAddChange(address: widget.address, context: context);
          // Get.back();
        } else {
          if (!widget.address.isDefault) {
            showActionConfirmation(
              // context: context,
              onTap: () => overlayLoading(controller.changeDefaultAdd(
                  address: widget.address,
                  onError: (msg) =>
                      overlaySnackBar(message: msg, error: true))),
              mainTitle: "Do you want to set this address as Default?",
            );

            // );
          }
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        margin: EdgeInsets.symmetric(horizontal: 10.w),
        child: IntrinsicHeight(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GetBuilder<CartController>(
                    id: 'selected-add',
                    builder: (cartController) {
                      if (!Get.isRegistered<CartController>()) {
                        Get.put(CartController());
                      }

                      AddressModel? currentSelected;

                      if (widget.isAddChange) {
                        final changedAddressId =
                            cartController.changedAddress?.addressID;
                        if (changedAddressId != null) {
                          currentSelected = controller.getAddressList
                              .firstWhereOrNull(
                                  (addr) => addr.addressID == changedAddressId);
                        }

                        currentSelected ??= controller.getAddressList
                            .firstWhereOrNull((addr) => addr.isDefault);
                      } else {
                        currentSelected =
                            widget.address.isDefault ? widget.address : null;
                      }

                      print('Value: ${widget.address.addressID}, '
                          'GroupValue: ${currentSelected?.addressID}, '
                          'IsEqualById: ${widget.address.addressID == currentSelected?.addressID}');

                      return Transform.scale(
                        scale: 1.1.r,
                        child: Radio<AddressModel>(
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          activeColor: isLightTheme
                              ? ColorConstantsThemeT2.primaryColor
                              : Colors.white,
                          value: widget.address,
                          groupValue: currentSelected,
                          onChanged: (AddressModel? newValue) {
                            if (widget.isAddChange) {
                              final freshValue = controller.getAddressList
                                  .firstWhereOrNull((addr) =>
                                      addr.addressID == newValue?.addressID);

                              cartController.changedAddress = freshValue;
                              cartController.selectedAddress = freshValue;
                              cartController.update(['selected-add']);
                            } else {
                              if (!widget.address.isDefault) {
                                showNewDefaultAddress(
                                    // context,
                                    // widget.pageContext,
                                    widget.address);
                              }
                            }
                          },
                        ),
                      );
                    },
                  ),
                  SizedBox(width: 4.r),
                  Text(
                    "${addType != null ? '$addType\t' : ''}${widget.address.isDefault ? "\t(Default Address)" : ""}",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.05.r,
                          color: isLightTheme
                              ? ColorConstantsThemeT2.textColor
                              : ColorConstantsdarkThemeT2.textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.r,
                          letterSpacing: 0.5.r,
                        ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(top: 6.r, left: 7.r),
                child: Text(
                    "${widget.address.houseNo}\t,${widget.address.address1},${widget.address.address2},\t${widget.address.city},\t${widget.address.state},\t${widget.address.country}.",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.05.r,
                        letterSpacing: 0.32.r,
                        fontSize: 12.r,
                        color: isLightTheme
                            ? ColorConstantsThemeT2.textColor
                            : ColorConstantsdarkThemeT2.textColor,
                        fontWeight: FontWeight.w400)),
              ),
              Padding(
                padding: EdgeInsets.only(top: 5.r, left: 7.r),
                child: Text(
                  'Pincode:${widget.address.zipCode}',
                  style: TextStyle(
                    fontSize: 10.r,
                    fontWeight: FontWeight.w400,
                    color: isLightTheme
                        ? ColorConstantsThemeT2.subtextColor
                        : ColorConstantsdarkThemeT2.subtextColor,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                      child: SizedBox(
                    width: 10.r,
                  )),
                  GestureDetector(
                      onTap: () {
                        if (widget.isAddChange == true) {
                          Get.to(() => SaveAddressPage(
                                address: widget.address,
                                pageContext: context,
                                // edit: true,
                                // isbuy: true,
                              ));
                        } else {
                          Get.to(() => SaveAddressPage(
                                address: widget.address,
                                pageContext: context,
                                // edit: true,
                              ));
                        }
                      },
                      child: SvgPicture.asset(
                        "lib/assets/icons/professional/edit.svg",
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.subtextColor
                            : Colors.white,
                        width: 18.r,
                      )),
                  SizedBox(width: 25.r),
                  GestureDetector(
                      onTap: () {
                        if (widget.address.isDefault) {
                          overlaySnackBar(
                              message:
                                  "Unable to delete default address. set another address as default to delete this one.",
                              error: true);
                          return;
                        }

                        showDeleteAddress(
                            address: widget.address,
                            // context: context,
                            // context: widget.pageContext,
                            onTap: () => overlayLoading(
                                controller.removeWarehouse(
                                    address: widget.address,
                                    pageContext: widget.pageContext,
                                    onSuccess: () => overlaySnackBar(
                                        message:
                                            "Address deleted successfully"),
                                    onError: (msg) => overlaySnackBar(
                                        message: msg, error: true))),
                            title: "address");
                      },
                      child: SvgPicture.asset(
                        "lib/assets/icons/professional/address del.svg",
                        width: 18.r,
                      )),
                ],
              ),
              SizedBox(
                height: 10.r,
              ),
              if (!(widget.index == controller.getAddressList.length - 1))
                Divider(
                    color: isLightTheme
                        ? ColorConstantsThemeT2.textColor.withOpacity(0.1)
                        : ColorConstantsdarkThemeT2.textColor)
            ],
          ),
        ),
      ),
    );
  }

  void showNewDefaultAddress(AddressModel address) {
    final AddressController controller = Get.find();
    showDialog(
      context: Get.context!,
      // context: widget.pageContext,

      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT2.backgroundBoxColor
              : ColorConstantsdarkThemeT2.backgroundBoxColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          contentPadding: EdgeInsets.all(20.r),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Do you want to set this address as Default?",
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      height: 1.5,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.textColor
                          : ColorConstantsdarkThemeT2.textColor,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(height: 30.r),
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly, // Added proper alignment
                children: [
                  Expanded(
                    // Wrapped in Expanded for proper spacing
                    child: customElevatedButton(
                      text: "Yes",
                      isSmall: true,
                      textColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT2.backgroundBoxColor
                              : ColorConstantsdarkThemeT2.backgroundBoxColor,
                      onTap: () {
                        Get.back();
                        overlayLoading(controller.changeDefaultAdd(
                            address: address,
                            onError: (msg) =>
                                overlaySnackBar(message: msg, error: true)));
                      },
                      backColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT2.primaryColor
                              : ColorConstantsdarkThemeT2.primaryColor,
                      isRounded: false,
                      isTextBold: true,
                    ),
                  ),
                  SizedBox(
                      width: 15
                          .r), // Changed from height to width for horizontal spacing
                  Expanded(
                    // Wrapped in Expanded for proper spacing
                    child: customOutlineButton(
                      text: "No",
                      isRounded: false,
                      isSmall:
                          true, // Changed to true to match the "Yes" button
                      onTap: () => Get.back(),
                      outlineColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT2.primaryColor
                              : ColorConstantsdarkThemeT2.primaryColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.r),
            ],
          ),
        );
      },
    );
  }
}
