/// Company: ThreadNest Fashions.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The NotificationWidget displays a notification with a dot indicating whether it's read or unread.
/// It shows the message with varying styles based on its read status and includes a timestamp in a specific format.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/notification_controller.dart';
import '../../../../../models/order_history_model.dart';
import '../../../../../models/notification_model.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../orders/page/orders_details_screen.dart';

class NotificationWidget extends GetView<NotificationController> {
  final NotificationModel notification;
  const NotificationWidget({super.key, required this.notification});

  // Future<void> checkOrder() async {
  //   try {
  //     final OrderController orderController = Get.find();
  //     final NotificationController notificationController = Get.find();
  //     if (notification.orderID > 0) {
  //       await orderController.getOrderInfo(notification.orderID);
  //     }
  //     notificationController
  //         .updateReadNotification(notification.notificationID);
  //   } catch (e) {
  //     CustomLogger.error(e);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => overlayLoading(controller.checkOrder(
          notification: notification,
          onError: (msg) => overlaySnackBar(message: msg, error: true),
          onSuccess: (OrderHistoryModel? order) {
           if (order == null ) return;
            Get.to(() => OrderDetailsScreen(
                  orderStatusCode: order.orderStatus,
                 
                  order: order,
                  orderID: order.orderID,
                ));
          })),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w,vertical: 4.h ),
        child: Semantics(
          identifier: "btn_notification",
          button: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    enabled: true,
                    child: Text(notification.notificationMessage,
                        softWrap: true,
                        style: TextStyle(
                            color: !notification.isRead
                                ? Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor
                                : Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                            fontSize: 14.sp,
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.bold)),
                  ),
                  SizedBox(height: 10.r),
                  Semantics(
                    enabled: true,
                    child: Text(
                      DateFormat("hh:mm a\t\t|\t\tdd/MM/yyyy").format(
                          DateTime.parse(notification.notificationDate)),
                      style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.textColor,
                          fontSize: 12.sp),
                    ),
                  ),
                  SizedBox(height: 8.r,),
                  Divider(
                            color: Theme.of(context).brightness ==
                                    Brightness.light
                                ? ColorConstantsTheme.subtextColor.withOpacity(0.5)
                                : ColorConstantsdarkTheme.subtextColor.withOpacity(0.5),
                            thickness: 1,
                            height: 16.r,
                          ),
                ],
              ))
            ],
          ),
        ),
      ),
    );
  }
}
