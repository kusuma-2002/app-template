import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/widgets/modal_sheets.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/address_model.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../pages/save_address_page.dart';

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

    return GestureDetector(
      onTap: () {
        if (isAddChange) {
          controller.handleAddChange(address: address, context: context);
        } else {
          // if (!address.isDefault) {
          //   showActionConfirmation(
          //     onTap: () => overlayLoading(controller.changeDefaultAdd(
          //         address: address,
          //         onError: (msg) =>
          //             overlaySnackBar(message: msg, error: true))),
          //     mainTitle: "Do you want to set this address as Default?",
          //   );
          // }
        }
      },
      child: Container(
        padding: EdgeInsets.all(10.r),
        margin: EdgeInsets.symmetric(horizontal: 12.r),
        child: IntrinsicHeight(
          child: Container(
            // margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300, width: 1),
              borderRadius: BorderRadius.circular(8.r),
            ),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GetBuilder<CartController>(
                        id: 'changed-add',
                        builder: (cartController) {
                          return Radio(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              activeColor: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white
                                  : ColorConstantsTheme.primaryColor,
                              value: true,
                              groupValue: isAddChange
                                  ? cartController.changedAddress!.addressID ==
                                      address.addressID
                                  : address.isDefault
                                      ? true
                                      : false,
                              onChanged: (_) {
                                if (isAddChange) {
                                  controller.handleAddChange(
                                      address: address, context: context);
                                } else {
                                  if (!address.isDefault) {
                                    showNewDefaultAddress(context, address);
                                    // showActionConfirmation(
                                    //   onTap: () => overlayLoading(
                                    //       controller.changeDefaultAdd(
                                    //           address: address,
                                    //           onError: (msg) => overlaySnackBar(
                                    //               message: msg, error: true))),
                                    //   mainTitle:
                                    //       "Do you want to set this address as Default?",
                                    // );
                                  }
                                }
                              });
                        }),
                    SizedBox(
                      width: 4.r,
                    ),
                    Text(
                      "${addType != null ? '$addType\t' : ''}${address.isDefault ? "\t(Default Address)" : ""}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.05.h,
                            color: isLightTheme
                                ? ColorConstantsTheme.textColor
                                : ColorConstantsdarkTheme.textColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.r,
                            letterSpacing: 0.5.r,
                          ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(top: 6.h, left: 7.w),
                  child: Text(
                      "${address.houseNo}\t,${address.address1},${address.address2},\t${address.city},\t${address.state},\t${address.country}.",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.05.h,
                          letterSpacing: 0.32.r,
                          fontSize: 12.sp,
                          color: isLightTheme
                              ? ColorConstantsTheme.textColor
                              : ColorConstantsdarkThemeT2.textColor,
                          fontWeight: FontWeight.w400)),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 5.r, left: 7.r),
                  child: Text(
                    'Pincode:${address.zipCode}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: isLightTheme
                          ? ColorConstantsTheme.subtextColor
                          : ColorConstantsdarkThemeT2.subtextColor,
                    ),
                  ),
                ),
                //  Padding(
                //   padding: EdgeInsets.only(top: 5.r, left: 7.r),
                //   child: Text(
                //     'Alternate Phone Number:${address.alternateNo}',
                //     style: TextStyle(
                //       fontSize: 10.sp,
                //       fontWeight: FontWeight.w400,
                //       color: isLightTheme
                //           ? ColorConstantsTheme.subtextColor
                //           : ColorConstantsdarkThemeT2.subtextColor,
                //     ),
                //   ),
                // ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // IconButton(
                    //   icon: SvgPicture.asset("lib/assets/icons/modern/edit-2.svg"),
                    //   onPressed: () => _editAddress(address)
                    //       GestureDetector(
                    //   onTap: () => Get.to(() => SaveAddressPage(
                    //       address: address, pageContext: context)),
                    //   child: Semantics(
                    //       enabled: true,
                    //       focusable: true,
                    //       identifier: "btn_edit_address",
                    //       button: true,
                    //       excludeSemantics: true,
                    //       child: SvgPicture.asset("lib/assets/icons/Edit.svg",
                    //           width: 20.r,
                    //           color: ColorConstants.primaryColor))),
                    // ),
                    GestureDetector(
                        onTap: () => Get.to(() => SaveAddressPage(
                            address: address, pageContext: context)),
                        child: Semantics(
                            enabled: true,
                            focusable: true,
                            identifier: "btn_edit_address",
                            button: true,
                            excludeSemantics: true,
                            child: SvgPicture.asset(
                              "lib/assets/icons/Edit.svg",
                              width: 24.w,
                              height: 24.h,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.textColor,
                            ))),
                    IconButton(
                      icon: SvgPicture.asset(
                        "lib/assets/icons/modern/trash.svg",
                        width: 24.w,
                        height: 24.h,
                      ),
                      onPressed: () {
                        if (address.isDefault) {
                          overlaySnackBar(
                              message:
                                  "Unable to delete default address. Set another address as default to delete this one.",
                              error: true);
                          return;
                        }
                        showNewDeleteAddress(context, address);
                      },
                    ),
                  ],
                ),
                SizedBox(
                  height: 10.r,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
