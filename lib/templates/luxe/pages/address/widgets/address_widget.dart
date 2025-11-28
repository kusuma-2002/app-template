import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/address_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/modal_sheets.dart';
import '../pages/save_address_page.dart';

class AddressWidget extends GetView<AddressController> {
  final AddressModel address;
  final bool isAddChange;
  final BuildContext pageContext;
  final int index;

  const AddressWidget({
    super.key,
    required this.address,
    required this.pageContext,
    this.isAddChange = false,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        final bool isLightTheme =
            Theme.of(context).brightness == Brightness.light;

        final addType = controller.addressTypes
            .firstWhereOrNull((add) => add.lookupID == address.addressType)
            ?.lookupCode;

        return GestureDetector(
          onTap: () {
            if (isAddChange) {
              controller.handleAddChange(address: address, context: context);
            } else if (!address.isDefault) {
              showActionConfirmation(
                onTap: () => overlayLoading(
                  controller.changeDefaultAdd(
                    address: address,
                    onError: (msg) =>
                        overlaySnackBar(message: msg, error: true),
                  ),
                ),
                mainTitle: "Do you want to set this address as Default?",
              );
            }
          },
          child: Padding(
            padding: EdgeInsets.only(left: 10.w, right: 10.w),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: address.isDefault
                      ? (isLightTheme
                          ? ColorConstantsThemeT3.primaryColor
                          : ColorConstantsdarkThemeT3.primaryColor)
                      : Colors.transparent,
                  width: 1.5,
                ),
                color: address.isDefault
                    ? (isLightTheme
                        ? ColorConstantsThemeT3.primaryColor.withOpacity(0.05)
                        : ColorConstantsdarkThemeT3.backgroundBoxColor)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10.r),
              ),
              padding: EdgeInsets.all(10.r),
              margin: EdgeInsets.symmetric(horizontal: 12.w),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GetBuilder<CartController>(
                      id: 'selected-add',
                      builder: (cartController) {
                        AddressModel? currentSelected;

                        if (isAddChange) {
                          final changedAddressId =
                              cartController.changedAddress?.addressID;
                          if (changedAddressId != null) {
                            currentSelected = controller.getAddressList
                                .firstWhereOrNull((addr) =>
                                    addr.addressID == changedAddressId);
                          }

                          currentSelected ??= controller.getAddressList
                              .firstWhereOrNull((addr) => addr.isDefault);
                        } else {
                          currentSelected = address.isDefault ? address : null;
                        }

                        return Row(
                          children: [
                            Transform.scale(
                              scale: 1.1.r,
                              child: Radio<AddressModel>(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                activeColor: isLightTheme
                                    ? ColorConstantsThemeT3.primaryColor
                                    : ColorConstantsdarkThemeT3.primaryColor,
                                value: address,
                                groupValue: currentSelected,
                                //  isAddChange
                                //     ? cartController.changedAddress
                                //     : (address.isDefault ? address : null),
                                onChanged: (newValue) {
                                  if (isAddChange) {
                                    final freshValue = controller.getAddressList
                                        .firstWhereOrNull((addr) =>
                                            addr.addressID ==
                                            newValue?.addressID);

                                    cartController.changedAddress = freshValue;
                                    cartController.selectedAddress = freshValue;
                                    cartController.update(['selected-add']);
                                    // cartController.changedAddress = newValue;
                                    // cartController.update(['selected-add']);
                                  } else {
                                    if (!address.isDefault) {
                                      showActionConfirmation(
                                        onTap: () => overlayLoading(
                                          controller.changeDefaultAdd(
                                            address: address,
                                            onError: (msg) => overlaySnackBar(
                                              message: msg,
                                              error: true,
                                            ),
                                          ),
                                        ),
                                        mainTitle:
                                            "Do you want to set this address as Default?",
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                                onTap: () => Get.to(
                                      () => SaveAddressPage(
                                        address: address,
                                        pageContext: context,
                                      ),
                                    ),
                                child: Text(
                                  "Edit",
                                  style: TextStyle(
                                    fontFamily: "Lato",
                                    fontSize: 13.r,
                                    fontWeight: FontWeight.w700,
                                    color: isLightTheme
                                        ? ColorConstantsThemeT3.deleteIconColor
                                        : ColorConstantsdarkThemeT3
                                            .deleteIconColor,
                                  ),
                                )),
                            SizedBox(width: 25.w),
                            GestureDetector(
                                onTap: () {
                                  if (address.isDefault) {
                                    overlaySnackBar(
                                      message:
                                          "Unable to delete default address. Set another address as default to delete this one.",
                                      error: true,
                                    );
                                    return;
                                  }

                                  showActionConfirmation(
                                    onTap: () => pageLoading(
                                      context,
                                      controller.removeWarehouse(
                                        address: address,
                                        pageContext: pageContext,
                                        onError: (msg) => overlaySnackBar(
                                            message: msg, error: true),
                                      ),
                                    ),
                                    title: "address",
                                  );
                                },
                                child: Text(
                                  "Delete",
                                  style: TextStyle(
                                    fontFamily: "Lato",
                                    fontSize: 13.r,
                                    fontWeight: FontWeight.w700,
                                    color: isLightTheme
                                        ? ColorConstantsThemeT3.deleteIconColor
                                        : ColorConstantsdarkThemeT3
                                            .deleteIconColor,
                                  ),
                                )),
                          ],
                        );
                      },
                    ),
                    Padding(
                      padding:
                          EdgeInsets.only(left: 7.w, top: 7.h, bottom: 2.h),
                      child: Text(
                        "${addType != null ? '$addType\t' : ''}${address.isDefault ? "\t(Default Address)" : ""}",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.05,
                              color: address.isDefault
                                  ? isLightTheme
                                      ? ColorConstantsThemeT3.primaryColor
                                      : ColorConstantsdarkThemeT3.primaryColor
                                  : isLightTheme
                                      ? ColorConstantsThemeT3.textColor
                                      : ColorConstantsdarkThemeT3.textColor,
                              fontWeight: FontWeight.w900,
                              fontFamily: "Lato",
                              fontSize: 13.r,
                              letterSpacing: 0.5.r,
                            ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 6.h, left: 7.w),
                      child: Text(
                        "${address.houseNo}, ${address.address1}, ${address.address2}, ${address.city}, ${address.state}, ${address.country}.",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              height: 1.05,
                              letterSpacing: 0.32.r,
                              fontSize: 14.r,
                              color: isLightTheme
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                              fontFamily: "Lato",
                              fontWeight: FontWeight.w400,
                            ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 5.r, left: 7.r),
                      child: Text(
                        'Pincode: ${address.zipCode}',
                        style: TextStyle(
                          fontFamily: "Lato",
                          fontSize: 14.r,
                          fontWeight: FontWeight.w400,
                          color: isLightTheme
                              ? ColorConstantsThemeT3.subtextColor
                              : ColorConstantsdarkThemeT3.subtextColor,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
