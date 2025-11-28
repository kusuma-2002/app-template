/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The OrderConfirmPage shows the order confirmation flow.
/// If the cart is empty, it displays a message.
/// If the user is not logged in, it prompts them to log in. After that, it checks if the order can proceed,
/// showing the OrderStepperWidget or an error message if something goes wrong.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
// import 'package:new_big_boss/templates/base/pages/profile/edit_profile_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
// import 'package:new_big_boss/templates/base/pages/address/address_page.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../controller/member_controller.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../address/address_page.dart';
import '../../background_screen.dart';
import '../../profile/edit_profile_page.dart';
import '../../required_login.dart';
import '../widgets/order_stepper_widget.dart';

class OrderConfirmPage extends GetView<CartController> {
  final bool isBuyNow;
  const OrderConfirmPage({super.key, this.isBuyNow = false});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();
    final MemberController memberController = Get.find();
    final MainPageController mainPageController = Get.find();

    if (mainPageController.onlinePaymentType == OnlinePaymentType.yes) {
      cartController.isOnlinePayment.value = true;
    } else {
      cartController.isOnlinePayment.value = false;
    }

    return Backgroundscreen(
      page: Scaffold(
        appBar: customAppBar(context),
        body: (!isBuyNow && cartController.getFetchedCartItems.isEmpty)
            ? Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.r),
                          child: titleText("Order Confirmation", context))),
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
            : memberController.member == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                          padding: EdgeInsets.only(left: 20.r, bottom: 20.sp),
                          child: titleText("Order Confirmation", context)),
                      const RequiredLogin(text: "to place your order"),
                    ],
                  )
                : GetBuilder<AddressController>(builder: (_) {
                    return FutureBuilder(
                        future: controller.checkBeforeOrderConfirmation(
                          isBuyNow: isBuyNow,
                          onError: (msg) =>
                              overlaySnackBar(message: msg, error: true),
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            final orderValidationResult = snapshot.data;
                            if (orderValidationResult ==
                                OrderValidationResult.missingAddress) {
                              Future.delayed(
                                  const Duration(milliseconds: 100),
                                  () => Get.off(() =>
                                      const AddressPage(isAddChange: true)));
                            } else if (orderValidationResult ==
                                OrderValidationResult.missingEmail) {
                              Future.delayed(const Duration(milliseconds: 100),
                                  () => Get.off(() => const EditProfilePage()));
                            } else if (orderValidationResult ==
                                OrderValidationResult.vendorUnavailable) {
                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 15.r),
                                child: Column(
                                  children: [
                                    titleText("Order Confirmation", context),
                                    LottieBuilder.network(
                                        "https://lottie.host/92af8fd2-14c4-4543-973b-fc08640ac57b/0wsgLEhUcw.json",
                                        height: 150),
                                    const SizedBox(height: 30),
                                    Text("Ooopss... Something went wrong",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium)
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
      ),
    );
  }
}
