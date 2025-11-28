import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:new_big_boss/templates/modern/pages/address/address_page.dart';
import 'package:new_big_boss/templates/modern/pages/cart/widgets/order-stepper.dart';
import 'package:new_big_boss/templates/modern/widgets/app_bar.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../profile/pages/edit_profile_page.dart';

class OrderConfirmPage extends GetView<CartController> {
  final bool isBuyNow;
  const OrderConfirmPage({super.key, this.isBuyNow = false});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();
    final MainPageController mainPageController = Get.find();
    if (mainPageController.onlinePaymentType == OnlinePaymentType.yes) {
      cartController.isOnlinePayment.value = true;
    } else {
      cartController.isOnlinePayment.value = false;
    }
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: customAppBar(context,
          showBackButton: true, title: 'Order confirmation'),
      body: (!isBuyNow && cartController.getFetchedCartItems.isEmpty)
          ? Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: 50.r),
                Image.asset("lib/assets/images/minimalist/no-items.png",
                    width: 140.r, height: 177.r, fit: BoxFit.fitHeight),
                Text(
                  "Your shopping cart is empty",
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 18.r, color: ColorConstants.primaryColor),
                )
              ],
            )
          : GetBuilder<AddressController>(builder: (_) {
              return FutureBuilder(
                  future: controller.checkBeforeOrderConfirmation(
                    isValidateUserAddress: false,
                    isBuyNow: isBuyNow,
                    onError: (msg) =>
                        overlaySnackBar(message: msg, error: true),
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      final orderValidationResult = snapshot.data;
                      if (orderValidationResult ==
                          OrderValidationResult.missingAddress) {
                        Get.off(() => const AddressPage(isAddChange: true));
                      } else if (orderValidationResult ==
                          OrderValidationResult.missingEmail) {
                        Get.off(() => const EditProfilePage());
                      } else if (orderValidationResult ==
                          OrderValidationResult.vendorUnavailable) {
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15.r),
                          child: Column(
                            children: [
                              LottieBuilder.network(
                                "https://lottie.host/92af8fd2-14c4-4543-973b-fc08640ac57b/0wsgLEhUcw.json",
                                height: 150,
                              ),
                              const SizedBox(height: 30),
                              Text(
                                "Ooopss... Something went wrong",
                                style: Theme.of(context).textTheme.bodyMedium,
                              )
                            ],
                          ),
                        );
                      } else if (orderValidationResult ==
                          OrderValidationResult.success) {
                        return OrderStepperWidget(isBuyNow: isBuyNow);
                      }
                      return Center(child: customLoading());
                    }
                    return Center(child: customLoading());
                  });
            }),
    );
  }
}
