import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:encrypt_shared_preferences/provider.dart';
// import 'package:encrypt_shared_preferences/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

import 'package:new_big_boss/data/api/appify_api.dart';
import 'package:new_big_boss/data/api/dhelivery_api.dart';
import 'package:new_big_boss/controller/auth_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/controller/cart_controller.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/controller/product_controller.dart';
import 'package:new_big_boss/controller/product_details_controller.dart';
import 'package:new_big_boss/data/api/shiprocket_api.dart';
import 'package:new_big_boss/main.dart';
import 'package:new_big_boss/functions/mini_func.dart';
import 'package:new_big_boss/pages/home/home_page.dart';
import 'package:new_big_boss/pages/product_details/product_details_page.dart';
import 'package:new_big_boss/constants/api_constants.dart';
import 'package:new_big_boss/constants/num_constants.dart';
import 'package:new_big_boss/constants/string_constants.dart';
import 'test_cache_manager.dart';

Future<void> takeScreenshot({
  required WidgetTester tester,
  required Widget widget,
  required String pageName,
  required bool isFinal,
  required Size sizeDp,
  required double density,
  CustomPump? customPump,
}) async {
  await tester.pumpWidgetBuilder(widget);
  await tester.pump();
  await tester.runAsync(() async {
    if (['product-detail', 'homepage'].contains(pageName)) {
      for (int i = 0; i < 100; i++) {
        final finder = find.byType(Image);
        if (!finder.tryEvaluate()) {
          print("not found retrying");
          await tester.pump(const Duration(milliseconds: 100));
          continue;
        }
        for (var element in finder.found) {
          final Image widget = element.widget as Image;
          // Load the image.
          print("precaching");
          await precacheImage(widget.image, element);
          print("precached");
        }
        break;
      }
      await tester.pumpAndSettle();
    }
  });
  await tester.pumpAndSettle();
  await multiScreenGolden(tester, pageName, customPump: customPump, devices: [
    Device(
      name: isFinal ? "final" : "screen",
      size: sizeDp,
      textScale: 1,
      devicePixelRatio: density,
    ),
  ]);
}

Future<dynamic> makeRealAPIRequest(
    {required WidgetTester tester,
      required String route,
      Object? data,
      String? baseUrl,
      String? requestMethod}) async {
  final dio = Dio();
  dio.options.baseUrl = baseUrl ?? 'https://retail.appi-fy.ai/';
  return await tester.runAsync(() async {
    var response = requestMethod == "get"
        ? await dio.get(route)
        : await dio.post(route, data: data);
    return response.data;
  });
}

class _MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..connectionTimeout = const Duration(seconds: 10);
  }
}

