// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This page sets up important services like Firebase, analytics, and ads for the app.
// It also manages user data and resets the app's state when necessary.

// Modifications:

// Appify@123
import 'dart:convert';
import 'package:encrypt_shared_preferences/provider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:new_big_boss/controller/theme_controller.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../ad_manager.dart';
import '../constants/enum.dart';
import '../constants/string_constants.dart';
import '../controller/address_controller.dart';
import '../controller/auth_controller.dart';
import '../controller/cart_controller.dart';
import '../controller/main_page_controller.dart';
import '../controller/member_controller.dart';
import '../controller/network_controller.dart';
import '../controller/notification_controller.dart';
import '../controller/order_controller.dart';
import '../controller/product_controller.dart';
import '../utils/custom_logger.dart';
import '../data/api/appify_api.dart';
import '../data/api/dhelivery_api.dart';
import '../data/api/push_notifcations_api.dart';
import '../data/api/razorpay_api.dart';
import '../data/api/service_api.dart';
import '../data/api/shiprocket_api.dart';
import '../data/repositories/lookup_repo.dart';
import '../firebase_options.dart';
import '../models/member_model.dart';
import '../utils/routes.dart';
import 'appsflyer_sdk.dart';
import 'google_analytics.dart';

Future<void> initDependencies() async {
  try {
    print(">>>>>>> initialisation started !!!! >>>>>");
    await EncryptedSharedPreferencesAsync.initialize("1234567891234567");
    Get.lazyPut(() => EncryptedSharedPreferencesAsync.getInstance());
    Get.put<NetworkController>(NetworkController(), permanent: true);
    Get.lazyPut(() => ThemeController());
    Get.lazyPut(() => PushNotificationsApi());
    Get.lazyPut(() => AppifyApi());
    Get.lazyPut(() => ServiceApi());
    Get.lazyPut(() => DheliveryApi());
    Get.lazyPut(() => MainPageController());
    Get.lazyPut(() => CartController());
    Get.lazyPut(() => AuthController());
    Get.lazyPut(() => MemberController());
    Get.lazyPut(() => ProductController());
    //  Get.lazyPut(() => ProductDetailsController() ,fenix: true );
    Get.lazyPut(() => ShipRocketApi());
    Get.lazyPut(() => OrderController());
    Get.lazyPut(() => AddressController());
    Get.lazyPut(() => NotificationController());
    Get.lazyPut(() => RazorpayApi());
    GetIt.I.registerSingleton<BaseCacheManager>(DefaultCacheManager());
    print(">>>>>>> initialisation completed !!!! >>>>>");
  } catch (e) {
    CustomLogger.debug("error from the initDependencies $e");
    CustomLogger.error(e);
  }
}

Future<void> initData() async {
  final EncryptedSharedPreferencesAsync prefs = Get.find();
  final MemberController memberController = Get.find();
  final user = await prefs.getString(StringConstants.member);
  CustomLogger.debug("<<<< HAS USER INFORMATION ----> $user");
  if (user != null && user.length > 2) {
    final member = MemberModel.fromJson(jsonDecode(user));
    memberController.updateMemberData(member);
    memberController.getMember(userId: member.userId, onError: (msg) {});
  }
  if (memberController.member != null) {
    GoogleAnalayticsClass.updateGoogleAnalaytics(
        StringConstants.appOpenEvent, {});
  }
}

Future<void> appInitializer() async {
  try {
    CustomLogger.debug("init --> ${DateTime.now()}");

    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
    await analytics.setAnalyticsCollectionEnabled(true);
    FirebaseAnalyticsObserver(analytics: analytics);
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

    ServiceApi().getIpAddress();
    CustomLogger.debug("ip --> ${DateTime.now()}");
    final CartController cartController = Get.find();
    CustomLogger.debug("CART INTI --> ${DateTime.now()}");

    CustomLogger.debug("firebase done --> ${DateTime.now()}");
    await initData();
    CustomLogger.debug("init done --> ${DateTime.now()}");
    await initateAdEnable();
    CustomLogger.debug("ad enable done --> ${DateTime.now()}");
    await initAppsFlyer();
    CustomLogger.debug("appsflyer done --> ${DateTime.now()}");
    await LookUpRepo().getAllLookups();
    CustomLogger.debug("lookup done --> ${DateTime.now()}");
    final package = await PackageInfo.fromPlatform();
    final MainPageController mainPageController = Get.find();
   await mainPageController.checkAddressFeatureAvailability();
    mainPageController.setAppVersion =
        "${package.version}+${package.buildNumber}";
    StringConstants.appName = package.appName;
    CustomLogger.debug("package done --> ${DateTime.now()}");
    final PushNotificationsApi notificationsApi = Get.find();
    await notificationsApi.initNotifications();
    CustomLogger.debug("NOTIFICATIONS done --> ${DateTime.now()}");
    // mainPageController.checkAddressFeatureAvailability();
    mainPageController.systemConfigFn(module: Routes.splashScreen);
    cartController.checkOnlinePayment();
  } catch (e) {
    CustomLogger.error("error from the appInitializer $e");
  }
}

void resetAppState() {
  final ProductController productController = Get.find();
  final AddressController addressController = Get.find();
  final MemberController memberController = Get.find();
  final NotificationController notificationController = Get.find();
  final CartController cartController = Get.find();
  final MainPageController mainPageController = Get.find();

  addressController.resetController();
  productController.resetController();
  memberController.resetController();
  cartController.resetController();
  mainPageController.resetController();
  notificationController.resetController();
}

Future<InitPageNavigation> getUserPrefInitializer() async {
  final EncryptedSharedPreferencesAsync prefs = Get.find();

  final user = await prefs.getString(StringConstants.member);
  final noMember = await prefs.getString(StringConstants.noMember);

  if (user != null && user.isNotEmpty ||
      noMember == StringConstants.skipSelection) {
    return InitPageNavigation.homePage;
  }

  if (noMember == StringConstants.visited) {
    return InitPageNavigation.loginPage;
  }

  return InitPageNavigation.onboardPage;
}
