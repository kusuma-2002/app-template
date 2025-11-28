// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This class manages member actions like registration, login, and profile updates by interacting with an API.
// It also handles tasks like sending OTPs and changing passwords.

// Modifications:

import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../constants/num_constants.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';
import '../../utils/mini_func.dart';
import '../../models/member_model.dart';
import '../../models/snapshot_model.dart';
import '../../utils/routes.dart';
import '../api/appify_api.dart';

class MemberRepository {
  final AppifyApi _appifyApi = Get.find();

  Future<SnapshotModel> saveMember(
      {required MemberModel member, required String module}) async {
    CustomLogger.debug(member.toJson());
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.registerMember,
          body: member.toJson(),
          module: module);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getMember(int userId) async {
    try {
      final response = await _appifyApi.getRequest(
          endpoint: "${ApiConstants.member}/$userId", module: Routes.loginPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getSMSsettings() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getSMSSettings,
          body: {"userID": NumConstants.vendorID},
          module: Routes.splashScreen);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getMemberOTP(String mobileNo) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: "${ApiConstants.generateOTP}?MobileNo=$mobileNo",
          body: {},
          module: Routes.otpPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  // Future<SnapshotModel> verifyMember(
  //     {required String module, String? email, String? mobile}) async {
  //   try {
  //     final response = await _appifyApi.postRequest(
  //         endpoint: ApiConstants.checkMember,
  //         body: {
  //           "emailID": email ?? "",
  //           "mobileNo": mobile ?? "",
  //           "memberType": 1001,
  //           "vendorID": NumConstants.vendorID
  //         },
  //         module: module);

  //     return SnapshotModel.fromJson(response.data);
  //   } catch (e) {
  //     return SnapshotModel(
  //         statusCode: 505,
  //         name: "Something went wrong",
  //         message: e.toString(),
  //         data: null);
  //   }
  // }

  Future<SnapshotModel> verifyMember(String? email, String? mobile) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.checkMember,
          body: {
            "emailID": email ?? "",
            "mobileNo": mobile ?? "",
            "memberType": 1001,
            "vendorID": NumConstants.vendorID
          },
          module: "signUpPage");

      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> signIn(Map<String, dynamic> body) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.memberLogin,
          body: body,
          module: Routes.loginPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          data: null,
          name: "Something went wrong",
          message: e.toString());
    }
  }

  Future<SnapshotModel> deleteMember(int userId) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.deActivateMember,
          body: {"userID": userId},
          module: Routes.editProfilePage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> updatePassword(Map<String, dynamic> body) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.resetPassword,
          body: body,
          module: Routes.forgotPasswordPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> authToken() async {
    final MemberController memberController = Get.find();
    try {
      final deviceID = await getDeviceId();
      if (deviceID == null) {
        CustomLogger.debug("❌ Device ID not found!");
        return SnapshotModel(
            statusCode: 400,
            message: "Device ID not found",
            name: "Bad Request",
            data: null);
      }

      if (memberController.member == null) {
        CustomLogger.debug("❌ Member data is null!");
        return SnapshotModel(
            statusCode: 400,
            message: "Member data not available",
            name: "Bad Request",
            data: null);
      }

      final res = await _appifyApi.postRequest(
        endpoint: ApiConstants.authToken,
        module: "loginAuthentication",
        body: {
          "userID": memberController.member!.userId,
          // "userID": requestBody,
          "deviceID": deviceID
        },
      );

      CustomLogger.debug("🔍 API Response: ${res.data}");

      if (res.data == null || res.data['statusCode'] != 200) {
        CustomLogger.debug("❌ API call failed: ${res.data}");
        return SnapshotModel(
            statusCode: res.data?['statusCode'] ?? 400,
            message: res.data?['message'] ?? "Invalid response from server",
            name: res.data?['name'] ?? "Bad Request",
            data: null);
      }

      // Extract token safely
      String token = res.data['data']?.toString() ?? "";
      if (token.contains("Token:")) {
        token = token.split("Token:").last.trim();
      } else {
        CustomLogger.debug("❌ No valid token found in response!");
        return SnapshotModel(
            statusCode: 400,
            message: "Invalid token response from server",
            name: "Bad Request",
            data: null);
      }

      final updatedResponse = {
        ...res.data,
        'data': token,
      };

      return SnapshotModel.fromJson(updatedResponse);
    } catch (e, stackTrace) {
      CustomLogger.debug('❌ Error getting auth token: $e\n$stackTrace');
      return SnapshotModel(
          statusCode: 505,
          message: e.toString(),
          name: "Something went wrong",
          data: null);
    }
  }

  Future<SnapshotModel> checkAddressFeatureAvailability() async {
  
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.isDeliveryEnabled,
          module: "home page",
          body: {"userID": NumConstants.vendorID});
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }
}
