/// Company: AppifyRetail.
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
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../utils/modal_sheets.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../background_screen.dart';

class PayementFailPage extends GetView<CartController> {
  final bool isBuyNow;
  const PayementFailPage({super.key, required this.isBuyNow});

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
              actions: [accountButton()],
            ),
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 27.r),
              children: [
                Text("Payment failed",
                    style: TextStyle(
                        color: ColorConstants.redDark.withOpacity(0.85),
                        fontSize: 32.r)),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.r),
                  child: Image.asset("lib/assets/icons/minimalist/cross.png",
                      height: 80.r),
                ),
                Text(
                    "Please retry payment again or choose for cash on delivery to proceed",
                    style: TextStyle(
                        fontSize: 16.r,
                        fontWeight: FontWeight.w500,
                        color: ColorConstants.bigTextColor
                        // color: Colors.black
                        )),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.r),
                  child: Semantics(
                    enabled: true,
                    child: customOutlineButton(
                        text: 'Retry payment',
                        outlineColor: ColorConstants.primaryTextColor,
                        onTap: () => Get.back()),
                  ),
                ),
                customElevatedButton(
                    text: 'Cash on delivery',
                    onTap: () => pageLoading(
                        context,
                        controller.initCod(
                            isBuyNow: isBuyNow,
                            onError: (msg) =>
                                overlaySnackBar(message: msg, error: true)))),
              ],
            ),
          ),
        ));
  }
}
