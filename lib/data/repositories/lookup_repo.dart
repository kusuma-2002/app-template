// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This page fetches and saves important information like payment methods, order statuses, and delivery options.
// It then stores this data for easy access throughout the app.

// Modifications:

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../constants/num_constants.dart';
import '../../constants/string_constants.dart';
import '../../utils/custom_logger.dart';
import '../../models/lookup_data_model.dart';
import '../../models/snapshot_model.dart';
import '../../utils/routes.dart';
import '../api/appify_api.dart';

class LookUpRepo {
  final AppifyApi _appifyApi = Get.find();

  // Future<SnapshotModel> getLookUpList(String catType ,  String? endPoint  )async{
  //   try{
  //       final response = await _appifyApi.postRequest(endpoint:endPoint ?? ApiConstants.lookUpList  ,  body: {
  //         "category" : catType ,
  //         "userID" : NumConstants.vendorID
  //       });
  //       return SnapshotModel.fromJson(response.data);
  //   }catch(e){
  //     print(e);
  //       return SnapshotModel(statusCode: 505, name: "Some thing went wrong", message: e.toString(), data: null);
  //   }

  // }

  Future<SnapshotModel> getSystemConfigInfo({required String module}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.systemConfig,
          body: {
            "settingKey": "",
          },
          module: module);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      CustomLogger.error(e);
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<void> getAllLookups() async {
    try {
      final currentPlatform = (kIsWeb || Platform.isAndroid)
          ? StringConstants.androidPlatform
          : StringConstants.iosPlatform;

      CustomLogger.debug({ "list":
            "${StringConstants.paymentType},${StringConstants.deliveryChannel},$currentPlatform,${StringConstants.bannerType},${StringConstants.discountType}"
      });
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.lookUpStartup,
          module: Routes.splashScreen,
          body: {
            "list":
                "${StringConstants.paymentType},${StringConstants.deliveryChannel},$currentPlatform,${StringConstants.bannerType},${StringConstants.discountType}"
          });
      final snapShot = SnapshotModel.fromJson(response.data);
      if (snapShot.statusCode == 200) {
        final List<LookupDataModel> data = (snapShot.data as List)
            .map((e) => LookupDataModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        // payment type
        data.where((element) => element.lookupCategory == StringConstants.paymentType).forEach((lookup) {
          if (lookup.lookupCode == StringConstants.codpaymentType) {
            NumConstants.codLookupID = lookup.lookupID;
          } else if (lookup.lookupCode == StringConstants.onlinePaymentType) {
            NumConstants.onlinePayLookupID = lookup.lookupID;
          }
        });
      print(">>>>>> PAYMENT STATUS <<<<<<");
      print( NumConstants.codLookupID );
      print( NumConstants.onlinePayLookupID );

        // delivery
        data.where((element) =>  element.lookupCategory == StringConstants.deliveryChannel).forEach((lookup) {
          if (lookup.lookupCode == StringConstants.shipRocketChannel) {
            NumConstants.shipRocketChannelID = lookup.lookupID;
          } else if (lookup.lookupCode == StringConstants.delhiveryChannel) {
            NumConstants.delhiveryChannelID = lookup.lookupID;
          }
        });

       print(">>>>>> Delivery STATUS <<<<<<");
      print( NumConstants.shipRocketChannelID );
      print(NumConstants.delhiveryChannelID );


        // banners
        print("banner category ---> ${data.firstWhereOrNull((element) => element.lookupCategory == StringConstants.bannerType)}");
        data.where((element) => element.lookupCategory == StringConstants.bannerType)
            .forEach((lookup) {
          print("lookup code ---->");
          print(lookup.lookupCode);

          if (lookup.lookupCode == StringConstants.discountBannerCode) {
            NumConstants.discountLookupId = lookup.lookupID;
          } else if (lookup.lookupCode == StringConstants.newArrivalBannerCode) {
            NumConstants.arrivalLookupId = lookup.lookupID;
          }
        });

       print(">>>>>> banners STATUS <<<<<<");
      print( NumConstants.discountLookupId );
      print(NumConstants.arrivalLookupId );


        // discounts
        data.where((element) => element.lookupCategory == StringConstants.discountType).forEach((lookup) {
          if (lookup.lookupCode == StringConstants.amountDiscountType) {
            NumConstants.disAmountType = lookup.lookupID;
          } else if (lookup.lookupCode == StringConstants.percentDiscountType) {
            NumConstants.disPercentType = lookup.lookupID;
          }
        });

          // platform
        NumConstants.platformLookupId = data.firstWhere((element) => element.lookupCategory == currentPlatform).lookupID;

      }

       print(">>>>>> discounts STATUS <<<<<<");
      print( NumConstants.disAmountType );
      print(NumConstants.disPercentType );




      CustomLogger.debug(NumConstants.discountLookupId);
      CustomLogger.debug(NumConstants.arrivalLookupId);
      CustomLogger.debug(NumConstants.disAmountType);
      CustomLogger.debug(NumConstants.disPercentType);
      CustomLogger.debug(NumConstants.shipRocketChannelID);
      CustomLogger.debug(NumConstants.delhiveryChannelID);
      CustomLogger.debug(NumConstants.codLookupID);
      CustomLogger.debug(NumConstants.onlinePayLookupID);
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> getOrderLookUps() async {
    try {
      // TODO : CHANGED THE BODY VALUE
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.lookUpStartup,
          body: {
            "list":""
          },
          module: Routes.ordersPage
      );

      final snapShot = SnapshotModel.fromJson(response.data);
      if (snapShot.statusCode == 200) {
        final List<LookupDataModel> data = (snapShot.data as List)
            .map((e) => LookupDataModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        final orderStatusList = data.where((element) => element.lookupCategory == StringConstants.orderStatus).toList();
        // final returnStatusList = data .where((element) =>
        //         element.lookupCategory == StringConstants.orderReturnCode)
        //     .toList();
        // final cancelStatusList = data
        //     .where((element) =>
        //         element.lookupCategory == StringConstants.cancelType)
        //     .toList();

        // CustomLogger.debug(orderStatusList);
        // CustomLogger.debug(returnStatusList);
        // CustomLogger.debug(cancelStatusList);
        CustomLogger.info(":::::::::: current !::::::::::::::::");
        // current
        NumConstants.orderPlacedID = orderStatusList.firstWhere((lookup) => lookup.lookupCode == StringConstants.orderPlacedCode).lookupID;
        NumConstants.orderConfirmID = orderStatusList.firstWhere((lookup) => lookup.lookupCode == StringConstants.orderConfirmCode).lookupID;
        // NumConstants.awaitShipmentID = orderStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.awaitShipmentCode)
        //     .lookupID;
        // NumConstants.shippedID = orderStatusList
        //     .firstWhere(
        //         (lookup) => lookup.lookupCode == StringConstants.shippedCode)
        //     .lookupID;
        // NumConstants.awaitingPickUpID = orderStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.awaitingPickUpCode)
        //     .lookupID;
        // NumConstants.inProcessID = orderStatusList
        //     .firstWhere(
        //         (lookup) => lookup.lookupCode == StringConstants.inProcessCode)
        //     .lookupID;

        // // completed

        // CustomLogger.info(":::::::::: completed !::::::::::::::::");
        // NumConstants.orderCompleteID = orderStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.orderCompleteCode)
        //     .lookupID;
        // NumConstants.dispatchID = orderStatusList
        //     .firstWhere(
        //         (lookup) => lookup.lookupCode == StringConstants.dispatchCode)
        //     .lookupID;
        // NumConstants.closedID = orderStatusList
        //     .firstWhere(
        //         (lookup) => lookup.lookupCode == StringConstants.closedCode)
        //     .lookupID;

        // // returned

        // CustomLogger.info(":::::::::: returned !::::::::::::::::");

        // CustomLogger.debug(returnStatusList);
        // NumConstants.returnInitatedId = returnStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.orderReturnInitated)
        //     .lookupID;
        // NumConstants.returnTransitId = returnStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.orderReturnTransit)
        //     .lookupID;
        // NumConstants.returnDeliveredId = returnStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.orderReturnDelivered)
        //     .lookupID;
        // NumConstants.returnCancelledId = returnStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.orderReturnCancelled)
        //     .lookupID;
        // NumConstants.returnCancelRequestId = returnStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.orderReturnCancelRequest)
        //     .lookupID;

        // // cancelled

        CustomLogger.info(":::::::::: cancelled !::::::::::::::::");
        NumConstants.orderCancelledID = orderStatusList.firstWhere((lookup) =>  lookup.lookupCode == StringConstants.orderCancelledCode).lookupID;
        NumConstants.orderDeclineID = orderStatusList.firstWhere((lookup) => lookup.lookupCode == StringConstants.orderDeclineCode).lookupID;
        // NumConstants.orderCancelRequestID = cancelStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.cancelRequestCode)
        //     .lookupID;
        // NumConstants.orderCancelRejectID = cancelStatusList
        //     .firstWhere((lookup) =>
        //         lookup.lookupCode == StringConstants.cancelRejectCode)
        //     .lookupID;

        // CustomLogger.info("<<-- current order status -->>");

        // CustomLogger.debug(NumConstants.orderPlacedID);
        // CustomLogger.debug(NumConstants.orderConfirmID);
        // CustomLogger.debug(NumConstants.awaitShipmentID);
        // CustomLogger.debug(NumConstants.shippedID);
        // CustomLogger.debug(NumConstants.awaitingPickUpID);
        // CustomLogger.debug(NumConstants.inProcessID);
        // CustomLogger.info("<<-- current order status -->>");

        // CustomLogger.info("<<-- cancel order status -->>");

        // CustomLogger.debug(NumConstants.orderCancelledID);
        // CustomLogger.debug(NumConstants.orderCancelRejectID);
        // CustomLogger.debug(NumConstants.orderCancelRequestID);

        CustomLogger.info("<<-- cancel order status -->>");
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }
}
