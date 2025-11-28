import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/pages/address/address_page.dart';
import 'package:new_big_boss/templates/modern/pages/address/widgets/receiver.dart';
import 'package:new_big_boss/templates/modern/pages/cart/pages/bill_details.dart';
import 'package:new_big_boss/templates/modern/pages/cart/widgets/customtextfield.dart';
import 'package:new_big_boss/templates/modern/pages/cart/widgets/payment_dropdown.dart';
import 'package:new_big_boss/templates/modern/pages/cart/widgets/receiver_info.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../../../helper/google_analytics.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../pages/payment_fail_page.dart';
import '../pages/success_page.dart';
class OrderStepperWidget extends StatefulWidget {
  final bool isBuyNow;

  const OrderStepperWidget({super.key, required this.isBuyNow});

  @override
  State<OrderStepperWidget> createState() => _OrderStepperWidgetState();
}

class _OrderStepperWidgetState extends State<OrderStepperWidget> {
  late final CartController controller;
  late final MainPageController mainPageController;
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
  Widget build(BuildContext context) {
   

    Widget customTitle(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Semantics(
            enabled: true,
            child: Text(
              text,
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 17.r,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                    letterSpacing: 0.3.r,
                  ),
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
              onChanged: (value) {
                if (value != null) {
                  Get.showOverlay(
                    opacity: 0.3,
                    loadingWidget: customLoading(),
                    asyncFunction: () async {
                      controller.isOnlinePayment.value = value;
                      await controller.updateDeliveryCharges(
                        isBuyNow: widget.isBuyNow,
                        isOnlinePayment: controller.isOnlinePayment.value,
                        onError: (msg) => overlaySnackBar(message: msg, error: true),
                      );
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

    
    final TextEditingController instrController = TextEditingController();

    Widget instructionsText() {
      return Semantics(
        identifier: "input_delivery_instructions",
        child: CustomTextField(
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
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                      letterSpacing: 0.3.r,
                      height: 1.15.r,
                      fontSize: 14.r,
                    ),
                children: [
                  TextSpan(
                    text: controller.etd.value,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.primaryColor
                          : ColorConstantsdarkTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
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
                "Error loading delivery info",
                style: TextStyle(
                  fontSize: 13.r,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                ),
              ),
            );
          }

          final isAvailNow = snapshot.data ?? false;
          if (isAvailNow == false) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 12.r),
              child: Text(
                "No Delivery partner is currently available for this location. Please try a different destination.",
                style: TextStyle(
                  fontSize: 13.r,
                  fontWeight: FontWeight.bold,
                  color: ColorConstantsTheme.redDark,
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
                child: GetBuilder<CartController>(
                  id: 'selected-add',
                  builder: (_) {
                    return BillDetails(isBuyNow: widget.isBuyNow);
                  },
                ),
              ),
              SizedBox(height: 150.r),
            ],
          );
        },
      );
    }

    Widget bottomPaymentBar() {
      return Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            border: Border(
              top: BorderSide(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.textColor.withOpacity(0.2)
                    : ColorConstantsdarkTheme.subtextColor.withOpacity(0.2),
                width: 1.0,
              ),
            ),
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.backgroundBoxColor
                : ColorConstantsdarkTheme.backgroundBoxColor,
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 15.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: 15.r),
                child: Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Amount payable",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.r,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.textColor
                            : ColorConstantsdarkTheme.textColor,
                      ),
                    ),
                    Text(
                      getIndRupee(
                        widget.isBuyNow && controller.buyNowItem != null
                            ? controller.buyNowTotal
                            : controller.totalPrice,
                      ),
                      style: TextStyle(
                        fontSize: 18.r,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.primaryColor
                            : ColorConstantsdarkTheme.primaryColor,
                      ),
                    ),
                  ],
                )),
              ),
              customNewElevatedButton(
                text: "Proceed to Payment",
                textColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsdarkTheme.textColor
                    : ColorConstantsTheme.textColor,
                backColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                onTap: () {
                  GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.beginCheckOut, {});
                  overlayLoading(
                    controller.createOrder(
                      isBuyNow: widget.isBuyNow,
                      onError: (msg) => overlaySnackBar(message: msg, error: true),
                      onPaymentFailure: () {
                        Get.to(() => PayementFailPage(isBuyNow: widget.isBuyNow, onRetry: () {}));
                      },
                      onSuccess: ({required String deliveryDate, required int orderId}) {
                        Get.until((route) => route.isFirst);
                        Future.delayed(
                          const Duration(milliseconds: 100),
                          () => Get.to(() => const SuccessPage()),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.symmetric(horizontal: 19.r),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 5),
                  child: customTitle("Delivery Address"),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context, rootNavigator: true).pop();
                    FocusScope.of(context).unfocus();
                    Future.delayed(const Duration(milliseconds: 100), () {
                      controller.changedAddress = controller.selectedAddress;
                      Get.to(() => AddressPage(isAddChange: true,isBuyNow:widget.isBuyNow,));
                    });
                  },
                  child: Semantics(
                    button: true,
                    enabled: true,
                    identifier: "btn_change_address",
                    excludeSemantics: true,
                    child: Text(
                      "Change address",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.primaryColor
                            : ColorConstantsdarkTheme.primaryColor,
                        decorationColor: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.primaryColor
                            : ColorConstantsdarkTheme.primaryColor,
                        fontSize: 12.r,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 10.r),
              child: const OrderAddress(),
            ),
            const RecieverInfo(),
            instructionsText(),
            SizedBox(height: 15.r),
            GetBuilder<CartController>(
              id: 'selected-add',
              builder: (_) {
                CustomLogger.info(">>>>> :::: checking the payment flow :::: <<<<<<");
                return paymentWidget();
              },
            ),
          ],
        ),
        bottomPaymentBar(),
      ],
    );
  }
}