Future<int> setUpDioMockAdapter({tester, dioAdapter}) async {
  // List By Member Response
  print("Setting up dio mock adapter");
  var listByMemberResponse = await makeRealAPIRequest(
      tester: tester,
      route: ApiConstants.lookUpMember,
      data: {
        "category": StringConstants.productCategory,
        "userID": NumConstants.vendorID
      });
  dioAdapter.onPost(ApiConstants.lookUpMember, data: {
    "category": StringConstants.productCategory,
    "userID": NumConstants.vendorID
  }, (request) async {
    return request.reply(200, listByMemberResponse);
  });

  // Product List Response
  var productPreviewResponse = await makeRealAPIRequest(
      tester: tester,
      route: ApiConstants.productPreview,
      data: {"userID": NumConstants.vendorID});
  dioAdapter.onPost(
      ApiConstants.productPreview,
      data: {"userID": NumConstants.vendorID},
          (request) => request.reply(200, productPreviewResponse));

  final int productId = productPreviewResponse["data"][0]['productID'];

  // Get Product Response
  var productResponse = await makeRealAPIRequest(
      tester: tester,
      route: ApiConstants.getProduct,
      data: {"productID": productId});
  dioAdapter.onPost(
      ApiConstants.getProduct,
      data: {"productID": productId},
          (request) => request.reply(200, productResponse));


  // Get Product Images Response
  var productImageResponse = await makeRealAPIRequest(
      tester: tester,
      route: ApiConstants.getImageList,
      data: {"productID": productId});
  dioAdapter.onPost(
      ApiConstants.getImageList,
      data: {"productID": productId},
          (request) => request.reply(200, productImageResponse));

  // Get Product Price Response
  var productPriceResponse = await makeRealAPIRequest(
      tester: tester,
      route: ApiConstants.getPriceList,
      data: {"productID": productId});
  dioAdapter.onPost(
      ApiConstants.getPriceList,
      data: {"productID": productId},
          (request) => request.reply(200, productPriceResponse));

  // Get Banners from Azure
  var bannersResponse = await makeRealAPIRequest(
      tester: tester,
      route:
          '?restype=container&comp=list&prefix=${ApiConstants.defaultBanners}',
      baseUrl: ApiConstants.azBaseUrl,
      requestMethod: "get");
  var client = MockClient((request) async {
    // Sending same response for all requests.
    return http.Response(bannersResponse, 200);
  });
  await getAzureImages(client: client);

  print("Setting up dio mock adapter finished");
  return productId;
}

void main() {
  setupFirebaseCoreMocks();
  final dio = Dio();

  final dioAdapter = DioAdapter(dio: dio, matcher: const FullHttpRequestMatcher());
  dio.options.baseUrl = 'https://retail.appi-fy.ai/';
  dio.options.connectTimeout = const Duration(seconds: 5);
  dio.options.receiveTimeout = const Duration(seconds: 5);

  setUpAll(() async {
    EncryptedSharedPreferencesAsync.setMockInitialValues({});
    final EncryptedSharedPreferencesAsync sharedPreferences =
    EncryptedSharedPreferencesAsync.getInstance();
    Get.lazyPut(() => sharedPreferences);
    var api = AppifyApi(dio: dio);
    Get.lazyPut(() => api);
    Get.lazyPut(() => AuthController());
    Get.lazyPut(() => MemberController());
    Get.lazyPut(() => CartController());
    Get.lazyPut(() => MainPageController());
    Get.lazyPut(() => DheliveryApi());
    Get.lazyPut(() => ProductController());
    Get.lazyPut(() => ShipRocketApi());
    Get.lazyPut(() => ProductDetailsController());
    await Firebase.initializeApp();
  });
  HttpOverrides.global = _MyHttpOverrides();

  testGoldens('Screenshots Builder - default devices', (tester) async {
    GetIt.instance.registerSingleton<BaseCacheManager>(
      MyCacheManager(tester),
    );
    CachedNetworkImage.logLevel = CacheManagerLogLevel.verbose;
    final productId = await setUpDioMockAdapter(
        tester: tester, dioAdapter: dioAdapter);

    await takeScreenshot(
        tester: tester,
        widget: const MyApp(),
        pageName: "onboarding",
        isFinal: true,
        sizeDp: const Size(1107 / 3, 1968 / 3),
        density: 3);
    await takeScreenshot(
        tester: tester,
        widget: const LoginPage(),
        pageName: "login",
        isFinal: true,
        sizeDp: const Size(1107 / 3, 1968 / 3),
        density: 3);

    await takeScreenshot(
        tester: tester,
        widget:  HomePage(),
        customPump: (tester) async => await tester.pump(),
        pageName: "homepage",
        isFinal: true,
        sizeDp: const Size(1107 / 3, 1968 / 3),
        density: 3);

    await takeScreenshot(
        tester: tester,
        widget: ProductDetailsPage(productID: productId),
        customPump: (tester) async => await tester.pumpAndSettle(),
        pageName: "product-detail",
        isFinal: true,
        sizeDp: const Size(1107 / 3, 1968 / 3),
        density: 3);
  });
}
