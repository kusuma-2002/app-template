/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `NoInternetPage` widget checks for an active internet connection and displays a message if the device is offline.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../constants/color_constants.dart';
import '../../../controller/network_controller.dart';
import '../../../utils/custom_logger.dart';
import '../widgets/custom_snackbar.dart';
import 'background_screen.dart';

class NoInternetPage extends StatelessWidget {
  const NoInternetPage({super.key});

  // Future<bool> checkInternetStatus() async {
  //   try {
  //     final status = await InternetConnection().hasInternetAccess;
  //     if (!status) {
  //       overlaySnackBar(
  //           message: "you are still offline. please try again", error: true);
  //       // customSnackBar(
  //       //     title: "No Internet",
  //       //     message: "you are still offline. please try again",
  //       //     error: true);
  //     }
  //     return status;
  //   } catch (e) {
  //     return false;
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final NetworkController networkController = Get.find();
    networkController.internetListener();

    CustomLogger.info("<<<< came to internet page --->");

    CustomLogger.debug(networkController.noIntFromBeg);

    return WillPopScope(
      onWillPop: () => networkController.checkInternetStatus(
          onError: (msg) => overlaySnackBar(message: msg, error: true)),
      child: Backgroundscreen(
        page: Scaffold(
            body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.r),
          child: RefreshIndicator.adaptive(
            displacement: 50.r,
            edgeOffset: 0.r,
            color: ColorConstants.primaryColor,
            onRefresh: () async {
              final status = await networkController.checkInternetStatus(
                  onError: (msg) => overlaySnackBar(message: msg, error: true));
              if (status) {
                Get.back();
              }
            },
            child: ListView(
              children: [
                SizedBox(height: 0.18.sh),
                Image.asset("lib/assets/images/minimalist/no-signal.png",
                    height: 120.r, width: 120.r, fit: BoxFit.contain),
                Padding(
                    padding: EdgeInsets.only(top: 5.r, bottom: 12.r),
                    child: Text("Oops, no internet",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: ColorConstants.bigTextColor,
                            // Colors.black,{kusuma}
                            fontSize: 32.r,
                            fontWeight: FontWeight.w600))),
                Text(
                    "It looks like you're offline. Please check your internet connection and refresh page.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: ColorConstants.bigTextColor,
                        //  Colors.black,{kusuma}
                        fontSize: 18.r,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        )),
      ),
    );
  }
}
