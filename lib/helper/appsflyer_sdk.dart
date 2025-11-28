// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This code tracks app installs and events using AppsFlyer and handles push notification tokens with Firebase.
// It updates the token and logs important events for the app.

// Modifications:

import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../constants/num_constants.dart';
import '../constants/string_constants.dart';
import '../utils/custom_logger.dart';
import 'google_analytics.dart';

AppsFlyerOptions appsFlyerOptions = AppsFlyerOptions(
  afDevKey: StringConstants.appsFlyerDEVkey,
  appId: NumConstants.appID.toString(),
  showDebug: false,
  // timeToWaitForATTUserAuthorization: 50, // for iOS 14.5
  // appInviteOneLink: oneLinkID, // Optional field
  // disableAdvertisingIdentifier: false, // Optional field
  // disableCollectASA: false // Optional field
);

AppsflyerSdk _appsflyerSdk = AppsflyerSdk(appsFlyerOptions);

Future<void> initAppsFlyer() async {
  await _appsflyerSdk.initSdk(
    registerConversionDataCallback: true,
    registerOnAppOpenAttributionCallback: true,
    registerOnDeepLinkingCallback: true,
  );

  _appsflyerSdk.onAppOpenAttribution((res) {
    CustomLogger.debug("onAppOpenAttribution res: $res");
  });

  _appsflyerSdk.onInstallConversionData((res) {
    CustomLogger.debug(res["payload"]["is_first_launch"]);
    if (res["payload"]["is_first_launch"]) {
      GoogleAnalayticsClass.updateGoogleAnalaytics(
          StringConstants.newInstallEvent, {});
      updateAppsFlyrFCMToken();
    }
    CustomLogger.debug("onInstallConversionData res: $res");
  });

  fireTokenListener();
}

Future<void> updateAppsFlyrFCMToken() async {
  try {
    final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
    final token = await firebaseMessaging.getToken();
    if (token != null) {
      _appsflyerSdk.updateServerUninstallToken(token);
    }
  } catch (e) {
    CustomLogger.error(e);
  }
}

void fireTokenListener() {
  final fireMessage = FirebaseMessaging.instance;
  fireMessage.onTokenRefresh.listen((token) {
    CustomLogger.debug({token});
    updateAppsFlyrFCMToken();
  });
}

Future appsFlyerLogEvent(String eventName, Map? eventValues) async {
  bool? result;
  try {
    result = await _appsflyerSdk.logEvent(eventName, eventValues);
    CustomLogger.debug("Result logEvent: $result");
  } on Exception catch (e) {
    CustomLogger.error(e);
  }
}
