import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';


import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/notification_controller.dart';
import '../../../../../controller/order_controller.dart';
import '../../../../../models/notification_model.dart';
import '../../../../../models/order_history_model.dart';
import '../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/modal_sheets.dart';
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
      onTap: () {
        overlayLoading(
          controller.checkOrder(
            notification: notification,
            onError: (msg) => overlaySnackBar(message: msg, error: true),
            onSuccess: (OrderHistoryModel? order) {
              if (order == null) return;
              Future.delayed(
                  const Duration(milliseconds: 100),
                  () => Get.to(() => OrderDetailsScreen(
                        orderStatusCode:order.orderStatus ,
                        order: order,
                        orderID: order.orderID,
                      )));
            },
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.r, vertical: 15.r),
        decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.disabledColor.withOpacity(0.9)
                        : ColorConstantsdarkTheme.textColor,
                    width: 0.2))),
        child: Semantics(
          identifier: "btn_notification",
          button: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Container(
              //   width: 6.r,
              //   height: 6.r,
              //   margin: EdgeInsets.only(top: 10.r, right: 15.r),
              //   decoration: BoxDecoration(
              //     shape: BoxShape.circle,
              //     color: Theme.of(context).brightness == Brightness.light
              //         ? ColorConstantsTheme.textColor
              //         : ColorConstantsdarkTheme.textColor,
              //   ),
              // ),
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
                            fontSize: 12.r,
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.bold)),
                  ),
                  SizedBox(height: 15.r),
                  Semantics(
                    enabled: true,
                    child: Text(
                      DateFormat("hh:mm a\t\t|\t\tdd/MM/yyyy").format(
                          DateTime.parse(notification.notificationDate)),
                      style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.subtextColor
                                  : ColorConstantsdarkTheme.subtextColor,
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
