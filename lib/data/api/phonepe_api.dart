// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The Phonepe class is used to create a payment request and start a transaction with PhonePe.
//It generates a security code and sends the payment details to PhonePe for processing.

// Modifications:

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';
import '../../constants/string_constants.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';

class Phonepe {
  String base64Body = "";
  String checkSum = "";

  String getCheckSum(double amount, String orderId) {
    final MemberController memberController = Get.find();
    final body = {
      "merchantId": StringConstants.phonepeMID,
      "merchantTransactionId": orderId,
      "merchantUserId": memberController.member!.userId,
      "amount": (amount * 100).toInt(),
      "callbackUrl": StringConstants.phonepeCallbackUrl,
      "mobileNumber": memberController.member!.mobileNo,
      "paymentInstrument": {
        "type": "PAY_PAGE",
      }
    };

    CustomLogger.debug(body);
    base64Body = base64.encode(utf8.encode(json.encode(body)));

    CustomLogger.debug(base64Body);
    checkSum =
        "${sha256.convert(utf8.encode(base64Body + StringConstants.phonePeApiEndPoint + StringConstants.phonepeSaltKey))}###${StringConstants.phonepeSaltIndex}";

    CustomLogger.debug(checkSum);
    return base64Body;
  }

  Future<String> startTransaction(
      {required String body,
      required String appSchema,
      required String checksum,
      String? packageName}) async {
    try {
      final response = await PhonePePaymentSdk.startTransaction(
          body, StringConstants.phonepeCallbackUrl, checksum, packageName);

      CustomLogger.debug(response);
      if (response != null) {
        final status = response['status']?.toString();
        String error = response['error'].toString();

        CustomLogger.info("status message ---> ");

        CustomLogger.debug(status);
        CustomLogger.info("status message ---> ");
        CustomLogger.info("error message ---> ");

        CustomLogger.error(error);
        CustomLogger.info("status message ---> ");
        return status ?? StringConstants.phonepeFailure;
      }
    } catch (e) {
      CustomLogger.error(e);
    }
    return StringConstants.phonepeFailure;
  }

  Future<String> init({required double amount, required String orderId}) async {
    try {
      final response = await PhonePePaymentSdk.init(
          StringConstants.phonepeENV, null, StringConstants.phonepeMID, true);

      CustomLogger.debug("response from init : $response");
      final body = getCheckSum(amount, orderId);
      return await startTransaction(
          body: body,
          appSchema: StringConstants.phonepeCallbackUrl,
          checksum: checkSum,
          packageName: StringConstants.bundleID
          // StringConstants.bundleID

          );
    } catch (e) {
      CustomLogger.error(e);
    }
    return StringConstants.phonepeFailure;
  }
}
