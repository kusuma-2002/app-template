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
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    // height: 1.05.r,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT2.textColor
                                        : ColorConstantsdarkThemeT2.textColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.r,
                                    letterSpacing: 0.5.r,
                                  ),
                        ),
                      ),
                    ),
                    SizedBox(height: 6.r),
                    Semantics(
                      enabled: true,
                      child: Text(
                          "${address.houseNo},${address.address1},${address.address2},${address.city}",
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  height: 1.05.r,
                                  letterSpacing: 0.32.r,
                                  fontSize: 12.r,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.textColor
                                      : ColorConstantsdarkThemeT2.textColor,
                                  fontWeight: FontWeight.w400)),
                    ),
                    Semantics(
                      enabled: true,
                      child: Text("${address.state}\t${address.country}",
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  height: 1.05.r,
                                  letterSpacing: 0.32.r,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.textColor
                                      : ColorConstantsdarkThemeT2.textColor,
                                  fontSize: 12.r)),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Pincode: ${address.zipCode}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontFamily: "Plus Jakata Regular",
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.subtextColor
                            : ColorConstantsdarkThemeT2.subtextColor,
                      ),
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
                                    fontSize: 12.r,
                                    letterSpacing: 0.32.r,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT2.textColor
                                        : ColorConstantsdarkThemeT2.textColor)),
                      ),
                  ],
                )),
                SizedBox(width: 4.r),
                const SizedBox(width: 8),
              ],
            ),
          );
        });
  }
}
