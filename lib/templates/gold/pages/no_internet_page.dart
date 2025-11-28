import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:new_big_boss/templates/gold/background_screen.dart';
import 'package:new_big_boss/templates/gold/widgets/cutom_snackbar.dart';
import '../../../constants/color_constants.dart';
import '../../../controller/network_controller.dart';
import '../../../utils/custom_logger.dart';

class NoInternetPage extends StatelessWidget {
  const NoInternetPage({super.key});

  Future<bool> checkInternetStatus() async {
    try {
      final status = await InternetConnection().hasInternetAccess;
      if (!status) {
        overlaySnackBar(
            message: "you are still offline. please try again", error: true);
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

  @override
  Widget build(BuildContext context) {
    final NetworkController networkController = Get.find();
    networkController.internetListener();

    CustomLogger.info("<<<< came to internet page --->");

    CustomLogger.debug(networkController.noIntFromBeg);

    return WillPopScope(
      onWillPop: checkInternetStatus,
      child: Backgroundscreen(
        page: Scaffold(
            backgroundColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT4.darkGold
                : ColorConstantsdarkThemeT4.darkGold,
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 20.r),
              child: RefreshIndicator.adaptive(
                displacement: 50.r,
                edgeOffset: 0.r,
                color: ColorConstantsThemeT4.primaryColorTop,
                onRefresh: () async {
                  final status = await checkInternetStatus();
                  if (status) {
                    Get.back();
                  }
                },
                child: ListView(
                  children: [
                    SvgPicture.asset(
                      "lib/assets/icons/gold/internet.svg",
                    ),
                    Padding(
                        padding: EdgeInsets.only(
                          top: 25.r,
                        ),
                        child: Text("Oops! No internet connection",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT4.backgroundColor
                                    : ColorConstantsdarkThemeT4.textPrimary,
                                fontFamily: "Montserrat Italic",
                                fontSize: 18.r,
                                fontWeight: FontWeight.w700))),
                    Text("Hang tight or check your network.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT4.backgroundColor
                                    : ColorConstantsdarkThemeT4.textPrimary,
                            fontFamily: "Montserrat Italic",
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
