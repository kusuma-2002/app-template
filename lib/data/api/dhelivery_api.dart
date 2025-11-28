// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// The DheliveryApi class handles communication with the Dhelivery service,
// including checking pincode serviceability, calculating shipment costs, tracking orders, and canceling deliveries.
// It also handles errors during these actions.

// Modifications:

import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../constants/enum.dart';
import '../../constants/string_constants.dart';
import '../../utils/custom_logger.dart';
import '../../utils/mini_func.dart';
import '../../utils/routes.dart';

class DheliveryApi extends GetxService {
  late dio.Dio _dio;

  void initializeInterceptors() {
    _dio.interceptors.add(dio.InterceptorsWrapper(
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
              service: ThirdPartyServices.DELHIVERY,
              orderId: 0);
        }
        return handler.next(error);
      },
    ));
  }

  DheliveryApi() {
    _dio = dio.Dio(
      dio.BaseOptions(
          baseUrl: ApiConstants.dheliveryUrl,
          connectTimeout: const Duration(minutes: 1),
          receiveTimeout: const Duration(minutes: 1),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Token ${StringConstants.dheliveryToken}'
          }),
    );

    initializeInterceptors();
  }

  Future<dio.Response> pincodeServiceability(String pincode) async {
    try {
      final pin = int.parse(pincode);

      CustomLogger.debug(pincode);
      final response =
          await _dio.get('${ApiConstants.pincodeService}filter_codes=$pin');
      // print(response.data["delivery_codes"]);
      return response;
    } on dio.DioException catch (e) {
      CustomLogger.error(e.error);

      CustomLogger.info(e.message);

      CustomLogger.debug(e.requestOptions.validateStatus);
      return dio.Response(
          requestOptions: e.requestOptions,
          data: e.toString(),
          statusCode: 505);
    } catch (e) {
      CustomLogger.error(e);
      return dio.Response(
          requestOptions: dio.RequestOptions(),
          data: e.toString(),
          statusCode: 505);
    }
  }

  Future<dio.Response> getShipmentCost(
      {required String startPin,
      required String destPin,
      required double weight,
      required bool isOnlinePayment,
      required double codAmount}) async {
    final payType = isOnlinePayment ? "Pre-paid" : "COD";
    try {
      final response = await _dio.get(
          '${ApiConstants.getShipmentCost}md=S&ss=Delivered&d_pin=$destPin&o_pin=$startPin&cgm=$weight&pt=$payType&cod=$codAmount');

      CustomLogger.debug(response.realUri);

      return response;
    } on FormatException catch (e) {
      CustomLogger.info(e.message);

      CustomLogger.debug(e.offset);
      return dio.Response(
          requestOptions: dio.RequestOptions(),
          data: e.toString(),
          statusCode: 505);
    } on dio.DioException catch (e) {
      CustomLogger.info(e.message);

      CustomLogger.error(e.error);

      CustomLogger.debug(e.response);
      return dio.Response(
          requestOptions: dio.RequestOptions(),
          data: e.toString(),
          statusCode: 505);
    } catch (e) {
      CustomLogger.error(e);
      return dio.Response(
          requestOptions: dio.RequestOptions(),
          data: e.toString(),
          statusCode: 505);
    }
  }

  Future<dio.Response> trackDeliveryOrder(String wayBill) async {
    try {
      final response = await _dio
          .get("${ApiConstants.delhiveryOrderTracking}waybill=$wayBill");

      CustomLogger.debug(response.data);
      return response;
    } catch (e) {
      CustomLogger.error(e);
      return dio.Response(
          requestOptions: dio.RequestOptions(),
          data: e.toString(),
          statusCode: 505);
    }
  }

  Future<dio.Response> cancelOrder(String wayBill) async {
    try {
      final response = await _dio.post(ApiConstants.cancelDelhiveryOrder,
          data: {"waybill": wayBill, "cancellation": "true"});

      CustomLogger.debug(response.data);
      return response;
    } on dio.DioException catch (e) {
      CustomLogger.error(e);
      return dio.Response(
          requestOptions: dio.RequestOptions(),
          data: e.toString(),
          statusCode: 505);
    } catch (e) {
      CustomLogger.error(e);
      return dio.Response(
          requestOptions: dio.RequestOptions(),
          data: e.toString(),
          statusCode: 505);
    }
  }
}
