import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/product_controller.dart';
import 'package:new_big_boss/templates/gold/pages/address/address_page.dart';
import 'package:new_big_boss/templates/gold/pages/address/widgets/receiver.dart';
import 'package:new_big_boss/templates/gold/pages/cart/pages/bill_details.dart';
import 'package:new_big_boss/templates/gold/pages/cart/pages/payment_fail.dart';
import 'package:new_big_boss/templates/gold/pages/cart/pages/payment_success.dart';
import 'package:new_big_boss/templates/gold/pages/cart/widgets/customtextfield.dart';
import 'package:new_big_boss/templates/gold/pages/cart/widgets/payment_dropdown.dart';
import 'package:new_big_boss/templates/gold/pages/cart/widgets/receiver_info.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../../../helper/google_analytics.dart';
import '../../../widgets/cutom_snackbar.dart';
class OrderStepperWidget extends StatefulWidget {
  final bool isBuyNow;
  const OrderStepperWidget({super.key, required this.isBuyNow});

  @override
  State<OrderStepperWidget> createState() => _OrderStepperWidgetState();
}

class _OrderStepperWidgetState extends State<OrderStepperWidget> {
  late CartController controller;
  late MainPageController mainPageController;
  final TextEditingController instrController = TextEditingController();
  late final Future<bool?> _paymentProcessingFuture;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CartController>();
    mainPageController = Get.find<MainPageController>();
    _paymentProcessingFuture = controller.paymentProcessing(
      isBuyNow: widget.isBuyNow,
      onError: (msg) => overlaySnackBar(message: msg, error: true),
    );
  }

  @override
  void dispose() {
    instrController.dispose();
    super.dispose();
  }

  Widget customTitle(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Text(
          text,
          textAlign: TextAlign.start,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontFamily: "Montserrat",
                fontSize: 17.r,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.textPrimary
                    : ColorConstantsdarkThemeT4.textPrimary,
                letterSpacing: 0.3.r,
              ),
        ),
      );

  Widget paymentMethod() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        customTitle("Payment Method"),
        Obx(
          () => PaymentMethodDropdown(
            selectedValue: controller.isOnlinePayment.value,
            onChanged: (value) async {
              if (value == null) return;
              controller.isOnlinePayment.value = value;
              await Get.showOverlay(
                opacity: 0.3,
                loadingWidget: customLoading(),
                asyncFunction: () => controller.updateDeliveryCharges(
                  isBuyNow: widget.isBuyNow,
                  isOnlinePayment: value,
                  onError: (msg) =>
                      overlaySnackBar(message: msg, error: true),
                ),
              );
            },
            showOnlineOption:
                mainPageController.onlinePaymentType == OnlinePaymentType.yes,
          ),
        ),
      ],
    );
  }

  Widget instructionsText() {
    return CustomTextField(
      isReq: false,
      label: "Delivery Instructions",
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
      hintText: 'Delivery Instructions',
    );
  }

  Widget deliveryDate() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Obx(
        () => RichText(
          text: TextSpan(
            text: controller.etd.value.isEmpty
                ? "Delivery details will be updated as soon as the vendor confirms your order"
                : "We will let you know delivery details or the items will be delivered to you on ",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.textPrimary
                      : ColorConstantsdarkThemeT4.textPrimary,
                  letterSpacing: 0.3.r,
                  height: 1.15.r,
                  fontFamily: "Montserrat",
                  fontSize: 14.r,
                ),
            children: [
              TextSpan(
                text: controller.etd.value,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.text
                      : ColorConstantsdarkTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget paymentWidget() {
    return FutureBuilder(
      future: _paymentProcessingFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return shimmerElement(width: double.maxFinite, height: 100.r);
        } else if (snapshot.hasError) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 20.r),
            child: Text(
              snapshot.error.toString(),
              style: TextStyle(
                fontSize: 13.r,
                fontWeight: FontWeight.w700,
                fontFamily: "Montserrat",
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.textPrimary
                    : ColorConstantsdarkThemeT4.textPrimary,
              ),
            ),
          );
        }

        final isAvailable = snapshot.data;
        if (isAvailable == false) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 12.r),
            child: Text(
              "No Delivery partner is currently available for this location. Please try a different destination.",
              style: TextStyle(
                fontSize: 13.r,
                fontWeight: FontWeight.bold,
                color: ColorConstants.redDark,
                height: 1.3.r,
              ),
            ),
          );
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
              padding: EdgeInsets.only(bottom: 10.r),
              child: BillDetails(isBuyNow: widget.isBuyNow),
            ),
          ],
        );
      },
    );
  }

  Widget bottomPaymentBar() {
    return SafeArea(
      child: Material(
        elevation: 10,
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsTheme.backgroundBoxColor
            : ColorConstantsdarkTheme.backgroundBoxColor,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 15.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Price :",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                          fontFamily: "Montserrat",
                          color: Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT4.darkGold
                              : ColorConstantsdarkThemeT4.textPrimary,
                        ),
                      ),
                      Text(
                        getIndRupee(
                          (widget.isBuyNow
                                  ? controller.buyNowActualPrice
                                  : controller.actualPrice) +
                              controller.shippingCost.value,
                        ),
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT4.textPrimary
                              : ColorConstantsdarkThemeT4.textPrimary,
                        ),
                      ),
                    ],
                  )),
              SizedBox(height: 10.h),
              customElevatedButton(
                useGradient: true,
                text: "Proceed with Payment",
                isTextBold: true,
                textColor: ColorConstantsThemeT4.text,
                onTap: () {
                  GoogleAnalayticsClass.updateGoogleAnalaytics(
                    StringConstants.beginCheckOut,
                    {},
                  );
                  overlayLoading(
                    controller.createOrder(
                      isBuyNow: widget.isBuyNow,
                      onError: (msg) =>
                          overlaySnackBar(message: msg, error: true),
                      onPaymentFailure: () =>
                          Get.to(() => PayementFailPage(isBuyNow: widget.isBuyNow)),
                      onSuccess: ({required String deliveryDate, required int orderId}) {
                        Get.until((route) => route.isFirst);
                        Future.delayed(const Duration(milliseconds: 100), () {
                          Get.to(() => SuccessPage());
                        });
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(
          bottom: 20.r,
          top: 0,
          left: 0,
          right: 0,
        ),
        children: [
          OrderAddress(),
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 17),
            child: const RecieverInfo(),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 19),
            child: instructionsText(),
          ),
          SizedBox(height: 15.r),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 19),
            child: paymentWidget(),
          ),
        ],
      ),
      bottomNavigationBar: bottomPaymentBar(),
    );
  }
}
