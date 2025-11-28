import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/order_preview_model.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import 'orders_details_screen.dart';

class OrderListItem extends StatelessWidget {
  final OrderPreviewModel order;

  const OrderListItem({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    OrderController controller = Get.find();

    Future<void> orderDetails() async {
      final orderDetails = await controller.getOrderInfo(
          orderId: order.orderID,
          onError: (msg) => overlaySnackBar(message: msg, error: true));

      if (orderDetails != null) {
        Get.to(() => OrderDetailsScreen(
              orderStatusCode: order.orderStatus,
              order: orderDetails, orderID: order.orderID,
              orderType: order.orderStatusGroup,
              // orderPreviewModel: order,
            ));
      }
    }

    return Padding(
      padding: EdgeInsets.only(top: 10.h, left: 35.w, right: 10.w),
      child: GestureDetector(
        onTap: () => overlayLoading(orderDetails()),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15.r),
                    child: order.imageName.isNotEmpty
                        ? Image.network(
                            order.imageName,
                            fit: BoxFit.cover,
                            width: 70.w,
                            height: 70.h,
                          )
                        : const SizedBox(),
                  ),
                  SizedBox(
                    width: 12.w,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          softWrap: true,
                          '${order.orderStatusDescription} on ${DateFormat("MMM d, y").format(DateTime.parse(order.orderDate))}',
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontWeight: FontWeight.w700,
                            fontSize: 13.r,
                            color: controller.getStatusColor(
                                order.orderStatusGroup, Get.theme),
                          ),
                        ),
                        SizedBox(
                          height: 4.r,
                        ),
                        Text(
                          softWrap: true,
                          "Order#: ${order.orderNo}",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 12.r,
                          ),
                        ),
                        SizedBox(
                          height: 4.r,
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 9.w),
                          child: Text(
                            order.productDescription,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            softWrap: true,
                            style: TextStyle(
                              fontFamily: "Lato",
                              fontSize: 13.r,
                              // fontWeight: FontWeight.bold,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.subtextColor
                                  : ColorConstantsdarkThemeT3.textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Divider(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.subtextColor.withOpacity(0.1)
                  : ColorConstantsdarkThemeT3.subtextColor.withOpacity(0.3),
            )
          ],
        ),
      ),
    );
  }
}
