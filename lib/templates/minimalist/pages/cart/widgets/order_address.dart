/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The OrderAddress widget displays the selected address for the order, including details like house number, city, state, country, and phone number.
///  It also shows if the address is marked as default.
///  A radio button is used to indicate the selected address, and it uses GetBuilder to update when the selected address changes.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../utils/custom_logger.dart';

class OrderAddress extends StatelessWidget {
  const OrderAddress({super.key});

  @override
  Widget build(BuildContext context) {
    final AddressController addressController = Get.find();
    final CartController cartController = Get.find();

    return GetBuilder<CartController>(
        id: 'selected-add',
        builder: (controller) {
          CustomLogger.info(">>>>>> selected address <<<<<");
          CustomLogger.debug(controller.selectedAddress!.toJson());
          // CustomLogger.info(">>>>>> selected address <<<<<");

          final address = controller.selectedAddress!;
          final addType = addressController.addressTypes
              .firstWhereOrNull((add) =>
                  add.lookupID == cartController.selectedAddress!.addressType)
              ?.lookupCode;
          return Container(
            padding: EdgeInsets.all(10.r),
            margin: EdgeInsets.symmetric(vertical: 14.r, horizontal: 5.r),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                      spreadRadius: 2, blurRadius: 4.r, color: Colors.black12)
                ]),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    selected: true,
                    identifier: "btn_radio",
                    child: Radio(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        activeColor: ColorConstants.isDark
                            ? Colors.white
                            : ColorConstants.primaryTextColor,
                        value: true,
                        groupValue: true,
                        onChanged: (_) {}),
                  ),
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
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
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
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    height: 1.05.r,
                                    letterSpacing: 0.32.r,
                                    fontSize: 11.r,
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
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    height: 1.05.r,
                                    letterSpacing: 0.32.r,
                                    color: ColorConstants.textNeutral,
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
                                      // Colors.black
                                      )),
                        ),
                    ],
                  )),
                  SizedBox(width: 4.r),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          );
        });
  }
}
