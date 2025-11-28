/// Company: ThreadNest Fashions.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The PaymentFailPage displays a message when the payment fails.
/// It offers the user two options: retry the payment or select cash on delivery.
/// If cash on delivery is chosen, it updates the order details and proceeds.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/background_screen.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/modal_sheets.dart';

class PayementFailPage extends GetView<CartController> {
  final bool isBuyNow;
  final VoidCallback onRetry;
  final bool showProgressBar;
  final int currentStep;
  final int totalSteps;
  const PayementFailPage({
    super.key,
    required this.isBuyNow,
    required this.onRetry,
    this.showProgressBar = true,
    this.currentStep = 2,
    this.totalSteps = 3,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Future.delayed(const Duration(milliseconds: 600),
              () => FocusScope.of(context).unfocus());
          return true;
        },
        child: Backgroundscreen(
          page: Scaffold(
            appBar: AppBar(
              leading: customBackButton(context),
              // actions: [accountButton()],
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding:
                        EdgeInsets.symmetric(horizontal: 27.r, vertical: 15.r),
                    children: [
                      // Text("Payment failed",
                      //     style: TextStyle(
                      //         color: ColorConstants.redDark.withOpacity(0.85),
                      //         fontSize: 32.r)),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.r),
                        child: Image.asset(
                            Theme.of(context).brightness == Brightness.light
                                ? "lib/assets/images/modern/Vector.png"
                                : "lib/assets/images/modern/paydark.png",
                            height: 100.r),
                      ),
                      // Text(
                      //     "Please retry payment again or choose for cash on delivery to proceed",
                      //     style: TextStyle(
                      //         fontSize: 16.r,
                      //         fontWeight: FontWeight.w500,
                      //         color: Colors.black)),
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Uh-oh! Payment didn’t go through',
                              style: TextStyle(
                                color: const Color.fromRGBO(225, 27, 27, 1),
                                fontWeight: FontWeight.w700,
                                fontSize: 18.r,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            Text(
                              'Try again in a moment.\n If money was debited, it’ll be refunded shortly',
                              style: TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                                fontWeight: FontWeight.w400,
                                fontSize: 18.r,
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            )
                          ],
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.r),
                        child: Semantics(
                          enabled: true,
                          child: customElevatedButton(
                              text: 'Retry payment',
                              // outlineColor: ColorConstantsTheme.primaryColor,
                              onTap: () => Get.back()),
                        ),
                      ),
                      // customElevatedButton(
                      //     text: 'Cash on delivery',
                      //     onTap: () => pageLoading(
                      //         context,
                      //         controller.initCod(
                      //             isBuyNow: isBuyNow,
                      //             onError: (msg) =>
                      //                 overlaySnackBar(message: msg, error: true)))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Widget _buildOrderProgressIndicator({
    required BuildContext context,
    required int currentStep,
    required int totalSteps,
  }) {
    double progress = currentStep / totalSteps;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      color: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsTheme.disabledColor.withOpacity(0.2)
          : ColorConstantsdarkTheme.primaryColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor:
                    Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.disabledColor
                        : ColorConstantsdarkTheme.backgroundBoxColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorConstantsTheme.primaryColor,
                ),
                minHeight: 4.w,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            'Step $currentStep/$totalSteps',
            style: const TextStyle(
              fontFamily: "Lato",
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
