// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The class handles API requests using the Dio library, supporting both GET and POST requests.
// It includes retries for failed requests and custom headers for each API call.

// Modifications:

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:get/get.dart' as getx;
import '../../constants/api_constants.dart';
import '../../constants/num_constants.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';
import '../../utils/mini_func.dart';

class AppifyApi extends getx.GetxService {
  late Dio _dio;
  bool _isRefreshingToken = false;
  Completer<void>? _refreshCompleter;

  AppifyApi({Dio? dio}) {
    _dio = dio ??
        Dio(BaseOptions(
          baseUrl: ApiConstants.appifyUrl,
          connectTimeout: const Duration(minutes: 3),
          receiveTimeout: const Duration(minutes: 3),
        ));
    initalizeInterceptors();
  }

  Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final authToken = await getAuthToken();
    requestOptions.headers["Authorization"] = "Bearer $authToken";
    return _dio.fetch(requestOptions);
  }

  Future<void> _handleTokenExpiration() async {

    final MemberController memberController = getx.Get.find();
    if(memberController.member == null){
        return;
    }

    if (_isRefreshingToken) {
      await _refreshCompleter?.future;
      return;
    }

    _isRefreshingToken = true;
    _refreshCompleter = Completer<void>();

    try {
      await memberController.fetchAndSaveAuthToken();
    } catch (e) {
      CustomLogger.error("❌ Token refresh failed: $e");
    } finally {
      _isRefreshingToken = false;
      _refreshCompleter?.complete();
      _refreshCompleter = null;
    }
  }

  void initalizeInterceptors() {
    CustomLogger.info(
        "++++++++++++++++ from initialize  ++++++++++++++++++++++++++++++");
    _dio.interceptors.add(RetryInterceptor(
        dio: _dio,
        retries: 4,
        logPrint: (val) {
          CustomLogger.info(
              "++++++++++++++++ from retires  ++++++++++++++++++++++++++++++");

          CustomLogger.debug(val);

          CustomLogger.info(
              "++++++++++++++++ end  ++++++++++++++++++++++++++++++");
        },
        retryDelays: const [
          Duration(seconds: 1),
          Duration(seconds: 2),
          Duration(seconds: 2),
          Duration(seconds: 3),
        ]));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (request, handler) async {
        CustomLogger.debug(request.uri);
        CustomLogger.info("<<<...request headers ...>");

        CustomLogger.debug(request.headers);

        return handler.next(request);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {

          await _handleTokenExpiration();
          return handler.resolve(await _retryRequest(error.requestOptions));
        }
        CustomLogger.error("Request Error: ${error.message}");
        return handler.next(error);
      },
    ));
  }

// content-type : "application/json"

  Future<Response> getRequest(
      {required String endpoint,
      required String module,
      Map<String, dynamic>? query,
      String? versionNo}) async {
    try {
      final userId = await getMemberId();
      final deviceID = await getDeviceId();

      final response = await _dio.get(endpoint,
          queryParameters: query,
          options: Options(headers: {
            "appify-version": versionNo ?? "1.0",
            "IPAddress": getIpAdd(),
            "VendorID": NumConstants.vendorID,
            "AppName": getAppName(),
            "CustomerID": userId,
            "Module": module,
            "Content-Type": "application/json",
            "UserID": userId,
            "DeviceID": deviceID
          }));

      //  print("-------  request header :  ${response.headers} -----------");

      CustomLogger.info(
          "-------  response from get request  ${response.realUri} -----------");

      CustomLogger.debug(response.data);

      return response;
    } on DioException catch (e) {
      CustomLogger.error(e.error);
      CustomLogger.info(e.message);
      CustomLogger.debug(e.response);
      CustomLogger.debug(e.response?.realUri);
      return Response(
          requestOptions: RequestOptions(),
          data: e.toString(),
          statusCode: 405);
    } catch (e) {
      CustomLogger.error(e);

      return Response(
          requestOptions: RequestOptions(),
          data: e.toString(),
          statusCode: 405);
    }
  }

  Future<Response> postRequest(
      {required String endpoint,
      required String module,
      required Map<String, dynamic> body,
      Map<String, dynamic>? query,
      String? versionNo}) async {
    try {
      CustomLogger.info("::::::::: request body :::::::::::::");

      CustomLogger.debug(body);
      final userId = await getMemberId();
      final deviceID = await getDeviceId();

      final response = await _dio.post(endpoint,
          data: body,
          queryParameters: query,
          options: Options(headers: {
            "appify-version": versionNo ?? "1.0",
            "IPAddress": getIpAdd(),
            "VendorID": NumConstants.vendorID,
            "AppName": getAppName(),
            "CustomerID": userId,
            "Module": module,
            "UserID": userId,
            "DeviceID": deviceID
          }));
      // print("-------  request header :  ${response.headers} -----------");

      CustomLogger.info( "<-- request from post request from ${response.realUri} -->");
      CustomLogger.debug(body);
      CustomLogger.info( "<-- response from post request from ${response.realUri} -->");
      CustomLogger.debug(response.data);

      return response;
    } on DioException catch (e) {
      CustomLogger.error(e.error);
      CustomLogger.info(e.message);
      CustomLogger.debug(e.response);
      return Response(
          requestOptions: RequestOptions(),
          data: e.toString(),
          statusCode: 405);
    } catch (e) {
      CustomLogger.error(e);
      return Response(
          requestOptions: RequestOptions(),
          statusCode: 405,
          data: e.toString());
    }
  }
}
