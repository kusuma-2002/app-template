import 'package:get/get.dart';
import 'package:new_big_boss/constants/api_constants.dart';
import 'package:new_big_boss/constants/num_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/data/api/appify_api.dart';
import 'package:new_big_boss/models/snapshot_model.dart';
import 'package:new_big_boss/utils/routes.dart';

class ThemeRepository {
  final AppifyApi _appifyApi = Get.find();
  final MemberController memberController = Get.find();

  Future<SnapshotModel> getTheme() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getSelectedTheme,
          body: {"userID": NumConstants.vendorID},
          // versionNo: "1.1",
          module: Routes.homePage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }
}