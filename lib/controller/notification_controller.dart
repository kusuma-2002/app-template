// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The NotificationController handles loading and updating notifications.
// It tracks unread notifications and manages the display of notifications in pages.

// Modifications:

import 'package:get/get.dart';
// import 'package:new_big_boss/controller/order_controller.dart';
import '../utils/custom_logger.dart';
import '../data/repositories/notification_repo.dart';
import '../models/notification_model.dart';
import 'order_controller.dart';

class NotificationController extends GetxController implements GetxService {
  final RxInt _unReadNotifcations = 0.obs;
  int get getUnReadNotifications => _unReadNotifcations.value;
  // late ScrollController scrollController;

  final RxList<NotificationModel> _notificationList = <NotificationModel>[].obs;
  List<NotificationModel> get notificationList => _notificationList;

  final RxBool _isPaginationEnd = false.obs;
  bool get isPaginationEnd => _isPaginationEnd.value;

  final NotificationRepo _notificationRepo = NotificationRepo();

  void resetState() {
    _notificationList.value = [];
    _isPaginationEnd.value = false;
  }

  Future<void> checkOrder(
      {required NotificationModel notification,
      required Function onSuccess,
      required Function onError}) async {
    try {
      final OrderController orderController = Get.find();
      final NotificationController notificationController = Get.find();
      if (notification.orderID > 0) {
        final order = await orderController.getOrderInfo(
            orderId: notification.orderID, onError: onError);
        if (order != null) {
          onSuccess(order);
        }
      }
      notificationController.updateReadNotification(
          notifcationId: notification.notificationID, onError: onError);
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> getPaginatedNotificationList(
      {required int pageNo, required Function onError}) async {
    try {
      final response =
          await _notificationRepo.getNotificationList(pageNo: pageNo);
      if (response.statusCode == 200) {
        final notifications = (response.data as List)
            .map(
                (e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (notifications.length < 10) {
          _isPaginationEnd.value = true;
        }
        _notificationList.addAll(notifications);
        for (var v in _notificationList) {
          CustomLogger.debug(v.notificationID);
        }
      } else {
        // customSnackBar(
        //     title: response.name, message: response.message, error: true);
        onError(response.message);
      }
    } catch (e) {
      // customSnackBar(
      //     title: "Something went wrong", message: e.toString(), error: true);
      onError(e.toString());
    }
  }

//   Future<void> getNotificationList()async{
//     try{
//         final response = await _notificationRepo.getNotificationList();
//         if(response.statusCode == 200){
//              _notificationList.value = (response.data as List).map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e))).toList();
//              int count = 0;
//              for (var element in _notificationList) {
//                  if(!element.isRead){
//                       count = count+1;
//                  }
//              }
//              _unReadNotifcations.value = count;
//         }else{
//           customSnackBar(title: response.name, message: response.message, error: true);
//         }
//     }catch(e){
//        customSnackBar(title: "Something went wrong", message: e.toString(), error: true);
//     }
// }

  Future<void> getNotificationCount({required String module}) async {
    try {
      final response =
          await _notificationRepo.getNotificationCount(module: module);
      if (response.statusCode == 200) {
        _unReadNotifcations.value = int.tryParse(response.data) ?? 0;
      } else {
        // customSnackBar(
        //     title: response.name, message: response.message, error: true);
        // overlaySnackBar(message: response.message, error: true);
      }
    } catch (e) {
      // customSnackBar(
      //     title: "Something went wrong", message: e.toString(), error: true);
      // overlaySnackBar(message: e.toString(), error: true);
    }
  }

  Future<void> updateReadNotification(
      {required int notifcationId, required Function onError}) async {
    final index = _notificationList
        .indexWhere((element) => element.notificationID == notifcationId);

    try {
      if (notificationList[index].isRead) {
        return;
      }
      final response =
          await _notificationRepo.updateNotificationRead(notifcationId);
      if (response.statusCode == 200) {
        _unReadNotifcations.value = _unReadNotifcations.value - 1;
        final notification = _notificationList[index];
        notification.isRead = true;
        _notificationList[index] = notification;
      } else {
        onError(
          response.message,
        );
      }
    } catch (e) {
      onError(e.toString());
    }
  }

  void resetController() {
    _unReadNotifcations.value = 0;
    _notificationList.value = [];
    _isPaginationEnd.value = false;
  }
}
