// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// this page handles integrating Razorpay for online payments in your app.
// It creates payment orders, processes payments, and handles success or failure events.

// Modifications:

import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../constants/enum.dart';
import '../../constants/string_constants.dart';
import '../../controller/cart_controller.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';
import '../../utils/mini_func.dart';
import '../../helper/google_analytics.dart';
import '../../utils/routes.dart';

class RazorpayApi extends GetxService {
  late Dio _dio;
  late Razorpay _razorpay;

  void initializeInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (request, handler) async {
        CustomLogger.debug(request.uri);
        return handler.next(request);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;
        if (statusCode == 503 || statusCode == 504) {
          sendAlertFn(
              module: Routes.orderConfirmPage,
              service: ThirdPartyServices.RAZORPAY,
              orderId: 0);
        }
        return handler.next(error);
      },
    ));
  }

  RazorpayApi() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(minutes: 3),
        receiveTimeout: const Duration(minutes: 3),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    _razorpay = Razorpay();
    initializeInterceptors();
  }

  Future<String?> createRazorOrder(final int amount) async {
    try {
      final response = await _dio.post(
        'https://api.razorpay.com/v1/orders',
        data: {
          "amount": amount,
          "currency": "INR",
          "receipt": DateTime.now().millisecondsSinceEpoch.toString(),
        },
        options: Options(headers: {
          // StringConstants.razorPayKey:StringConstants.razorPaySecret
          'Authorization':
              'Basic ${base64Encode(utf8.encode('${StringConstants.razorPayKey}:${StringConstants.razorPaySecret}'))}',
        }),
      );

      CustomLogger.debug('Response status: ${response.statusCode}');

      CustomLogger.debug('Response data: ${response.data}');

      CustomLogger.debug(response.data['id']);
      return response.data['id'];
    } on DioException catch (e) {
      CustomLogger.error(e.error);

      CustomLogger.info(e.message);

      CustomLogger.debug(e.requestOptions);

      CustomLogger.error('Error: $e');
      return null;
    } catch (e) {
      CustomLogger.error('Error: $e');
      return null;
    }
  }

  void openRazorpayCheckOut(
      {required String razorOrderId,
      required double amount,
      required int orderId,
      required Function onError
      }) {
    try {
      final MemberController memberController = Get.find();
      final options = {
        'key': StringConstants.razorPayKey,
        'amount': amount * 100,
        'name': getAppName(),
        'order_id': razorOrderId,
        'description': "Order Payment",
        'timeout': 300,
        'prefill': {
          'contact': memberController.member!.mobileNo,
          'email': memberController.member!.emailId,
        },
        'notes': {
          "device": Platform.isAndroid ? "Android" : "iOS",
          "paymentType": "orderPayment",
          "vendorId": memberController.member!.userId,
          "orderId": orderId
        }
      };
      _razorpay.open(options);
    } catch (e) {
      CustomLogger.error(e);
      // customSnackBar(
      //     title: "Something went wrong", message: e.toString(), error: true);
      onError(e.toString());
    }
  }

  void razorPayListener({required bool isBuyNow, required int orderId,required Function onSuccess , required Function onError , required Function onPaymentFailure}) {
    try {
      _razorpay.on(
          Razorpay.EVENT_PAYMENT_SUCCESS,
          (PaymentSuccessResponse response) =>
              handlePaymentSuccess(isBuyNow: isBuyNow, orderId: orderId,onError : onError , onSuccess: onSuccess));
      _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR,
          (PaymentFailureResponse response) {
        CustomLogger.debug(response);
        CustomLogger.debug(response.code);
        CustomLogger.error(response.error);
        CustomLogger.info(response.message);
        handlePaymentFailure(orderId: orderId, isBuyNow: isBuyNow ,onPaymentFailure:onPaymentFailure );
      });
      _razorpay.on(
          Razorpay.EVENT_EXTERNAL_WALLET,
          (ExternalWalletResponse response) =>
              handlePaymentSuccess(isBuyNow: isBuyNow, orderId: orderId,onError : onError , onSuccess: onSuccess));
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  void handlePaymentSuccess({required bool isBuyNow, required int orderId ,required Function onSuccess , required Function onError }) {
    try {
      _razorpay.clear();
      final CartController cartController = Get.find();
      cartController.isOnlinePayment.value = true;
      cartController.orderSucess(isBuyNow: isBuyNow, orderId: orderId , onError : onError , onSuccess: onSuccess);
      GoogleAnalayticsClass.updateGoogleAnalaytics(
          StringConstants.onlinePayment, {});
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  void handlePaymentFailure({required int orderId, required bool isBuyNow , required Function onPaymentFailure}) {
    try {
      _razorpay.clear();
      // final CartController cartController = Get.find();
      GoogleAnalayticsClass.updateGoogleAnalaytics(
          StringConstants.paymentFailed, {});
      // cartController.updateOrderStatus( orderId: orderId, statusId: NumConstants.paymentFailedID);
      onPaymentFailure();
    } catch (e) {
      CustomLogger.error(e);
    }
  }
}
