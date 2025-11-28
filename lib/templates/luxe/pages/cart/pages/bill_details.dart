import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../utils/mini_func.dart';

class BillDetails extends GetView<CartController> {
  final bool isBuyNow;
  const BillDetails({super.key, required this.isBuyNow});

  // In BillDetails class:
  @override
  Widget build(BuildContext context) {
    Widget customText(
        {required String name, required String amount, bool isBold = false}) {
      final textTheme = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          fontSize: !isBold ? 14.r : 22.r,
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.textColor
              : ColorConstantsdarkThemeT3.textColor,
          height: 1.1.h,
          letterSpacing: isBold ? 0.4.r : 0.3.r);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
        child: Semantics(
          enabled: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: textTheme!.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.textColor
                      : ColorConstantsdarkThemeT3.textColor,
                  fontFamily: "Lato",
                ),
              ),
              Text(amount,
                  style: textTheme.copyWith(
                      fontFamily: "Lato",
                      fontSize: isBold ? 28.r : 14.r,
                      fontWeight: isBold ? FontWeight.w900 : FontWeight.w500)),
            ],
          ),
        ),
      );
    }

     final MainPageController mainPageController = Get.find();
    return Obx(
      () => Column(
        children: [
           if(controller.shippingCost.value > 0)
          customText(
              name: "Total",
              amount: getIndRupee(isBuyNow
                  ? controller.buyNowActualPrice
                  : controller.actualPrice)),
        if(mainPageController.isDeliveryAvailable)
         if(controller.shippingCost.value > 0)
          customText(
              name: "Shipping",
              amount: getIndRupee(controller.shippingCost.value)),
          SizedBox(height: 4.h),
          // Remove divider and Grand Total text since we're displaying it separately
          // in the OrderStepperWidget
        ],
      ),
    );
  }
}
