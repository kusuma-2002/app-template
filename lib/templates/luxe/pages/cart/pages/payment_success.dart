import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/mini_widget.dart';
import '../../home/home_page.dart';

class SuccessPage extends GetView<CartController> {
  // final bool showProgressBar;
  // final int currentStep;
  // final int totalSteps;

  const SuccessPage({
    super.key,
    // this.showProgressBar = true,
    // this.currentStep = 3,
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
                        EdgeInsets.symmetric(horizontal: 27.w, vertical: 20.h),
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: Image.asset(
                          "lib/assets/images/luxe/payment_success.png",
                          height: 100.h,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Text(
                            //   'Yay! Payment successful',
                            //   style: TextStyle(
                            //     color: ColorConstantsThemeT3.primaryColor,
                            //     fontWeight: FontWeight.w600,
                            //     fontFamily: "Lato Italic",
                            //     fontSize: 18.r,
                            //   ),
                            // ),
                            Text(
                              'Your order has been successfully placed. We’ll keep you posted!',
                              style: TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 18.r,
                                fontFamily: "Lato Italic",
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 30.h),
                            customOutlineButton(
                              text: "Continue shopping",
                              onTap: () {
                                Get.offAll(() => HomePage());
                              },
                              outlineColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.primaryColor
                                  : ColorConstantsdarkThemeT3.primaryColor,
                            ),
                          ],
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
