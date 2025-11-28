import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/notification_controller.dart';
import '../../../../../models/order_history_model.dart';
import '../../../../../models/notification_model.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../orders/page/orders_details_screen.dart';

class NotificationWidget extends GetView<NotificationController> {
  final NotificationModel notification;
  const NotificationWidget({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => overlayLoading(controller.checkOrder(
        notification: notification,
        onError: (msg) => WidgetsBinding.instance.addPostFrameCallback((_) {
          overlaySnackBar(message: msg, error: true);
        }),
        onSuccess: (OrderHistoryModel? order) {
          if (order == null) return;
          Get.to(() => OrderDetailsScreen(
                orderStatusCode: order.orderStatus,
                order: order,
                orderID: order.orderID,
                orderType: order.orderStatusGroup,
              ));
        },
      )),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 15.h),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.disabledColor.withOpacity(0.2.r)
                  : ColorConstantsdarkThemeT3.textColor,
              width: 1.w,
            ),
          ),
        ),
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
                      child: Text(
                        notification.notificationMessage ?? "No message",
                        softWrap: true,
                        style: TextStyle(
                          fontFamily: "Lato",
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                          fontSize: 12.r,
                          fontWeight: notification.isRead
                              ? FontWeight.w500
                              : FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 15.h),
                    Semantics(
                      enabled: true,
                      child: Text(
                        _formattedDate(notification.notificationDate),
                        style: TextStyle(
                          fontFamily: "Lato",
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT3.subtextColor
                                  : ColorConstantsdarkThemeT3.subtextColor,
                          fontSize: 12.r,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  String _formattedDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return "--";
    try {
      final parsedDate = DateTime.parse(rawDate);
      return DateFormat("hh:mm a\t\t|\t\tdd/MM/yyyy").format(parsedDate);
    } catch (e) {
      return "--";
    }
  }
}
