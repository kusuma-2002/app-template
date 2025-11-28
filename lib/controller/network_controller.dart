// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The NetworkController checks if the device is connected to the internet.
// It shows a "no internet" page when there's no connection and goes back to the previous page when the connection is restored.

// Modifications:

import 'dart:async';
import 'package:get/get.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import '../utils/custom_logger.dart';
import '../helper/dependencies.dart';
import '../utils/routes.dart';

class NetworkController extends GetxController implements GetxService {
  StreamSubscription? connectionStream;
  bool noIntFromBeg = false;
  final RxBool _isConnected = true.obs;
  bool get isConnected => _isConnected.value;

  @override
  void onInit() {
    super.onInit();

    _initConnectivityListener();
  }
  Future<bool> checkInternetStatus({required Function onError}) async {
    try {
      final status = await InternetConnection().hasInternetAccess;
      if (!status) {
        onError("you are still offline. please try again");
        // customSnackBar(
        //     title: "No Internet",
        //     message: "you are still offline. please try again",
        //     error: true);
      }
      return status;
    } catch (e) {
      return false;
    }
  }

  Future<void> _initConnectivityListener() async {
    _isConnected.value = await InternetConnection().hasInternetAccess;
    CustomLogger.debug("Initial internet connection: ${_isConnected.value}");

    internetListener();
  }

  Future<void> activeConnectionFn() async {
    CustomLogger.debug(
        "activeConnectionFn called, noIntFromBeg: $noIntFromBeg");
    try {
      if (noIntFromBeg) {
        CustomLogger.debug("Handling recovery from no internet at startup");
        update();
        await appInitializer();
        Get.back();
        Get.toNamed(Routes.splashPage);
        noIntFromBeg = false;
      } else {
        CustomLogger.debug("Handling recovery from temporary internet loss");

        if (Get.currentRoute == Routes.noInternetPage) {
          Get.back();
        }
      }
    } catch (e) {
      CustomLogger.error("Error in activeConnectionFn: $e");
    }
  }

  void internetListener() {
    if (connectionStream != null) {
      CustomLogger.debug("Internet listener already initialized");
      return;
    }

    CustomLogger.debug("Setting up internet connection listener");
    CustomLogger.debug("Current route: ${Get.currentRoute}");

    connectionStream =
        InternetConnection().onStatusChange.listen((internetStatus) {
      CustomLogger.info(
          "<--- connection status has been changed to $internetStatus --->");
      CustomLogger.debug("Current route: ${Get.currentRoute}");

      if (internetStatus == InternetStatus.disconnected) {
        _isConnected.value = false;

        if (Get.currentRoute == Routes.noInternetPage) {
          CustomLogger.debug("Already on no internet page, no action needed");
          return;
        }

        CustomLogger.debug(
            "Connection lost, waiting to confirm before showing no internet page");
        Future.delayed(const Duration(seconds: 2), () async {
          final hasIntAccess = await InternetConnection().hasInternetAccess;
          CustomLogger.debug("Re-checking internet after delay: $hasIntAccess");

          if (!hasIntAccess) {
            CustomLogger.debug(
                "No internet confirmed, navigating to no internet page");
            Get.toNamed(Routes.noInternetPage);
          } else {
            CustomLogger.debug("Internet reconnected during delay check");
            _isConnected.value = true;
          }
        });
      } else if (internetStatus == InternetStatus.connected) {
        _isConnected.value = true;
        CustomLogger.debug("Internet connection restored");

        if (Get.currentRoute == Routes.noInternetPage) {
          CustomLogger.debug("On no internet page, calling activeConnectionFn");
          activeConnectionFn();
        }
      }
    });

    CustomLogger.debug("Internet listener set up successfully");
  }

  Future<bool> checkConnectionAndNavigate() async {
    final hasInternet = await InternetConnection().hasInternetAccess;
    CustomLogger.debug("Manual connection check: $hasInternet");
    _isConnected.value = hasInternet;

    if (!hasInternet && Get.currentRoute != Routes.noInternetPage) {
      CustomLogger.debug("Manually navigating to no internet page");
      Get.toNamed(Routes.noInternetPage);
      return false;
    }
    return hasInternet;
  }

  @override
  void onClose() {
    CustomLogger.debug("NetworkController being closed, canceling stream");
    connectionStream?.cancel();
    super.onClose();
  }
}
