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
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../utils/modal_sheets.dart';
import '../../../../../models/address_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../pages/save_address_page.dart';

class AddressWidget extends GetView<AddressController> {
  final AddressModel address;
  final bool isAddChange;
  final BuildContext pageContext;
  const AddressWidget(
      {super.key,
      required this.address,
      required this.pageContext,
      this.isAddChange = false});

  @override
  Widget build(BuildContext context) {
    final addType = controller.addressTypes
        .firstWhereOrNull((add) => add.lookupID == address.addressType)
        ?.lookupCode;

    return GestureDetector(
      onTap: () {
        if (isAddChange) {
          controller.handleAddChange(address: address, context: context);
        } else {
          if (!address.isDefault) {
            showActionConfirmation(
              onTap: () => overlayLoading(controller.changeDefaultAdd(
                  address: address,
                  onError: (msg) =>
                      overlaySnackBar(message: msg, error: true))),
              mainTitle: "Do you want to set this address as Default?",
            );
          }
        }
      },
      child: Container(
        padding: EdgeInsets.all(10.r),
        margin: EdgeInsets.symmetric(vertical: 14.r, horizontal: 5.r),
        decoration: BoxDecoration(
            // color: Colors.white,

            color: ColorConstants.boxColor,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(spreadRadius: 2, blurRadius: 4.r, color: Colors.black12)
            ]),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GetBuilder<CartController>(
                  id: 'changed-add',
                  builder: (cartController) {
                    return Radio(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        activeColor: ColorConstants.isDark
                            ? Colors.white
                            : ColorConstants.primaryTextColor,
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
                              showActionConfirmation(
                                onTap: () => overlayLoading(
                                    controller.changeDefaultAdd(
                                        address: address,
                                        onError: (msg) => overlaySnackBar(
                                            message: msg, error: true))),
                                mainTitle:
                                    "Do you want to set this address as Default?",
                              );
                            }
                          }
                        });
                  }),
              SizedBox(width: 4.r),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Semantics(
                      enabled: true,
                      child: Text(
                        "${addType != null ? '$addType\t' : ''}${address.isDefault ? "\t(Default Address)" : ""}",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.05.r,
                              color: ColorConstants.primaryTextColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 15.r,
                              letterSpacing: 0.5.r,
                            ),
                      ),
                    ),
                  ),
                  SizedBox(height: 6.r),
                  Semantics(
                    enabled: true,
                    child: Text("${address.houseNo}\t${address.address1}",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            height: 1.05.r,
                            letterSpacing: 0.32.r,
                            fontSize: 11.r,
                            // color: Colors.black,
                            color: ColorConstants.textNeutral,
                            fontWeight: FontWeight.w500)),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 6.r),
                    child: Semantics(
                      enabled: true,
                      child: Text("${address.address2}\t${address.city}",
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  height: 1.05.r,
                                  letterSpacing: 0.32.r,
                                  fontSize: 11.r,
                                  color: ColorConstants.isDark
                                      ? ColorConstants.textColor
                                      : ColorConstants.textNeutral
                                  //  Colors.black
                                  )),
                    ),
                  ),
                  Semantics(
                    enabled: true,
                    child: Text(
                        "${address.zipCode}\t${address.state}\t${address.country}",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            height: 1.05.r,
                            letterSpacing: 0.32.r,
                            color: Colors.black,
                            fontSize: 11.r)),
                  ),
                  if (address.alternateNo.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 6.r),
                      child: Text("Phone : +91 ${address.alternateNo}",
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  height: 1.05.r,
                                  fontSize: 11.r,
                                  letterSpacing: 0.32.r,
                                  color: ColorConstants.isDark
                                      ? ColorConstants.textColor
                                      : ColorConstants.textNeutral
                                  //  Colors.black
                                  )),
                    ),
                ],
              )),
              SizedBox(width: 4.r),
              Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                        onTap: () => Get.to(() => SaveAddressPage(
                            address: address, pageContext: context)),
                        child: Semantics(
                            enabled: true,
                            focusable: true,
                            identifier: "btn_edit_address",
                            button: true,
                            excludeSemantics: true,
                            child: SvgPicture.asset("lib/assets/icons/Edit.svg",
                                width: 20.r,
                                color: ColorConstants.primaryTextColor))),
                    GestureDetector(
                        onTap: () {
                          if (address.isDefault) {
                            overlaySnackBar(
                                message:
                                    "Unable to delete default address. set another address as default to delete this one.",
                                error: true);
                            return;
                          }

                          showActionConfirmation(
                              onTap: () => pageLoading(
                                  context,
                                  controller.removeWarehouse(
                                      address: address,
                                      pageContext: pageContext,
                                      onError: (msg) => overlaySnackBar(
                                          message: msg, error: true))),
                              title: "address");
                        },
                        child: Semantics(
                          enabled: true,
                          focusable: true,
                          identifier: "btn_delete_address",
                          button: true,
                          excludeSemantics: true,
                          child: SvgPicture.asset(
                              "lib/assets/icons/minimalist/Delete.svg",
                              width: 20.r,
                              color: ColorConstants.redColor),
                        )),
                  ]),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
