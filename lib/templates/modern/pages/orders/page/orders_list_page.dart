import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/order_preview_model.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';
import '../../../widgets/cutom_snackbar.dart';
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
              // orderPreviewModel: order,
            ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 30.w, right: 26.w, top: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.productDescription,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(
                    height: 4.r,
                  ),
                  Text(
                    '${order.orderStatusDescription} on  ${DateFormat("MMM d, y").format(DateTime.parse(order.orderDate))}',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14.sp,
                      color: controller.getStatusColor(
                          order.orderStatusGroup, Get.theme),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 10.h,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 104.w,
                    height: 120.h,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.backgroundBoxColor
                          : ColorConstantsdarkTheme.backgroundBoxColor,
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15.r),
                      child: Image.network(
                        order.imageName,
                        fit: BoxFit.cover,
                        width: 104.w,
                        height: 120.h,
                      ),
                    ),
                  ),
                  SizedBox(width: 16.r),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Size: ${order.size}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.greyColor
                                    : ColorConstantsdarkTheme.greyColor,
                          ),
                        ),
                        SizedBox(
                          height: 4.h,
                        ),
                        Text(
                          'QTY: ${order.quantity}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.greyColor
                                    : ColorConstantsdarkTheme.greyColor,
                          ),
                        ),

                        Text(
                          'Order #: ${order.orderNo}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                          ),
                        ),
                        SizedBox(
                          height: 50.h,
                        ),
                        // Inside OrderListItem widget, replace the price display Row with this:
                        Row(
                          children: [
                            Text(
                              // order.discountPrice > 0
                              //     ? '₹${order.actualPrice}'
                              //     : '',

                              '₹${order.actualPrice}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                              ),
                            ),
                            const SizedBox(
                              width: 4.0,
                            ),
                            if (order.discountPrice > 0)
                              Text(
                                '₹${order.discountPrice + order.actualPrice}',
                                style: TextStyle(
                                  fontSize:
                                      order.discountPrice > 0 ? 10.r : 16.r,
                                  decoration: order.discountPrice > 0
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  decorationColor: order.discountPrice > 0
                                      ? ColorConstantsTheme.subtextColor
                                      : Colors.transparent,
                                  color: order.discountPrice > 0
                                      ? Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.subtextColor
                                          : ColorConstantsdarkTheme.subtextColor
                                      : Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    overlayLoading(orderDetails());
                  },
                  child: Text(
                    'View details',
                    style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.primaryColor
                            : ColorConstantsdarkTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.sp,
                        decoration: TextDecoration.underline,
                        decorationColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsTheme.primaryColor
                                : ColorConstantsdarkTheme.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Divider(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor.withOpacity(0.1)
                : ColorConstantsdarkTheme.textColor,
            thickness: 1,
            height: 16.h,
          ),
        ),
      ],
    );
  }
}
