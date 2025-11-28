import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/mini_widget.dart';

class PayementFailPage extends GetView<CartController> {
  final bool isBuyNow;
  final VoidCallback onRetry;
  // final bool showProgressBar;
  // final int currentStep;
  // final int totalSteps;

  const PayementFailPage({
    super.key,
    required this.isBuyNow,
    required this.onRetry,
    // this.showProgressBar = true,
    // this.currentStep = 2,
    // this.totalSteps = 3,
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
          body: Padding(
            padding: EdgeInsets.only(top: 60.h),
            child: Column(
              children: [
                // if (showProgressBar)
                //   _buildOrderProgressIndicator(
                //     context: context,
                //     currentStep: currentStep,
                //     totalSteps: totalSteps,
                //   ),
                Expanded(
                  child: ListView(
                    padding:
                        EdgeInsets.symmetric(horizontal: 27.w, vertical: 15.h),
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: Image.asset(
                          "lib/assets/images/luxe/payment_failed.png",
                          height: 100.h,
                        ),
                      ),
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Uh-oh! Payment didn’t go through',
                              style: TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.deleteIconColor
                                    : ColorConstantsdarkThemeT3.deleteIconColor,
                                fontWeight: FontWeight.w700,
                                fontFamily: "Lato Italic",
                                fontSize: 17.r,
                              ),
                            ),
                            Text(
                              'Try again in a moment.\nIf money was debited, it’ll be refunded shortly',
                              style: TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                                fontWeight: FontWeight.w300,
                                fontSize: 17.r,
                                fontFamily: "Lato Italic",
                              ),
                              textAlign: TextAlign.center,
                            )
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: Semantics(
                          enabled: true,
                          child: customElevatedButton(
                              backColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.primaryColor
                                  : ColorConstantsdarkThemeT3.primaryColor,
                              text: 'Retry payment',
                              textColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.backgroundBoxColor
                                  : ColorConstantsdarkThemeT3
                                      .backgroundBoxColor,
                              onTap: () => Get.back()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
          ? ColorConstantsThemeT3.disabledColor.withOpacity(0.2)
          : ColorConstantsdarkThemeT3.primartdarkColor,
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
                        ? ColorConstantsThemeT3.disabledColor
                        : ColorConstantsdarkThemeT3.backgroundBoxColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorConstantsThemeT3.primaryColor,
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
