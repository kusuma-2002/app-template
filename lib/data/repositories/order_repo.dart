// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The OrderRepository class handles getting order details, updating order status, and canceling orders.
// It uses both the app's API and ShipRocket API to do these tasks.

// Modifications:

import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../constants/enum.dart';
import '../../constants/num_constants.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';
import '../../models/snapshot_model.dart';
import '../../utils/routes.dart';
import '../api/appify_api.dart';
import '../api/shiprocket_api.dart';

class OrderRepository {
  final AppifyApi _appifyApi = Get.find();
  final MemberController _memberController = Get.find();
  final ShipRocketApi shipRocketApi = Get.find();

  // Future<SnapshotModel> getOrdersList() async {
  //   try {
  //     final response = await _appifyApi.postRequest( endpoint: ApiConstants.orderSummary, body: {
  //         "userID": _memberController.member!.userId
  //     });
  //     return  SnapshotModel.fromJson(response.data);
  //   } catch (e) {
  //     print(e);
  //      return SnapshotModel(statusCode: 505, name: "Something went wrong", message: e.toString(), data: null);
  //   }
  // }

  Future<SnapshotModel> getOrdersList(
      {required OrderTypes orderType, required pageNo}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.orderSummary,
          body: {
            "userID": _memberController.member!.userId,
            "orderStatus": orderType.name,
            "pageNo": pageNo,
            "rows": NumConstants.orderPaginationCount
          },
          module: Routes.ordersPage);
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

  Future<SnapshotModel> getOrdersListAll() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getListAll,
          body: {
            "userID": _memberController.member!.userId,
            "userType": NumConstants.memberType
          },
          module: "ordersPage");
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

  Future<SnapshotModel> getOrderInfo(int orderId) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: "${ApiConstants.getOrderInfo}?orderID=$orderId",
          body: {},
          module: Routes.orderDetailsPage);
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

  Future<SnapshotModel> getOrderPickupItems({required int orderId}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: "${ApiConstants.getOrderPickUpInfo}?orderID=$orderId",
          body: {},
          module: Routes.orderDetailsPage);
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

  Future<SnapshotModel> updateOrderStatus(
      {required int orderId,
      required statusId,
      required String module,
      String remarks = ""}) async {
    try {
      CustomLogger.debug("remarks : $remarks");
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.orderUpdateStatus,
          body: {
            "orderID": orderId,
            "orderStatus": statusId,
            "remarks": remarks
          },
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

  // CANCELLED 
  // DECLINED
  // CONFIRMED

  Future<SnapshotModel> trackingIDs(int orderID) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: "${ApiConstants.getTrackingIDs}?orderID=$orderID",
          body: {},
          module: Routes.orderDetailsPage);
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

  Future<bool> cancelOrder({required int orderId, required String awbCode , required Function onError}) async {
    try {
      return await shipRocketApi.cancelOrder(awbCode: awbCode ,onError: onError);
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
      return false;
      //  return SnapshotModel(statusCode: 505, name: "Something went wrong", message: e.toString(), data: null);
    }
  }

  Future<SnapshotModel> getPaginatedOrder({ 
    required int pageNo,
    String search = "",
    List<OrderTypes> filterBy = const [] ,
    }) async {
    try {
      final MemberController memberController = Get.find();
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.apiOrderListpageview,
          body: {
            "userID": memberController.member!.userId,
            "userType": NumConstants.memberType,
            "pageNo": pageNo,
            "rows": NumConstants.orderPaginationCount,
            "filterBy": filterBy.map((e) => e.name).toList().join(", "),
            "search" : search,
          }, 
          module: Routes.productDetailsPage);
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
