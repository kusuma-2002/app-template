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
    // ==> todo changed bill details
    // return FutureBuilder(
    //   future: isBuyNow ? Future.value() : controller.loadStockInfo(),
    //   builder: (context, snapshot) {
    //     if (snapshot.connectionState == ConnectionState.waiting && !isBuyNow) {
    //       return Center(child: CircularProgressIndicator(color: ColorConstantsTheme.primaryColor));
    //     }

    //     return Obx(() {
    //       if (isBuyNow) {
    //         return Column(
    //           children: [
    //             _buildBillRow(
    //               context,
    //               "Total",
    //               getIndRupee(controller.buyNowActualPrice),
    //             ),
    //             _buildBillRow(
    //               context,
    //               "Shipping",
    //               getIndRupee(controller.shippingCost.value),
    //             ),
    //           ],
    //         );
    //       }

    //       // Use the controller method for consistency
    //       // final subtotal = controller.getInStockTotalWithShipping(isBuyNow: false, includeShipping: false);
    //       final shipping = controller.shippingCost.value;

    //       return Column(
    //         children: [
    //           _buildBillRow(
    //             context,
    //             "Total",
    //             getIndRupee(subtotal),
    //           ),
    //           _buildBillRow(
    //             context,
    //             "Shipping",
    //             getIndRupee(shipping),
    //           ),
    //         ],
    //       );
    //     });
    //   },
    // );
    return Obx(
      () {
      
        return Column(
          children: [
             if(controller.shippingCost.value > 0)
            _buildBillRow(
                context,
                "Total",
                getIndRupee(isBuyNow
                    ? controller.buyNowActualPrice
                    : controller.actualPrice)),
                     if(controller.shippingCost.value > 0)
            _buildBillRow(context, "Shipping",
                getIndRupee(controller.shippingCost.value)),
            SizedBox(height: 4.h),
            // Remove divider and Grand Total text since we're displaying it separately
            // in the OrderStepperWidget
          ],
        );
      },
    );
  }

  Widget _buildBillRow(BuildContext context, String label, String amount,
      {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: isTotal ? 16.r : 14.r,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor,
                ),
          ),
          Text(
            amount,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: isTotal ? 18.r : 14.r,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                  color: isTotal
                      ? Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.primaryColor
                          : ColorConstantsdarkThemeT2.primaryColor
                      : Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.textColor
                          : ColorConstantsdarkThemeT2.textColor,
                ),
          ),
        ],
      ),
    );
  }
}
