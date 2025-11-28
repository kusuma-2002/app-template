import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../controller/member_controller.dart';
import '../../../widgets/app_bar.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../address/address_page.dart';
import '../../profile/pages/edit_profile_page.dart';
import '../widgets/order-stepper.dart';

class OrderConfirmPage extends StatefulWidget {
  final bool isBuyNow;
  const OrderConfirmPage({super.key, this.isBuyNow = false});

  @override
  State<OrderConfirmPage> createState() => _OrderConfirmPageState();
}

class _OrderConfirmPageState extends State<OrderConfirmPage> {
  late CartController cartController;
  late MemberController memberController;
  late MainPageController mainPageController;

  @override
  void initState() {
    super.initState();
    cartController = Get.find<CartController>();
    memberController = Get.find<MemberController>();
    mainPageController = Get.find<MainPageController>();

    if (mainPageController.onlinePaymentType == OnlinePaymentType.yes) {
      cartController.isOnlinePayment.value = true;
    } else {
      cartController.isOnlinePayment.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: true,
        leadingWidth: 40, // moves arrow closer to edge
        leading: IconButton(
          icon: SvgPicture.asset(
            'lib/assets/icons/gold/arrowback.svg',
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor
                : ColorConstantsdarkTheme.textColor,
          ),
          padding: const EdgeInsets.only(left: 4), // fine-tune position
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Order confirmation',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 18.sp,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.textPrimary
                    : ColorConstantsdarkThemeT4.textPrimary,
                fontFamily: "Montserrat",
              ),
        ),
      ),
      body: (!widget.isBuyNow && cartController.getFetchedCartItems.isEmpty)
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
                  future: cartController.checkBeforeOrderConfirmation(
                    isValidateUserAddress: false,
                    isBuyNow: widget.isBuyNow,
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
                        Get.off(() => const ProfileEditScreen());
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
                        return OrderStepperWidget(isBuyNow: widget.isBuyNow);
                      }
                      return Center(child: customLoading());
                    }
                    return Center(child: customLoading());
                  });
            }),
    );
  }
}
