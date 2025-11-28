/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `OrderWidget` displays a summary of an order, including order number, date, time, and amount, with a "view details" button to fetch additional order information.
///  The widget ensures a clear layout of the order details and integrates functions like `pageLoading` to load additional information when tapping the "view details" link.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// import 'package:new_big_boss/templates/base/pages/orders/pages/order_detail_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
// import 'package:new_big_boss/templates/base/widgets/mini_widgets.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/order_controller.dart';
import '../../../../../utils/mini_func.dart';
import '../../../../../models/order_summary.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../pages/order_detail_page.dart';

class OrderWidget extends GetView<OrderController> {
  final OrderSummary order;
  const OrderWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final date =
        DateFormat('dd-MM-yyyy').format(DateTime.parse(order.orderDate));
    final time = DateFormat('hh:mm a').format(DateTime.parse(order.orderDate));

    Future<void> getOrderDetails() async {
      final orderInfo = await controller.getOrderInfo(
          orderId: order.orderID,
          onError: (msg) => overlaySnackBar(message: msg, error: true));
      if (orderInfo == null) return;
      Get.to(() => OrderDetailsPage(
          orderID: orderInfo.orderID,
          orderStatusCode: order.orderStatus,
          order: orderInfo));
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.r, vertical: 12.r),
      padding: EdgeInsets.symmetric(horizontal: 15.r, vertical: 13.r),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          // gradient: ColorConstants.whiteGradient ,
          boxShadow: ColorConstants.boxShadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
              enabled: true,
              identifier: "txt_order_no_${order.orderNo}",
              child: Text("Order No: ${order.orderNo}",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      height: 1.85,
                      fontSize: 14.5.r))),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.r),
            child: Row(
              children: [
                Semantics(
                    enabled: true,
                    identifier: "txt_date_$date",
                    child: Text("Date: $date",
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.black54, fontSize: 13.r))),
                const Spacer(),
                Semantics(
                    enabled: true,
                    identifier: "txt_time_$time",
                    child: Text("Time: $time",
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.black54, fontSize: 13.r))),
              ],
            ),
          ),
          Row(
            children: [
              Semantics(
                identifier: "txt_amt_${order.orderAmount}",
                enabled: true,
                child: Text("₹ ${indValue(order.orderAmount)}",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstants.greenColor,
                        height: 1.8,
                        fontSize: 16.r)),
              ),
              const Spacer(),
              Semantics(
                enabled: true,
                focusable: true,
                button: true,
                identifier: "btn_view_details",
                child: GestureDetector(
                    onTap: () => overlayLoading(getOrderDetails()),
                    child: Text('view details',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: ColorConstants.redColor,
                            decoration: TextDecoration.underline,
                            decorationColor: ColorConstants.redColor,
                            fontSize: 13.2.r))),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
