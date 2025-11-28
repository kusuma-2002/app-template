// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// The MiniRepository class sends alert information to an API and returns the result.
// If something goes wrong, it returns an error message.

// Modifications:

import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../utils/custom_logger.dart';
import '../../models/send_alert_model.dart';
import '../../models/snapshot_model.dart';
import '../api/appify_api.dart';

class MiniRepository {
  final AppifyApi _appifyApi = Get.find();

  Future<SnapshotModel> sendAlert(
      {required SendAlertModel alertInfo, required String module}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.sendAlert,
          body: alertInfo.toJson(),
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
}
