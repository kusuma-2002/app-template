import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import '../../../constants/color_constants.dart';
import '../../../controller/network_controller.dart';
import '../../../utils/custom_logger.dart';
import '../widgets/custom_snackbar.dart';

class NoInternetPage extends StatelessWidget {
  const NoInternetPage({super.key});

  Future<bool> checkInternetStatus() async {
    try {
      final status = await InternetConnection().hasInternetAccess;
      if (!status) {
        overlaySnackBar(
            message: "you are still offline. please try again", error: true);
      }
      return status;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final NetworkController networkController = Get.find();
    networkController.internetListener();

    CustomLogger.info("<<<< came to internet page --->");

    CustomLogger.debug(networkController.noIntFromBeg);

    return WillPopScope(
      onWillPop: checkInternetStatus,
      child: Scaffold(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.disabledColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 130.h),
            child: RefreshIndicator.adaptive(
              displacement: 50.r,
              edgeOffset: 0.r,
              color: ColorConstantsThemeT3.primaryColor,
              onRefresh: () async {
                final status = await checkInternetStatus();
                if (status) {
                  Get.back();
                }
              },
              child: ListView(
                children: [
                  SvgPicture.asset(
                    "lib/assets/images/luxe/no-internet.svg",
                  ),
                  Padding(
                      padding: EdgeInsets.only(
                        top: 30.h,
                      ),
                      child: Text("Oops! No Internet",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.primaryColor
                                  : ColorConstantsdarkThemeT3.primaryColor,
                              fontFamily: "Lato",
                              fontSize: 18.r,
                              fontWeight: FontWeight.w700))),
                  Text("Hang tight or check your network.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                          fontFamily: "Lato",
                          fontSize: 18.r,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          )),
    );
  }
}
