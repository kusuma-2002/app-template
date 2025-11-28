/// Company: AppifyRetail.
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
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
// import 'package:new_big_boss/utils/mini_func.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../background_screen.dart';

class SuccessPage extends GetView<CartController> {
  final String deliveryDate;
  final int orderId;
  const SuccessPage(
      {super.key, required this.deliveryDate, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        appBar: customAppBar(context),
        body: Stack(
          children: [
            Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                top: 10,
                child: LottieBuilder.asset(
                  "lib/assets/lottie/coffeti.json",
                  repeat: false,
                )),
            ListView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              children: [
                titleText("Order Placed", context),
                const SizedBox(height: 40),
                Image.asset(
                  "lib/assets/icons/minimalist/Checked.png",
                  height: 80,
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                          text: "Hurray! Your ",
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                  color: ColorConstants.primaryTextColor,
                                  fontSize: 28,
                                  height: 1.4),
                          children: const [
                            TextSpan(
                                text: "Order ",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextSpan(text: "has been "),
                            TextSpan(
                                text: "Placed",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ])),
                ),
                if (deliveryDate.trim().isNotEmpty)
                  Text("Expected Delivery Date : $deliveryDate",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: ColorConstants.greenColor,
                          letterSpacing: 0.4)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: customOutlineButton(
                      text: "Download Invoice",
                      outlineColor: ColorConstants.invoiceColor,
                      onTap: () => overlayLoading(controller.showInvoice(
                          orderId: orderId,
                          onSuccess: (msg) => overlaySnackBar(message: msg),
                          // onSuccess: (){},
                          onError: (msg) =>
                              overlaySnackBar(message: msg, error: true)))),
                ),
                customElevatedButton(
                    text: "Continue Shopping",
                    onTap: () {
                      Get.back();
                    },
                    isTextBold: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
