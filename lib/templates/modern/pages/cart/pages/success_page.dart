/// Company: ThreadNest Fashions.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The SuccessPage displays a confirmation message with a celebratory confetti animation and an expected delivery date.
/// Users can download the invoice or continue shopping.
/// The page handles errors when fetching the invoice and shows a custom error message if needed.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/mini_widget.dart';

class SuccessPage extends GetView<CartController> {
  const SuccessPage({
    super.key,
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
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding:
                        EdgeInsets.symmetric(horizontal: 27.r, vertical: 15.r),
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.r),
                        child: Image.asset(
                            Theme.of(context).brightness == Brightness.light
                                ? "lib/assets/images/modern/Vecto.png"
                                : "lib/assets/images/modern/paydark.png",
                            height: 100.r),
                      ),
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              textAlign: TextAlign.center,
                              'Your order has been successfully placed',
                              style: TextStyle(
                                color: ColorConstantsTheme.primaryColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 18.r,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            Text(
                              'We’ll keep you posted!',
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
