// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This page manages orders, checks payment options, and calculates shipping costs by communicating with APIs.
// It handles tasks like saving orders and fetching invoice details.

// Modifications:

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../constants/num_constants.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';
import '../../models/orders_model.dart';
import '../../models/snapshot_model.dart';
import '../../utils/routes.dart';
import '../api/appify_api.dart';
import '../api/dhelivery_api.dart';



class CartRepository {
  final AppifyApi _appifyApi = Get.find();
  final DheliveryApi _delApi = Get.find();

  final MemberController memberController = Get.find();

  Future<SnapshotModel> saveOrder(OrderModel order) async {
    CustomLogger.debug(order.toJson());
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.saveOrder,
          body: order.toJson(),
          module: Routes.orderConfirmPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getOrderCount() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.ordersCount,
          body: {"userID": memberController.member!.userId},
          module: Routes.orderConfirmPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> checkOnlinePaymentAvailabe() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.onlinePaymentAlowed,
          body: {"userID": NumConstants.vendorID },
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

  Future<SnapshotModel> getCartStock(String priceList) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getCartStockList,
          body: {"priceID": priceList},
          module: Routes.cartPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getInvoice(
      {required int orderID, required String module}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: "${ApiConstants.getInvoice}?orderID=$orderID",
          body: {},
          module: module);
      return SnapshotModel.fromJson(response.data);
    } on DioException catch (e) {
      CustomLogger.error(e.error);

      CustomLogger.info(e.message);

      CustomLogger.debug(e.response);
      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<bool> checkDheliveryService({required String zipcode , required Function onError}) async {
    final resp = await _delApi.pincodeServiceability(zipcode);
    if (resp.statusCode == 200) {
      CustomLogger.debug(resp.data["delivery_codes"]);
      if ((resp.data["delivery_codes"] as List).isEmpty) {
        return false;
      }
    } else {
      onError( resp.statusMessage ?? resp.data);
      return false;
    }

    return true;
  }

  Future<double> getDheliveryShippingCost(
      {required String startPin,
      required String destPin,
      required double weight,
      required bool isOnlinePayment,
      required double codAmount}) async {
    double amount = 0;
    try {
      final response = await _delApi.getShipmentCost(
          startPin: startPin,
          destPin: destPin,
          weight: weight,
          isOnlinePayment: isOnlinePayment,
          codAmount: codAmount);
      if (response.statusCode == 200) {
        amount =
            double.tryParse(response.data[0]["total_amount"].toString()) ?? 0.0;
      }
    } catch (e) {
      CustomLogger.error(e);
    }
    return amount;
  }



    Future<SnapshotModel> getProInfoByPriceId(List<int> priceIds)async{
      try{
       print("price Id $priceIds with values are ${priceIds.join(",")}");
        final response = await _appifyApi.postRequest(
              endpoint: ApiConstants.getProInfoByPriceId, 
              module: "cartPage", 
              body:{ "priceID": priceIds.join(",") }
          );
        return SnapshotModel.fromJson(response.data);

      }catch(e){
        return SnapshotModel(
              statusCode: 505,
              name: "Some thing went wrong",
              message: e.toString(),
              data: null);
    }
  
  }
}
