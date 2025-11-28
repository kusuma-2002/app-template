/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The BillDetails widget displays the total price, shipping cost, and grand total.
///  It uses custom text styling and formatting for each detail, with the option to highlight the grand total in bold.
/// The prices are dynamically updated using the Obx widget, reflecting either the regular price or the "buy now" price.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../utils/mini_func.dart';

class BillDetails extends GetView<CartController> {
  final bool isBuyNow;
  const BillDetails({super.key, required this.isBuyNow});

  @override
  Widget build(BuildContext context) {
    Widget customText(
        {required String name, required String amount, bool isBold = false}) {
      final textTheme = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          fontSize: !isBold ? 14.r : 22.r,
          color:
              isBold ? ColorConstants.priceColor : ColorConstants.bigTextColor,
          // Colors.black,
          height: 1.1.r,
          letterSpacing: isBold ? 0.4.r : 0.3.r);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
        child: Semantics(
          enabled: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name,
                  style: textTheme!.copyWith(color: ColorConstants.bigTextColor
                      // color: Colors.black
                      )),
              Text(amount,
                  style: textTheme.copyWith(
                      fontSize: isBold ? 28.r : 14.r,
                      fontWeight: isBold ? FontWeight.w900 : FontWeight.w500)),
            ],
          ),
        ),
      );
    }

    return Obx(
      () => Column(
        children: [
           if(controller.shippingCost.value > 0)
          customText(
              name: "Total",
              amount: getIndRupee(isBuyNow
                  ? controller.buyNowActualPrice
                  : controller.actualPrice)),
          if (controller.shippingCost.value > 0)
            customText(
                name: "Shipping",
                amount: getIndRupee(controller.shippingCost.value)),
          SizedBox(height: 4.r),
          //  Row(
          //   crossAxisAlignment: CrossAxisAlignment.center,
          //    children: [
          //     SizedBox(width: 10.r,),
          //     SvgPicture.asset("lib/assets/icons/About.svg" , width: 12.r, height: 12.r, color: ColorConstants.redColor),
          //      Text("\tShipping charges might change by the delivery partner" ,style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ColorConstants.redColor , fontSize: 10.r),),
          //    ],
          //  ),
           if(controller.shippingCost.value > 0)
          Divider(
            color: Colors.grey.shade400,
            endIndent: 20,
            indent: 20,
          ),
          customText(
              name: "Grand Total",
              amount: getIndRupee(
                  isBuyNow ? controller.buyNowTotal : controller.totalPrice),
              isBold: true),
        ],
      ),
    );
  }
}
