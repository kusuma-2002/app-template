// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This class manages API calls for getting notifications, counting unread notifications, and marking them as read.
// It returns the results or an error message if something goes wrong.

// Modifications:

import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';
import '../../models/snapshot_model.dart';
import '../../utils/routes.dart';
import '../api/appify_api.dart';

class NotificationRepo {
  final AppifyApi _appifyApi = Get.find();
  final MemberController _memberController = Get.find();

  Future<SnapshotModel> getNotificationList({required int pageNo}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.notificationList,
          body: {
            "userID": _memberController.member!.userId,
            "pageNo": pageNo,
            "rows": 10
          },
          versionNo: "1.1",
          module: Routes.notificationPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      CustomLogger.error(e);
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getNotificationCount({required String module}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.notificationCount,
          body: {"userID": _memberController.member!.userId},
          module: module);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      CustomLogger.error(e);
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> updateNotificationRead(int notificationId) async {
    CustomLogger.debug(notificationId);
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.notifcationRead,
          body: {"notificationID": notificationId},
          module: Routes.notificationPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      CustomLogger.error(e);
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }
}
