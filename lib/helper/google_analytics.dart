// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This code logs events to Google Analytics and AppsFlyer with the provided event name and values.
// It makes sure analytics is enabled before sending the event.

// Modifications:

import '../utils/custom_logger.dart';
import 'appsflyer_sdk.dart';

class GoogleAnalayticsClass {
//  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
//  static FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(analytics: analytics);

  static Future<void> updateGoogleAnalaytics(
      String eventName, Map<String, dynamic> val) async {
    try {
      // final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
      // await analytics.setAnalyticsCollectionEnabled(true);

      CustomLogger.info(
          "<<<<<< <<<<<<<<< event name : $eventName >>>>>>> value : $val >>>>>>");
      // await analytics.logEvent(
      //   name: eventName,
      //   // parameters: val
      // );
      await appsFlyerLogEvent(eventName, val);
    } catch (e) {
      CustomLogger.error(e);
    }
  }
}
