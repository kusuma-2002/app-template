// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// The ShipRocketApi class connects with the ShipRocket service to check if delivery is possible, track shipments, and cancel orders.
// It also manages login and handles errors during communication.

// Modifications:

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../constants/enum.dart';
import '../../constants/string_constants.dart';
import '../../utils/custom_logger.dart';
import '../../utils/mini_func.dart';
import '../../models/available_couriers.dart';
import '../../utils/routes.dart';

class ShipRocketApi extends GetxService {
  late Dio _dio;
  String _accessToken = "";

  void initializeInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (request, handler) async {
        CustomLogger.debug(request.uri);
        if (_accessToken.isNotEmpty) {
          request.headers["Authorization"] = "Bearer $_accessToken";
        }
        return handler.next(request);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;
        final apiStatusCode1 = error.response?.data?['status_code'];
        final apiStatusCode2 = error.response?.data?['code'];

        // if (apiStatusCode1 == 401 || apiStatusCode2 == 401) {
        //   // await getShipRocketToken();
        //   final previousRequest = error.requestOptions;
        //   final retryResponse = await _dio.request(previousRequest.path,
        //       data: previousRequest.data,
        //       queryParameters: previousRequest.queryParameters,
        //       options: Options(method: previousRequest.method));
        //   return handler.resolve(retryResponse);
        // }

        if (statusCode == 503 ||
            statusCode == 504 ||
            apiStatusCode1 == 503 ||
            apiStatusCode1 == 504 ||
            apiStatusCode2 == 503 ||
            apiStatusCode2 == 504) {
          sendAlertFn(
              module: Routes.orderConfirmPage,
              service: ThirdPartyServices.SHIPROCKET,
              orderId: 0);
        }

        return handler.next(error);
      },
    ));
  }

  ShipRocketApi() {
    _dio = Dio(BaseOptions(
        baseUrl: "https://apiv2.shiprocket.in/v1/external/",
        connectTimeout: const Duration(minutes: 1),
        receiveTimeout: const Duration(minutes: 1)));
    initializeInterceptors();
  }

  Future<void> getShipRocketToken({required Function onError}) async {
    try {
      final response = await _dio.post(ApiConstants.generateToken, data: {
        "email": StringConstants.shipRocketEmail,
        "password": StringConstants.shipRocketPwd
      });

      if (response.statusCode == 200) {
        CustomLogger.debug(response.data["token"]);
        _accessToken = response.data["token"];
      } else {
        onError("There is an issue from shiprocket please try later");
      }
    } catch (e) {
      CustomLogger.error(e);
      onError( e.toString());
    }
  }

  Future<AvailableCouriers?> getCheckServiceability( int startPin, int endPin, bool isOnline ) async {
      final codVal = isOnline ? "0" : "1";
      final response = await _dio.get(
          "${ApiConstants.shipRocketServiceability}?pickup_postcode=$startPin&delivery_postcode=$endPin&cod=$codVal&weight=1");
      // print(response);
      if (response.statusCode == 200) {
        final isAvailable = response.data["status"];
        if (isAvailable != 200) {
          return null;
        }
        final couriersList =
            response.data["data"]["available_courier_companies"] as List;
        // List<AvailableCouriers> allCouriers  = couriersList.map((e) => AvailableCouriers.fromJson(Map<String ,dynamic>.from(e)) ).toList();
        // allCouriers.forEach((courier) {
        //     print(courier.freightCharge + courier.codCharge);
        //  });

        CustomLogger.info("<<<<<<<< courier info >>>>>>>>");

        CustomLogger.debug(couriersList[0]);
        CustomLogger.info("<<<<<<<< courier info >>>>>>>>");
        return AvailableCouriers.fromJson(
            Map<String, dynamic>.from(couriersList[0]));
      }
      return null;
  }

  Future<String?> getPinCodeState(String pincode) async {
      final response = await _dio.get(ApiConstants.getPostCodeDetails, queryParameters: {"postcode": int.parse(pincode)});
      CustomLogger.debug(response);
      if (response.statusCode == 200) {
        return response.data["postcode_details"]["state"];
      }
      return null;
    
  }

  Future<Map<String, dynamic>?> getTrackingData({required String awbCode , required Function onError}) async {
    try {

        if (_accessToken.isEmpty) {
          await getShipRocketToken(onError: onError);
        }

        final response = await _dio.get("${ApiConstants.shipRocketTracking}/$awbCode");
        CustomLogger.debug(response.data);
        if (response.statusCode == 200) {
          return response.data["tracking_data"];
        }
        onError(response.data);
        return null;
    } on DioException catch (e) {
        CustomLogger.error("From Dio exception error ---> $e");
        onError(e.error.toString());
        return null;
    } catch (e) {
        CustomLogger.error(e);
        onError(e.toString());
        return null;
    }
  }

  Future<bool> cancelOrder({required String awbCode , required Function onError}) async {
    try {
        
      if (_accessToken.isEmpty) {
          await getShipRocketToken(onError: onError);
      }

      final response = await _dio.post(ApiConstants.cancelShipRocketOrder, data: {
         "ids": [awbCode]
      });
      CustomLogger.debug(response.data);
      if (response.statusCode == 200) {
        CustomLogger.info("<<<<<  order cancellation from shiprocket   >>>");
        CustomLogger.debug(response.data);
        onError("Order Cancellation has been initated");
        CustomLogger.info("<<<<<  order cancellation from shiprocket   >>>");
        return true;
      }
      onError( response.data);
      return false;
    } on DioException catch (e) {
      CustomLogger.error("From Dio exception error ---> $e");
      onError(e.error.toString());
      return false;
    } catch (e) {
      CustomLogger.error(e);
      onError( e.toString());
      return false;
    }
  }
}
