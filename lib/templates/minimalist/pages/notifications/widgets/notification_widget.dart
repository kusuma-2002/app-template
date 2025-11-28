/// Company: AppifyRetail.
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
import 'package:new_big_boss/constants/color_constants.dart';
// import 'package:new_big_boss/models/order_history_model.dart';
// import 'package:new_big_boss/templates/base/pages/orders/pages/order_detail_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
// import 'package:new_big_boss/templates/base/widgets/mini_widgets.dart';
import '../../../../../controller/notification_controller.dart';
import '../../../../../models/notification_model.dart';
import '../../../../../models/order_history_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../orders/pages/order_detail_page.dart';

class NotificationWidget extends GetView<NotificationController> {
  final NotificationModel notification;
  const NotificationWidget({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => overlayLoading(controller.checkOrder(
          notification: notification,
          onError: (msg) => overlaySnackBar(message: msg, error: true),
          onSuccess: (OrderHistoryModel? order) {
            if (order == null) return;
            Get.to(() => OrderDetailsPage(
                orderID: order.orderID,
                orderStatusCode: order.orderStatus,
                order: order));
          })), //() =>  notificationController.updateReadNotification(notification.notificationID),  // pageLoading(context,  notificationController.updateReadNotification(notification.notificationID)),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.r, vertical: 12.r),
        decoration: BoxDecoration(
            // color: notification.isRead ? Colors.black12 : Colors.transparent,
            border: Border(
                bottom: BorderSide(
                    color: ColorConstants.bigTextColor.withOpacity(0.12),
                    //  Colors.black12,
                    width: 1.r))),
        child: Semantics(
          identifier: "btn_notification",
          button: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6.r,
                height: 6.r,
                margin: EdgeInsets.only(top: 10.r, right: 15.r),
                decoration: BoxDecoration(
                    shape: BoxShape.circle, color: ColorConstants.bigTextColor
                    // color: Colors.black
                    ),
              ),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text(notification.notificationTitle,  softWrap: true, style: TextStyle(fontSize: 16.r , fontWeight: FontWeight.bold)),
                  Semantics(
                    enabled: true,
                    child: Text(notification.notificationMessage,
                        softWrap: true,
                        style: TextStyle(
                            color: !notification.isRead
                                ? ColorConstants.bigTextColor.withOpacity(0.87)
                                //  Colors.black87
                                : ColorConstants.bigTextColor.withOpacity(0.60),
                            fontSize: 14.r,
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.bold)),
                  ),
                  SizedBox(height: 7.r),
                  Semantics(
                    enabled: true,
                    child: Text(
                      DateFormat("hh:mm a\t\t|\t\tdd/MM/yyyy").format(
                          DateTime.parse(notification.notificationDate)),
                      style: TextStyle(
                          color: ColorConstants.bigTextColor.withOpacity(0.45),
                          //  Colors.black45,
                          fontSize: 12.r),
                    ),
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
