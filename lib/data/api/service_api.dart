// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// The ServiceApi class makes API requests to get information like the user's IP address and pin code details,
// and handles errors if something goes wrong.

// Modifications:

import 'package:get/get.dart' as getx;
import 'package:dio/dio.dart';
import '../../constants/enum.dart';
import '../../constants/string_constants.dart';
import '../../utils/custom_logger.dart';
import '../../utils/mini_func.dart';
import '../../utils/routes.dart';

class ServiceApi extends getx.GetxService {
  late Dio _dio;

  void initializeInterceptors() {
    _dio.interceptors
        .add(InterceptorsWrapper(onRequest: (request, handler) async {
      CustomLogger.debug(request.uri);
      return handler.next(request);
    }, onResponse: (response, handler) {
      return handler.next(response);
    }, onError: (error, handler) async {
      final statusCode = error.response?.statusCode;
      if (statusCode == 503 || statusCode == 504) {
        sendAlertFn(
            module: Routes.saveAddressPage,
            service: ThirdPartyServices.POSTOFFICE,
            orderId: 0);
      }
      return handler.next(error);
    }));
  }

  ServiceApi() {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(minutes: 1),
      receiveTimeout: const Duration(minutes: 1),
    ));

    initializeInterceptors();
  }

// Future<Response<dynamic>> getImage(String imgUrl) async {
//   try {
//     final response = await _dio.get(imgUrl);
//     print(response.data);
//     return response;
//   } on DioException catch (e) {
//     print("Something went wrong while fetching the image: ${e.response}");
//     rethrow;
//   } catch (e) {
//     print("Something went wrong while fetching the image: $e");
//     rethrow;
//   }
// }

  Future<Response<dynamic>> getIpAddress() async {
    try {
      final response = await _dio.get('https://api.ipify.org?format=json');

      CustomLogger.debug(response.data['ip']);
      StringConstants.ipAddress = response.data['ip'].toString();
      return response;
    } on DioException catch (e) {
      CustomLogger.debug(
          "Something went wrong while fetching the ip address: ${e.response}");
      rethrow;
    } catch (e) {
      CustomLogger.error(
          "Something went wrong while fetching the ip address: $e");
      CustomLogger.error(e);
      rethrow;
    }
  }

  Future<Response<dynamic>> getPinAddDetails({required String pincode}) async {
    try {
      final response =
          await _dio.get('http://www.postalpincode.in/api/pincode/$pincode');
      final data = response.data;
      if (response.statusCode == 200 && data['Status'] == 'Success') {
        CustomLogger.debug(data);
        final postOffice = data['PostOffice'][0];
        return Response(
            statusCode: 200,
            data: {
              "city": postOffice['Name'] ?? '',
              "state": postOffice['State'] ?? '',
              "country": postOffice['Country'] ?? '',
            },
            requestOptions: response.requestOptions);
      }
      return Response(
          statusCode: 400,
          data: response.data,
          requestOptions: response.requestOptions);
    } on DioException catch (e) {
      CustomLogger.error(
          "Something went wrong while fetching the address: ${e.response}");
      rethrow;
    } catch (e) {
      CustomLogger.error("Something went wrong while fetching the address: $e");
      rethrow;
    }
  }
}
