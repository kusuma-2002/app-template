import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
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
          color: isBold
              ? ColorConstants.greenColor
              : (Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor),
          height: 1.1.r,
          letterSpacing: isBold ? 0.4.r : 0.3.r);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Semantics(
          enabled: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name,
                  style: textTheme!.copyWith(
                    fontFamily: "Montserrat",
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT4.textPrimary
                          : ColorConstantsdarkThemeT4.textPrimary)),
              Text(amount,
                  style: textTheme.copyWith(
                      fontSize: isBold ? 28.r : 14.r,
                      fontFamily: "Montserrat",
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT4.textPrimary
                          : ColorConstantsdarkThemeT4.textPrimary,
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
                   if(controller.shippingCost.value > 0)
          customText(
              name: "Shipping",
              amount: getIndRupee(controller.shippingCost.value)),
          SizedBox(height: 4.r),
          // Remove divider and Grand Total text since we're displaying it separately
          // in the OrderStepperWidget
        ],
      ),
    );
  }
}
