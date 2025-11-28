import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/professional/pages/cart/widgets/delivery_instructions.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../helper/google_analytics.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../address/widgets/receiver.dart';
import '../pages/bill_details.dart';
import '../pages/payment_fail.dart';
import '../pages/payment_success.dart';
import 'customtextfield.dart';
import 'payment_dropdown.dart';
import 'receiver_info.dart';

class OrderStepperWidget extends StatefulWidget {
  final bool isBuyNow;
  final VoidCallback? onChangeAddress;

  const OrderStepperWidget({
    super.key,
    required this.isBuyNow,
    this.onChangeAddress,
  });

  @override
  State<OrderStepperWidget> createState() => _OrderStepperWidgetState();
}

class _OrderStepperWidgetState extends State<OrderStepperWidget> {
  final CartController controller = Get.find<CartController>();
  late final Future<bool?> _paymentProcessingFuture;
  @override
  void initState() {
    super.initState();
   

   
    _paymentProcessingFuture = controller.paymentProcessing(
      isBuyNow: widget.isBuyNow,
      onError: (msg) => overlaySnackBar(message: msg, error: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildAddressHeader(context),
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: const OrderAddress(),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: const RecieverInfo(),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: const DeliveryInstructions(),
            ),
            const SizedBox(height: 15),
            GetBuilder<CartController>(
              id: 'selected-add',
              builder: (_) {
                return _buildPaymentSection(context);
              },
            ),
            const SizedBox(height: 90),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _buildBottomBar(context),
        ),
      ],
    );
  }

  Widget _buildAddressHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Text(
            "Delivery Address",
            style: TextStyle(
              fontSize: 16.r,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor,
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            controller.changedAddress = controller.selectedAddress;
            if (widget.onChangeAddress != null) {
              widget.onChangeAddress!();
            }
          },
          child: Padding(
            padding: EdgeInsets.only(right: 20.w),
            child: Text(
              "Change address",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkThemeT2.primaryColor,
                fontSize: 12.r,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection(BuildContext context) {
    return FutureBuilder(
      future: _paymentProcessingFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return shimmerElement(width: double.maxFinite, height: 100.r);
        }
        if (snapshot.hasError) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 20.r),
            child: Text(
              snapshot.error.toString(),
              style: TextStyle(
                fontSize: 13.r,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.textColor
                    : ColorConstantsdarkThemeT2.textColor,
              ),
            ),
          );
        }

        final isAvailNow = snapshot.data as bool?;
        if (isAvailNow == false) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 12.r),
            child: Text(
              "No Delivery partner is currently available now for this location. Please try different destination",
              style: TextStyle(
                fontSize: 13.r,
                fontWeight: FontWeight.bold,
                color: ColorConstantsThemeT2.redDark,
                height: 1.3.r,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: _buildPaymentMethod(context),
            ),
            SizedBox(height: 10.r),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: _buildCustomTitle("Expected delivery"),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: _buildDeliveryDate(),
            ),
            SizedBox(height: 10.r),
             if(controller.shippingCost.value > 0)
            Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 30.r),
              child: 
              
              _buildCustomTitle("Amount payable"),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 10.r, left: 20.w, right: 20.w),
              child: BillDetails(isBuyNow: widget.isBuyNow),
            ),
            SizedBox(height: 10.r),
          ],
        );
      },
    );
  }

  Widget _buildCustomTitle(String text) {
    return Semantics(
      enabled: true,
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16.r,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor,
              letterSpacing: 0.3.r,
            ),
      ),
    );
  }

  Widget _buildPaymentMethod(BuildContext context) {
    final MainPageController mainPageController = Get.find();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCustomTitle("Payment method"),
        Obx(() => PaymentMethodDropdown(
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
                        onError: (msg) =>
                            overlaySnackBar(message: msg, error: true),
                      );
                    },
                  );
                }
              },
              showOnlineOption:
                  mainPageController.onlinePaymentType == OnlinePaymentType.yes,
            )),
      ],
    );
  }

  Widget _buildDeliveryDate() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Obx(() => Semantics(
            enabled: true,
            child: RichText(
              text: TextSpan(
                text: controller.etd.value.isEmpty
                    ? "Delivery details will be updated as soon as the vendor confirms your order"
                    : "We will let you know delivery details or the items will be delivered to you on ",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.textColor
                          : ColorConstantsdarkThemeT2.textColor,
                      letterSpacing: 0.3.r,
                      height: 1.15.r,
                      fontSize: 14.r,
                    ),
                children: [
                  TextSpan(
                    text: controller.etd.value,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.primaryColor
                          : ColorConstantsdarkThemeT2.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          )),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 15.r),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 15.r),
            child: Obx(() {
              double total = widget.isBuyNow
                  ? controller.buyNowTotal
                  : controller.totalPrice;
              return Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total price",
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 14.r,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.subtextColor
                          : ColorConstantsdarkThemeT2.subtextColor,
                    ),
                  ),
                  Text(
                    getIndRupee(total),
                    style: TextStyle(
                      fontSize: 18.r,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.textColor
                          : ColorConstantsdarkThemeT2.textColor,
                    ),
                  ),
                ],
              );
            }),
          ),
          const Spacer(),
          customElevatedButton(
            text: "Proceed to Payment",
            isRounded: true,
            textColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsdarkThemeT2.textColor
                : ColorConstantsThemeT2.textColor,
            backColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.primaryColor
                : ColorConstantsdarkThemeT2.primaryColor,
            onTap: () {
              GoogleAnalayticsClass.updateGoogleAnalaytics(
                  StringConstants.beginCheckOut, {});
              overlayLoading(
                controller.createOrder(
                  isBuyNow: widget.isBuyNow,
                  onError: (msg) => overlaySnackBar(message: msg, error: true),
                  onPaymentFailure: () =>
                      Get.to(() => PayementFailPage(isBuyNow: widget.isBuyNow)),
                  onSuccess: (
                      {required String deliveryDate, required int orderId}) {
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
    );
  }
}
