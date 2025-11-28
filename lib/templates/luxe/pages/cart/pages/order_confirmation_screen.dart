import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/luxe/background_screen.dart';

import '../../../../../constants/enum.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../address/address_page.dart';
import '../../profile/pages/edit_profile_page.dart';
import '../widgets/order-stepper.dart';

class OrderConfirmPage extends GetView<CartController> {
  final bool isBuyNow;
  final VoidCallback? onChangeAddress;

  const OrderConfirmPage({
    super.key,
    this.isBuyNow = false,
    this.onChangeAddress,
  });

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();
    final MainPageController mainPageController = Get.find();

    cartController.isOnlinePayment.value =
        mainPageController.onlinePaymentType == OnlinePaymentType.yes;

    return Backgroundscreen(
      page: Scaffold(
        body: GetBuilder<AddressController>(
          builder: (_) {
            return FutureBuilder<OrderValidationResult>(
              future: controller.checkBeforeOrderConfirmation(
                isBuyNow: isBuyNow,
                isValidateUserAddress: false,
                onError: (msg) => overlaySnackBar(message: msg, error: true),
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: customLoading());
                }

                if (snapshot.hasData) {
                  final result = snapshot.data;

                  // ✅ Move empty cart check after async validation
                  if (!isBuyNow && cartController.getFetchedCartItems.isEmpty) {
                    return const Center(
                      child: Text("Your shopping cart is empty"),
                    );
                  }

                  if (result == OrderValidationResult.missingAddress) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      Get.off(() => const AddressPage(isAddChange: true));
                    });
                    return const SizedBox();
                  }

                  if (result == OrderValidationResult.missingEmail) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      Get.off(() => const EditProfilePage());
                    });
                    return const SizedBox();
                  }

                  if (result == OrderValidationResult.vendorUnavailable) {
                    return const Center(
                      child: Text("Vendor unavailable."),
                    );
                  }

                  if (result == OrderValidationResult.success) {
                    return OrderStepperWidget(
                      isBuyNow: isBuyNow,
                      onChangeAddress: onChangeAddress,
                    );
                  }
                }

                return Center(child: customLoading());
              },
            );
          },
        ),
      ),
    );
  }
}
