// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// It manages push notifications,showing alerts and directing users to the right page when they receive a notification.
// It also handles background messages and updates the notification count.

// Modifications:

import 'dart:convert';
import 'package:encrypt_shared_preferences/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import '../../constants/string_constants.dart';
import '../../controller/member_controller.dart';
import '../../controller/notification_controller.dart';
import '../../utils/custom_logger.dart';
import '../../utils/routes.dart';


Future<void> handleBgMessage(RemoteMessage message) async {
  try {
    CustomLogger.debug("title : ${message.notification?.title}");

    CustomLogger.debug("data : ${message.data}");

    CustomLogger.debug("body : ${message.notification?.body}");

    CustomLogger.debug(message.notification!.android?.count);

    CustomLogger.debug(message.notification!.apple?.badge);

    CustomLogger.debug(message.notification!.apple?.sound);
    // FlutterAppBadger.updateBadgeCount(message.notification!.android?.count ?? 1);
  } catch (e) {
    CustomLogger.error(e);
  }
}

class PushNotificationsApi extends GetxService {
  final _fireMessage = FirebaseMessaging.instance;
  // int totalNotification  = 0;

  final _androidChannel = const AndroidNotificationChannel(
      "high_importance_channel", "High Importance Notifications",
      importance: Importance.defaultImportance,
      description: "This channel is used for important notifications.");

  final _localNotifications = FlutterLocalNotificationsPlugin();

  Future<void> initNotifications() async {
    try {
      await _fireMessage.requestPermission();
      final fireToken = await _fireMessage.getToken();
      final MemberController memberController = Get.find();
      final EncryptedSharedPreferencesAsync prefs = Get.find();
      final NotificationController notificationController = Get.find();

      CustomLogger.info("<<< -- firebase token --- >>>");
      CustomLogger.debug(fireToken);
      CustomLogger.info("<<< -- firebase token --- >>>");
      final user = await prefs.getString(StringConstants.member);
      if (user != null && user.isNotEmpty && fireToken != null) {
        if (fireToken != memberController.member!.token) {
          memberController.updateFireToken(fireToken, true);
        }
        await notificationController.getNotificationCount(module: Routes.splashScreen);
      }
      // await notificationController.getNotificationCount(module: Routes.splashScreen);
      setPushNotificationsListeners();
      initLocalNotifications();
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> initLocalNotifications() async {
    try {
      //  const android = AndroidInitializationSettings("@mipmap/launcher_icon");
      const android = AndroidInitializationSettings("@drawable/ic_launcher");
      const settings = InitializationSettings(android: android);
      await _localNotifications.initialize(settings,
          onDidReceiveNotificationResponse: ((notification) {
        CustomLogger.debug(notification.id);

        CustomLogger.debug(notification.actionId);

        CustomLogger.debug(notification.notificationResponseType.index);

        CustomLogger.debug(notification.payload);
        if (notification.payload != null) {
          final msg =  RemoteMessage.fromMap(jsonDecode(notification.payload ?? '{}'));
          handleMessage(msg);
        }
      }));

      final platform =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await platform?.createNotificationChannel(_androidChannel);
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  void handleMessage(RemoteMessage? message) {
    if (message == null) return;
    final MemberController memberController = Get.find();
    if (memberController.member != null) {
      Get.toNamed(Routes.notificationPage);
      return;
    }

    Get.toNamed(Routes.loginPage);
  }

  Future<void> setPushNotificationsListeners() async {
    try {
      await _fireMessage.setForegroundNotificationPresentationOptions(
          alert: true, badge: false, sound: true);
      _fireMessage.getInitialMessage().then(handleMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);
      FirebaseMessaging.onBackgroundMessage(handleBgMessage);
      FirebaseMessaging.onMessage.listen((event) {
        final notification = event.notification;

        if (notification == null) return;

        CustomLogger.debug(notification.android?.count);

        CustomLogger.debug(notification.apple?.badge);
        // FlutterAppBadger.updateBadgeCount(int.parse(notification.apple?.badge ?? '2' ) );
        // FlutterAppBadger.updateBadgeCount(notification.android?.count ?? 1);
        _localNotifications.show(
            notification.hashCode,
            notification.title,
            notification.body,
            NotificationDetails(
                android: AndroidNotificationDetails(
                  _androidChannel.id,
                  _androidChannel.name,
                  channelDescription: _androidChannel.description,
                  icon: "@drawable/ic_launcher",
                ),
                iOS: const DarwinNotificationDetails(
                  // badgeNumber: int.parse(notification.apple?.badge ?? '2' ),
                  presentBadge: false,
                  presentSound: true,
                  // subtitle: "Testing notitifications ...",
                )),
            payload: jsonEncode(event.toMap()));
      });
    } catch (e) {
      CustomLogger.error(e);
    }
  }


}
