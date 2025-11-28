import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/luxe/pages/address/address_page.dart';
import 'package:new_big_boss/templates/luxe/get_started.dart';
import 'package:new_big_boss/templates/luxe/pages/address/pages/save_address_page.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/enum.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/cart_controller.dart';
import '../../../../helper/google_analytics.dart';
import '../../../../utils/mini_func.dart';
import '../../background_screen.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../address/pages/pageview.dart';
import '../profile/account_page.dart';
import '../profile/pages/edit_profile_page.dart';
import 'widgets/cart_item_widget.dart';

class CartPage extends GetView<CartController> {
  final bool showBackButton;
  final bool fromBottomNav;

  const CartPage({
    Key? key,
    this.showBackButton = false,
    this.fromBottomNav = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});
    controller.resetFetchCartItems();

    Future<void> navigateOrderInfo() async {
      final memberController = Get.find<MemberController>();
      final cartController = Get.find<CartController>();
      final AddressController addressController = Get.find();

      final isGuest = memberController.member == null ||
          memberController.member?.userId == null;

      if (isGuest) {
        Get.to(() => const AccountPage());
        return;
      }

      final isStockUpdated = await cartController.getStockInfo(
        onError: (msg) => overlaySnackBar(message: msg, error: true),
      );

      if (isStockUpdated) return;

      final result = await cartController.checkBeforeOrderConfirmation(
        isBuyNow: false,
        onError: (msg) => overlaySnackBar(message: msg, error: true),
      );

      if (result == OrderValidationResult.missingAddress) {
        Get.to(() => SaveAddressPage(pageContext: context));
        return;
      }

      if (result == OrderValidationResult.missingEmail) {
        Get.to(() => const EditProfilePage());
        return;
      }

      cartController.initAddSelection =
          addressController.getAddressList.firstWhere((add) => add.isDefault);

      if (result == OrderValidationResult.success) {
        Get.to(() => const OrderFlowPage());
      }
    }

    return Backgroundscreen(
      page: Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT3.backgroundBoxColor
            : ColorConstantsdarkThemeT3.backgroundBoxColor,
        appBar: customAppBar(
          context,
          title: "Your cart",
          showBackButton: showBackButton,
        ),
        body: FutureBuilder(
            future: controller.fetchCartProducts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return customLoading();
              }

              controller.getCartItems.forEach((item) {
                print("cart items ---> ${item.priceId} --- ${item.stock}");
              });

              return Obx(() {
                if (controller.getFetchedCartItems.isEmpty) {
                  return Container(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.disabledColor.withOpacity(0.2)
                        : ColorConstantsdarkThemeT3.backgroundBoxColor,
                    child: Padding(
                      padding: EdgeInsets.only(top: 100.h),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: SvgPicture.asset(
                              height: 210.h,
                              width: 210.w,
                              Theme.of(context).brightness == Brightness.light
                                  ? "lib/assets/images/luxe/empty_cart.svg" //lib/assets/images/luxe/empty_address_dark.svg
                                  : "lib/assets/images/luxe/empty_cart_dark.svg",
                            ),
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            "Your cart feels lonely!",
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontSize: 18.sp,
                                      fontFamily: "Lato Italic",
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.textColor
                                          : ColorConstantsdarkThemeT3.textColor,
                                    ),
                          ),
                          Text(
                            'Find something you love and start\nshopping now!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: "Lato Italic",
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.primaryColor
                                  : ColorConstantsdarkThemeT3.primaryColor,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                }

                print(controller.totalCartQty);

                return Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.only(
                          left: 10.w,
                          right: 10.w,
                          top: 10.h,
                          bottom: 20.h,
                        ),
                        itemCount: controller.getFetchedCartItems.length,
                        itemBuilder: (context, index) {
                          final product = controller.getFetchedCartItems[index];
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 6.h),
                            child: CartItemWidget(
                              product: product,
                            ),
                          );
                        },
                        separatorBuilder: (context, index) => Divider(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT3.subtextColor
                                      .withOpacity(0.2)
                                  : ColorConstantsdarkThemeT3.subtextColor
                                      .withOpacity(0.5),
                          thickness: 1,
                          height: 12.h,
                        ),
                      ),
                    ),
                    if (controller.totalCartQty > 0)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(
                          23.w,
                          16.h,
                          23.w,
                          fromBottomNav ? 70.h : 30.h,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness ==
                                  Brightness.light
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
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Obx(() => Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Total price :",
                                      style: TextStyle(
                                        fontFamily: "Lato",
                                        fontSize: 16.sp,
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT3.subtextColor
                                            : ColorConstantsdarkThemeT3
                                                .textColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      getIndRupee(controller.actualPrice),
                                      style: TextStyle(
                                        fontFamily: "Lato",
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT3
                                                .inputTextcolor
                                            : ColorConstantsdarkThemeT3
                                                .textColor,
                                        fontSize: 22.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                )),
                            SizedBox(height: 10.h),
                            customElevatedButton(
                              isRounded: true,
                              textColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.backgroundBoxColor
                                  : ColorConstantsdarkThemeT3
                                      .backgroundBoxColor,
                              text: "Proceed with payment",
                              backColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.primaryColor
                                  : ColorConstantsdarkThemeT3.primaryColor,
                              onTap: () => overlayLoading(navigateOrderInfo()),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              });
            }),
      ),
    );
  }
}
