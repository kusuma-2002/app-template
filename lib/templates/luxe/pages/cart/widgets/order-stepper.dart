import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../helper/google_analytics.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../widgets/custom_textform_field.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../address/widgets/receiver.dart';
import '../pages/bill_details.dart';
import '../pages/payment_fail.dart';
import '../pages/payment_success.dart';
import 'payment_dropdown.dart';
import 'receiver_info.dart';

class OrderStepperWidget extends GetView<CartController> {
  final bool isBuyNow;
  final VoidCallback? onChangeAddress;
  const OrderStepperWidget(
      {super.key, required this.isBuyNow, this.onChangeAddress});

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
                  fontFamily: "Lato",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.textColor
                      : ColorConstantsdarkThemeT3.textColor,
                  letterSpacing: 0.3.r)),
        ));

    Widget paymentMethod() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => PaymentMethodDropdown(
              selectedValue: controller.isOnlinePayment.value,
              onChanged: (value) {
                if (value != null) {
                  Get.showOverlay(
                    opacity: 0.3,
                    loadingWidget: customLoading(),
                    asyncFunction: () async {
                      controller.isOnlinePayment.value = value;
                      await controller.updateDeliveryCharges(
                          isBuyNow: isBuyNow,
                          isOnlinePayment: controller.isOnlinePayment.value,
                          onError: (msg) =>
                              overlaySnackBar(message: msg, error: true));
                    },
                  );
                }
              },
              showOnlineOption:
                  mainPageController.onlinePaymentType == OnlinePaymentType.yes,
            ),
          ),
        ],
      );
    }

    Widget instructionsText() {
      return Semantics(
        identifier: "input_delivery_instructions",
        child: CustomTextFormField(
          label: "Delivery Instructions",
          isReq: false,
          autofocus: false,
          controller: instrController,
          textInputAction: TextInputAction.done,
          onChange: (val) {
            String cleanedValue = val.replaceAll(RegExp(r'\s+'), ' ');
            instrController.value = TextEditingValue(
              text: cleanedValue,
              selection: TextSelection.collapsed(offset: cleanedValue.length),
            );
            controller.deliveryInstructions = cleanedValue;
          },
          // hintText: 'Delivery Instructions',
        ),
      );
    }

    Widget deliveryDate() {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Obx(
          () => Semantics(
            enabled: true,
            child: RichText(
                text: TextSpan(
                    text: controller.etd.value.isEmpty
                        ? "Delivery details will be updated as soon as the vendor confirms your order"
                        : "We will let you know delivery details or the items will be delivered to you on ",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.textColor
                            : ColorConstantsdarkThemeT3.textColor,
                        letterSpacing: 0.3.r,
                        fontFamily: "Lato",
                        height: 1.15.h,
                        fontSize: 14.r),
                    children: [
                  TextSpan(
                      text: controller.etd.value,
                      style: TextStyle(
                          fontFamily: "Lato",
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT3.primaryColor
                                  : ColorConstantsdarkThemeT3.primaryColor,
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
              return shimmerElement(width: double.maxFinite, height: 100.h);
            } else if (snapshot.hasError) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: Text(snapshot.error.toString(),
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontSize: 13.r,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                    )),
              );
            }

            final isAvailNow = snapshot.data;
            if (isAvailNow == false) {
              return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Text(
                      "No Delivery partner is currently availabe now for this location. please try different destination",
                      style: TextStyle(
                          fontFamily: "Lato",
                          fontSize: 13.r,
                          fontWeight: FontWeight.bold,
                          color: ColorConstantsThemeT3.redDark,
                          height: 1.3.h)));
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                paymentMethod(),
                SizedBox(height: 15.h),
                customTitle("Expected Delivery"),
                deliveryDate(),
                SizedBox(height: 15.h),
                 if(controller.shippingCost.value > 0)
                customTitle("Amount Payable"),
                Padding(
                  padding: EdgeInsets.only(bottom: 10.w),
                  child: GetBuilder<CartController>(
                      id: 'selected-add',
                      builder: (_) {
                        return BillDetails(isBuyNow: isBuyNow);
                      }),
                ),
                SizedBox(height: 60.h),
              ],
            );
          });
    }

    Widget bottomPaymentBar() {
      return Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.backgroundBoxColor
                : ColorConstantsdarkThemeT3.backgroundBoxColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(
                right: 20.w, left: 20.w, top: 10.h, bottom: 30.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total price :",
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontWeight: FontWeight.w400,
                            fontSize: 14.r,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                        ),
                        Text(
                          getIndRupee(isBuyNow
                              ? controller.buyNowTotal
                              : controller.totalPrice),
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 18.r,
                            fontWeight: FontWeight.bold,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                        ),
                      ],
                    )),
                SizedBox(height: 15.h),
                customElevatedButton(
                  text: "Proceed with Payment",
                  isRounded: true,
                  textColor: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsdarkThemeT3.textColor
                      : ColorConstantsThemeT3.textColor,
                  backColor: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.primaryColor
                      : ColorConstantsdarkThemeT3.primaryColor,
                  onTap: () {
                    GoogleAnalayticsClass.updateGoogleAnalaytics(
                        StringConstants.beginCheckOut, {});
                    overlayLoading(controller.createOrder(
                      isBuyNow: isBuyNow,
                      onError: (msg) =>
                          overlaySnackBar(message: msg, error: true),
                      onPaymentFailure: () => Get.to(() => PayementFailPage(
                            isBuyNow: isBuyNow,
                            onRetry: () {},
                          )),
                      onSuccess: (
                          {required String deliveryDate,
                          required int orderId}) {
                        Get.until((route) => route.isFirst);
                        Future.delayed(const Duration(milliseconds: 100), () {
                          Get.to(() => const SuccessPage());
                        });
                      },
                    ));
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(height: 10.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  customTitle("Delivery Address"),
                  SizedBox(height: 10.h),
                  Container(
                    height: 45.h,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.primaryColor,
                      ),
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.primaryColor.withOpacity(0.05)
                          : ColorConstantsdarkThemeT3.backgroundBoxColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(8.r),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Expanded(child: OrderAddress()),
                            InkWell(
                              radius: 10,
                              borderRadius: BorderRadius.circular(12.r),
                              onTap: () {
                                controller.changedAddress =
                                    controller.selectedAddress;
                                if (onChangeAddress != null) {
                                  onChangeAddress!();
                                }
                              },
                              child: Semantics(
                                button: true,
                                enabled: true,
                                identifier: "btn_change_address",
                                excludeSemantics: true,
                                child: Text(
                                  "Change address",
                                  style: TextStyle(
                                    fontFamily: "Lato",
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? const Color(0xFF0079A6)
                                        : ColorConstantsdarkThemeT3
                                            .primaryColor,
                                    decorationColor:
                                        Theme.of(context).brightness ==
                                                Brightness.light
                                            ? const Color(0xFF0079A6)
                                            : ColorConstantsdarkThemeT3
                                                .primaryColor,
                                    fontSize: 11.r,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 15.h),
                  const RecieverInfo(),
                  SizedBox(height: 15.h),
                  instructionsText(),
                  SizedBox(height: 15.h),
                  GetBuilder<CartController>(
                    id: 'selected-add',
                    builder: (_) {
                      CustomLogger.info(
                          ">>>>> :::: checking the payment flow :::: <<<<<<");
                      return paymentWidget();
                    },
                  ),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ],
        ),
        // Positioned(
        //   top: 0,
        //   left: 0,
        //   right: 0,
        //   child: Container(
        //     padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        //     color: Theme.of(context).brightness == Brightness.light
        //         ? ColorConstantsThemeT3.disabledColor.withOpacity(0.2)
        //         : ColorConstantsdarkThemeT3.primartdarkColor,
        //     child: Row(
        //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //       children: [
        //         Expanded(
        //           child: ClipRRect(
        //             borderRadius: BorderRadius.circular(10),
        //             child: LinearProgressIndicator(
        //               value: 2 / 3,
        //               backgroundColor:
        //                   Theme.of(context).brightness == Brightness.light
        //                       ? ColorConstantsThemeT3.disabledColor
        //                       : ColorConstantsdarkThemeT3.backgroundBoxColor,
        //               valueColor: AlwaysStoppedAnimation<Color>(
        //                 ColorConstantsThemeT3.primaryColor,
        //               ),
        //               minHeight: 4.w,
        //             ),
        //           ),
        //         ),
        //         SizedBox(width: 12.w),
        //         const Text(
        //           'Steps 2/3',
        //           style: TextStyle(
        //             fontFamily: "Lato",
        //             color: Colors.grey,
        //             fontWeight: FontWeight.w600,
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
        bottomPaymentBar(),
      ],
    );
  }
}
