/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The OrderStepperWidget guides users through the order confirmation process, allowing them to select a delivery address, add delivery instructions
///  choose a payment method (online or cash on delivery), and view the expected delivery date and amount payable.
///  The amount payable is displayed, and a "Proceed to Payment" button is provided for users to finalize the transaction.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/cart/pages/payement_fail_page.dart';
// import 'package:new_big_boss/templates/base/pages/cart/pages/success_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../../../helper/google_analytics.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../address/address_page.dart';
import '../pages/payement_fail_page.dart';
import '../pages/success_page.dart';
import 'bill_details.dart';
import 'order_address.dart';
import 'reciever_info.dart';

// 4622-9431-2614-6407
class OrderStepperWidget extends GetView<CartController> {
  final bool isBuyNow;
  const OrderStepperWidget({super.key, required this.isBuyNow});

  // final TextEditingController instrController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final MainPageController mainPageController = Get.find();
    final TextEditingController instrController = TextEditingController();
    Widget customTitle(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Semantics(
          enabled: true,
          child: Text(text,
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 17.r,
                  color: ColorConstants.bigTextColor,
                  letterSpacing: 0.3.r)),
        ));

    Widget paymentMethod() {
      Widget paymentTile(bool isOnline) {
        return RadioListTile(
            dense: true,
            splashRadius: 5.r,
            contentPadding: EdgeInsets.zero,
            groupValue: controller.isOnlinePayment.value,
            activeColor: ColorConstants.primaryTextColor,
            value: isOnline,
            controlAffinity: ListTileControlAffinity.leading,
            title: Semantics(
              enabled: true,
              child: RichText(
                text: TextSpan(
                    text: isOnline ? "Online Payment" : "Cash on delivery",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 15.r, fontWeight: FontWeight.w600),
                    children: [
                      TextSpan(
                          text: isOnline
                              ? "\n(UPI, Netbanking, Cards, Wallets...)"
                              : "",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  fontSize: 11.r, fontWeight: FontWeight.w400))
                    ]),
                // maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            onChanged: (v) {
              if (v != null) {
                Get.showOverlay(
                    opacity: 0.3,
                    loadingWidget: customLoading(),
                    asyncFunction: () async {
                      controller.isOnlinePayment.value = v;
                      await controller.updateDeliveryCharges(
                          isBuyNow: isBuyNow,
                          isOnlinePayment: controller.isOnlinePayment.value,
                          onError: (msg) =>
                              overlaySnackBar(message: msg, error: true));
                    });
              }
            });
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          customTitle("Payment Method"),
          Obx(
            () => Container(
              margin: EdgeInsets.symmetric(vertical: 6.r),
              padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 5.r),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: ColorConstants.boxShadow,
                  // color: Colors.white
                  color: ColorConstants.boxColor),
              child: Column(children: [
                if (mainPageController.onlinePaymentType ==
                    OnlinePaymentType.yes)
                  paymentTile(true),
                paymentTile(false),
              ]),
            ),
          ),
        ],
      );
    }

    Widget instructionsText() {
      return Container(
        margin: EdgeInsets.symmetric(vertical: 6.r),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: ColorConstants.boxShadow),
        child: Container(
          padding: const EdgeInsets.only(top: 5, bottom: 10),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Semantics(
            identifier: "input_delivery_instructions",
            child: TextField(
              cursorColor: ColorConstants.primaryTextColor,
              maxLines: 3,
              maxLength: 200,
              autofocus: false,
              controller: instrController,
              textInputAction: TextInputAction.done,
              onChanged: (val) {
                String cleanedValue = val.replaceAll(RegExp(r'\s+'), ' ');
                instrController.value = TextEditingValue(
                  text: cleanedValue,
                  selection:
                      TextSelection.collapsed(offset: cleanedValue.length),
                );
                controller.deliveryInstructions = cleanedValue;
              },
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: ColorConstants.isDark
                      ? ColorConstants.boxColor
                      : ColorConstants.bigTextColor,
                  height: 1.1.r,
                  letterSpacing: 0.23.r,
                  fontSize: 14.r),
              decoration: InputDecoration(
                  // suffixIcon: Icon(Icons.add , color: ColorConstants.primaryLightColor) ,
                  fillColor: ColorConstants.isDark
                      ? ColorConstants.backgroundBoxColor
                      : ColorConstants.boxColor,
                  filled: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  hintText: "Delivery Instructions",
                  hintStyle: TextStyle(
                      color: ColorConstants.textNeutral,
                      fontWeight: FontWeight.w400,
                      fontSize: 13.r),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none)),
            ),
          ),
        ),
      );
    }

    Widget deliveryDate() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Obx(
          () => Semantics(
            enabled: true,
            child: RichText(
                text: TextSpan(
                    text: controller.etd.value.isEmpty
                        ? "Delivery details will be updated as soon as the vendor confirms your order"
                        : "We will let you know delivery details or the items will be delivered to you on ",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        // color: Colors.black87,
                        color: ColorConstants.bigTextColor,
                        letterSpacing: 0.3.r,
                        height: 1.15.r,
                        fontSize: 14.r),
                    children: [
                  TextSpan(
                      text: controller.etd.value,
                      style: TextStyle(
                          color: ColorConstants.greenColor,
                          fontWeight: FontWeight.bold))
                ])),
          ),
        ),
      );
    }

    Widget paymentWidget() {
      return FutureBuilder(
          future: controller.paymentProcessing(
              isBuyNow: isBuyNow,
              onError: (msg) => overlaySnackBar(message: msg, error: true)),
          builder: (_, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return shimmerElement(width: double.maxFinite, height: 100.r);
            } else if (snapshot.hasError) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 20.r),
                child: Text(snapshot.error.toString(),
                    style: TextStyle(
                        fontSize: 13.r,
                        fontWeight: FontWeight.w700,
                        color: ColorConstants.bigTextColor
                        // color: Colors.black
                        )),
              );
            }

            final isAvailNow = snapshot.data;
            if (isAvailNow == false) {
              return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.r),
                  child: Text(
                      "No Delivery partner is currently availabe now for this location. please try different destination",
                      style: TextStyle(
                          fontSize: 13.r,
                          fontWeight: FontWeight.bold,
                          color: ColorConstants.redDark,
                          height: 1.3.r)));
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                paymentMethod(),
                SizedBox(height: 15.r),
                customTitle("Expected Delivery"),
                deliveryDate(),
                SizedBox(height: 15.r),
                if(controller.shippingCost.value > 0)
                customTitle("Amount Payable"),
                Padding(
                  padding: EdgeInsets.only(bottom: 20.r),
                  child: GetBuilder<CartController>(
                      id: 'selected-add',
                      builder: (_) {
                        return BillDetails(isBuyNow: isBuyNow);
                      }),
                ),
                customElevatedButton(
                    text: "Proceed to Payment",
                    onTap: () {
                      GoogleAnalayticsClass.updateGoogleAnalaytics(
                          StringConstants.beginCheckOut, {});
                      overlayLoading(controller.createOrder(
                          isBuyNow: isBuyNow,
                          onError: (msg) =>
                              overlaySnackBar(message: msg, error: true),
                          onPaymentFailure: () => Get.to(
                              () => PayementFailPage(isBuyNow: isBuyNow)),
                          onSuccess: (
                              {required String deliveryDate,
                              required int orderId}) {
                            Get.until((route) => route.isFirst);
                            Future.delayed(
                                const Duration(milliseconds: 100),
                                () => Get.to(() => SuccessPage(
                                    deliveryDate: deliveryDate,
                                    orderId: orderId)));
                          }));
                    }),
              ],
            );
          });
    }

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20.r),
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 22.r),
          child: titleText("Order Confirmation", context),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            customTitle("Delivery Address"),
            GestureDetector(
                onTap: () {
                  controller.changedAddress = controller
                      .selectedAddress; //addressController.getAddressList.firstWhere((add) => add.isDefault == true );
                  Get.to(() => const AddressPage(isAddChange: true));
                },
                child: Semantics(
                    button: true,
                    enabled: true,
                    identifier: "btn_change_address",
                    excludeSemantics: true,
                    child: Text(
                      "Change Address",
                      style: TextStyle(
                          decoration: TextDecoration.underline,
                          color: ColorConstants.primaryColor,
                          decorationColor: ColorConstants.primaryColor,
                          fontSize: 12.r),
                    )))
          ],
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 10.r),
          child: const OrderAddress(),
        ),
        const RecieverInfo(),
        SizedBox(height: 15.r),
        customTitle("Delivery Instructions"),
        instructionsText(),
        SizedBox(height: 15.r),
        GetBuilder<CartController>(
            id: 'selected-add',
            builder: (_) {
              CustomLogger.info(
                  ">>>>> :::: checking the payment flow :::: <<<<<<");
              return paymentWidget();
            }),
        const SizedBox(height: 100),
      ],
    );
  }
}
