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
    // Calculate in-stock total price locally
    // double getInStockTotal() {
    //   if (isBuyNow) {
    //     return controller.buyNowActualPrice;
    //   } else {
    //     double total = 0.0;
    //     final productController = Get.find<ProductController>();

    //     for (var product in controller.getCartProduct) {
    //       try {
    //         final productModel = productController.getProductList
    //             .firstWhere((e) => e.productID == product.productID);

    //         if (productModel.stock > 0) {
    //           final quantity =
    //               controller.getCartItemsMap[product.prices[0].priceID] ?? 0;
    //           total += product.prices[0].price * quantity;
    //         }
    //       } catch (e) {
    //         // Product not found, skip
    //         continue;
    //       }
    //     }

    //     return total;
    //   }
    // }

    Widget customText(
        {required String name, required String amount, bool isBold = false}) {
      final textTheme = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          fontSize: !isBold ? 14.r : 22.r,
          color: isBold
              ? Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor
              : Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.textColor
                  : ColorConstantsdarkTheme.textColor,
          height: 1.1.r,
          letterSpacing: isBold ? 0.4.r : 0.3.r);
      return Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 4,
        ),
        child: Semantics(
          enabled: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name,
                  style: textTheme!.copyWith(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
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
                  : controller.actualPrice)
              //  getIndRupee(controller.getInStockTotalPrice(
              //     forShipping: isBuyNow, isBuyNow: isBuyNow))
              ),
               if(controller.shippingCost.value > 0)
          customText(
              name: "Shipping",
              amount: getIndRupee(controller.shippingCost.value)),
          SizedBox(height: 4.r),
        ],
      ),
    );
  }
}
