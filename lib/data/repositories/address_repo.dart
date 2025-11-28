// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This page manages address-related tasks like saving, deleting, and getting addresses.
// It connects to the API to handle these actions and returns the results.

// Modifications:

import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../constants/num_constants.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';
import '../../models/address_model.dart';
import '../../models/snapshot_model.dart';
import '../../utils/routes.dart';
import '../api/appify_api.dart';

class AddressRepository {
  final AppifyApi _appifyApi = Get.find();
  final MemberController _memberController = Get.find();

  Future<SnapshotModel> saveAddress(AddressModel address) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.saveAddress,
          body: address.toJson(),
          module: Routes.saveAddressPage);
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

  Future<SnapshotModel> getWarehouseList() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.addressList,
          body: {"userID": _memberController.member!.userId},
          module: Routes.addressPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> deleteWarehouse(AddressModel address) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.removeAddress,
          body: {"addressID": address.addressID, "userID": address.linkID},
          module: Routes.addressPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getAddressType() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.lookUpList,
          body: {"category": "ADDRESSTYPE"},
          module: Routes.addressPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getDefaultAdd(
      {required String module, bool isVendor = true}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.vendorDefaultAdd,
          body: {
            "userID": isVendor
                ? NumConstants.vendorID
                : _memberController.member!.userId
          },
          module: module);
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
