/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The CartPage displays a shopping cart with a list of added products, total price, and options to confirm the order.
///The page includes a button to navigate to the order confirmation page and uses Google Analytics to track the page view.
///The total price is displayed with a custom styling, and a button for confirming the order triggers navigation to the `OrderConfirmPage`.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/minimalist/pages/profile/edit_profile_page.dart';
// import 'package:new_big_boss/templates/base/pages/cart/pages/order_confirm_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/address_controller.dart';
import '../../../../controller/cart_controller.dart';
// import '../../data/api/phonepe_api.dart';
import '../../../../utils/mini_func.dart';
import '../../../../helper/google_analytics.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart' as mini_wid;
import '../../widgets/mini_widgets.dart';
import '../address/address_page.dart';
import '../background_screen.dart';
import '../login/pages/new_login_page.dart';
import 'pages/order_confirm_page.dart';
import 'widgets/cart_item_widget.dart';

class CartPage extends StatefulWidget {
  final bool showBackBtn;
  const CartPage({super.key, this.showBackBtn = false});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late CartController controller;
  // @override
  // void initState() {
  //   super.initState();
  //   controller = Get.find<CartController>();
  //   controller.resetFetchCartItems();

  //   GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});
  // }
  @override
  void initState() {
    super.initState();
    controller = Get.find<CartController>();

    controller.resetFetchCartItems();

    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});
  }

  @override
  Widget build(BuildContext context) {
    Future<void> navigateOrderInfo() async {
      final memberController = Get.find<MemberController>();
      final cartController = Get.find<CartController>();

      final isGuest = memberController.member == null ||
          memberController.member?.userId == null;

      if (isGuest) {
        Get.to(() => const NewLoginPage());
        return;
      }

      final stockInfo = await cartController.getStockInfo(
        onError: (msg) => overlaySnackBar(message: msg, error: true),
      );

      // if (!stockInfo.isStockAvailable) return;
      if (stockInfo) return;

      final result = await cartController.checkBeforeOrderConfirmation(
        isBuyNow: false,
        onError: (msg) => overlaySnackBar(message: msg, error: true),
      );

      if (result == OrderValidationResult.missingAddress) {
        Get.to(() => const AddressPage(isAddChange: true));
        return;
      }

      if (result == OrderValidationResult.missingEmail) {
        Get.to(() => const EditProfilePage());
        return;
      }

      if (result == OrderValidationResult.success) {
        Get.to(() => const OrderConfirmPage());
      }
    }

    return Backgroundscreen(
      page: Scaffold(
        appBar: customAppBar(context),
        body: FutureBuilder(
            future: controller.fetchCartProducts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return customLoading();
              }

              return Obx(
                () => controller.getFetchedCartItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 20.r),
                                    child:
                                        titleText("Shopping Cart", context))),
                            SizedBox(height: 50.r),
                            Image.asset("lib/assets/images/minimalist/no-items.png",
                                width: 140.r,
                                height: 177.r,
                                fit: BoxFit.fitHeight),
                            Text(
                              "Your shopping cart is empty",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontSize: 18.r,
                                      color: ColorConstants.primaryColor),
                            )
                          ],
                        ),
                      )
                    : ListView(
                        padding: EdgeInsets.symmetric(horizontal: 20.r),
                        children: [
                          Padding(
                              padding: EdgeInsets.only(
                                bottom: 10.r,
                              ),
                              child:
                                  //  titleText("Shopping Cart", context)

                                  Row(
                                children: [
                                  if (widget.showBackBtn)
                                    GestureDetector(
                                        onTap: () => Get.back(),
                                        child: Padding(
                                          padding: EdgeInsets.only(right: 12.r),
                                          child: Semantics(
                                            identifier: "btn_back_arrow",
                                            button: true,
                                            enabled: true,
                                            excludeSemantics: true,
                                            child: SvgPicture.asset(
                                              "lib/assets/icons/minimalist/Arrow.svg",
                                              width: 20.r,
                                              height: 20.r,
                                              fit: BoxFit.fitHeight,
                                            ),
                                          ),
                                        )),
                                  Semantics(
                                    enabled: true,
                                    child: Text('Shopping Cart',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                                fontSize: 32.r,
                                                fontWeight: FontWeight.w400,
                                                color:
                                                    ColorConstants.bigTextColor
                                                // color: const Color.fromRGBO(
                                                //     15, 15, 15, 1)
                                                )),
                                  ),
                                ],
                              )),
                          ...controller.getFetchedCartItems
                              .map(
                                  (product) => CartItemWidget(product: product))
                              .toList(),
                          SizedBox(height: 20.r),
                          if (controller.totalCartQty > 0)
                            Divider(
                              color: Colors.grey.shade400,
                              endIndent: 0,
                              indent: 0,
                              height: 3,
                            ),
                          if (controller.totalCartQty > 0)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 15.r),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Total :",
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge!
                                          .copyWith(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 22.r,
                                              color:
                                                  ColorConstants.bigTextColor,
                                              // color: Colors.black,
                                              letterSpacing: 0.5.r)),
                                  Text(
                                    getIndRupee(controller.actualPrice),
                                    style: TextStyle(
                                        color: ColorConstants.priceColor,
                                        // color: ColorConstants.greenColor,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 27.r,
                                        letterSpacing: 0.34.r),
                                  )
                                ],
                              ),
                            ),
                          Obx(() {
                            final isOrderDisabled =
                                controller.getFetchedCartItems.isEmpty ||
                                    controller.actualPrice == 0;
                            return Padding(
                              padding: EdgeInsets.only(top: 15.r, bottom: 100),
                              child: mini_wid.customElevatedButton(
                                  text: "Confirm Order",
                                  backColor: isOrderDisabled
                                      ? ColorConstants.primaryColor
                                          .withOpacity(0.5)
                                      : ColorConstants.primaryColor,
                                  onTap: () => isOrderDisabled
                                      ? () {}
                                      : overlayLoading(navigateOrderInfo())),
                            );
                          })
                        ],
                      ),
              );
            }),
      ),
    );
  }
}


