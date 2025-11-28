import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/order_preview_model.dart';
import '../../../../../constants/enum.dart';
import '../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import 'orders_details_screen.dart';

class OrderListItem extends StatelessWidget {
  final OrderPreviewModel order;

  const OrderListItem({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    OrderController controller = Get.find();

    Color getStatusColor(BuildContext context, OrderTypes status) {
      switch (getOrderStatus(status.toString())) {
        case OrderTypes.Current:
          return const Color.fromARGB(255, 131, 133, 134);
        case OrderTypes.Completed:
          return const Color.fromRGBO(7, 148, 85, 1);
        case OrderTypes.Cancelled:
          return const Color.fromRGBO(217, 45, 32, 1);
        case OrderTypes.Declined:
          return const Color.fromRGBO(255, 152, 0, 1);
        case OrderTypes.Returned:
          return const Color.fromRGBO(156, 39, 176, 1);
        case OrderTypes.Others:
          return Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT2.subtextColor
              : ColorConstantsdarkThemeT2.subtextColor;
        default:
          return Colors.grey; // Fallback color
      }
    }

    Future<void> orderDetails() async {
      final orderDetails = await controller.getOrderInfo(
          orderId: order.orderID,
          onError: (msg) => overlaySnackBar(message: msg, error: true));

      if (orderDetails != null) {
        Get.to(() => OrderDetailsScreen(
              orderStatusCode: order.orderStatus,
              order: orderDetails, orderID: order.orderID,
              // orderPreviewModel: order,
            ));
      }
    }

    return Container(
      color: Color.fromRGBO(115, 115, 115, 0.05),

      margin: EdgeInsets.only(right: 10.r),
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6.0),
      child: GestureDetector(
        onTap: () => overlayLoading(orderDetails()),
        child: Column(
          children: [
            SizedBox(
              height: 98.r,
              // width: double.infinity,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: order.imageName.isNotEmpty
                        ? Image.network(
                            order.imageName,
                            fit: BoxFit.cover,
                            width: 64.w,
                            height: 74.h,
                          )
                        : const SizedBox(),
                  ),
                  SizedBox(
                    width: 12.r,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // order status
                        Text(
                          softWrap: true,
                          '${order.orderStatusDescription} on ${DateFormat("MMM d, y").format(DateTime.parse(order.orderDate))}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.r,
                              color: controller.getStatusColor(order.orderStatusGroup ,Get.theme),
                          ),
                        ),
                        SizedBox(
                          height: 8.r,
                        ),
                        Text(
                          // 'Shirt',
                          order.productDescription,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12.r,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT4.textPrimary
                                  : ColorConstantsdarkThemeT4.textPrimary),
                        ),
                        const SizedBox(height: 10,),

                          Text(
                      
                          "Order #: ${order.orderNo}",
                          style: TextStyle(
                              fontSize: 14.r,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT4.textPrimary
                                  : ColorConstantsdarkThemeT4.textPrimary),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
