import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/professional/get_started.dart';
import 'package:new_big_boss/templates/professional/pages/address/pages/order_flow_page.dart';
import 'package:new_big_boss/templates/professional/pages/profile/pages/edit_profile_page.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/cart_controller.dart';
import '../../../../helper/google_analytics.dart';
import '../../../../utils/mini_func.dart';
import '../../background_screen.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../address/address_page.dart';
import 'widgets/cart-item-widget.dart';

class CartPage extends StatefulWidget {
  final bool showBackButton;
  final bool fromBottomNav;

  const CartPage({
    Key? key,
    this.showBackButton = false,
    this.fromBottomNav = false,
  }) : super(key: key);

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late CartController controller;
  @override
  void initState() {
    super.initState();
    controller = Get.find<CartController>();
    // Call state-changing operations here
    controller.resetFetchCartItems();
    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});
  }

  @override
  Widget build(BuildContext context) {
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   controller.resetFetchCartItems();
    // });
    print('-------------show back button ${widget.showBackButton}');
    // GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});
    // controller.resetFetchCartItems();

    Future<void> navigateOrderInfo() async {
      final memberController = Get.find<MemberController>();
      final cartController = Get.find<CartController>();
      final AddressController addressController = Get.find();

      final isGuest = memberController.member == null ||
          memberController.member?.userId == null;

      if (isGuest) {
        Get.to(() => const GetStarted());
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
        Get.to(() => const AddressPage(isAddChange: true));
        return;
      }

      if (result == OrderValidationResult.missingEmail) {
        Get.to(() => const ProfileEditScreen());
        return;
      }

      cartController.initAddSelection =
          addressController.getAddressList.firstWhere((add) => add.isDefault);

      if (result == OrderValidationResult.success) {
        Get.to(() => const OrderFlowPage());
      }
    }

    // controller.resetFetchCartItems();

    return Backgroundscreen(
      page: Scaffold(
        appBar: customAppBar(
          context,
          title: "Shopping cart",
          showBackButton: widget.showBackButton,
        ),
        body: FutureBuilder(
            future: controller.fetchCartProducts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return customLoading();
              }

              return Obx(() {
                if (controller.getFetchedCartItems.isEmpty) {
                  return Container(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.disabledColor.withOpacity(0.2)
                        : ColorConstantsdarkThemeT3.backgroundBoxColor,
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: SvgPicture.asset(
                            // height: 210.h,
                            // width: 210.w,
                            Theme.of(context).brightness == Brightness.light
                                ? "lib/assets/images/professional/cart-light.svg" //lib/assets/images/professional/Address dark.png
                                : "lib/assets/images/professional/cart-dark.svg",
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
                                        ? ColorConstantsThemeT2.textColor
                                        : ColorConstantsdarkThemeT2.textColor,
                                  ),
                        ),
                        Text(
                          'Find something you love and start\nshopping now!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: "Lato Italic",
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.primaryColor
                                    : ColorConstantsdarkThemeT2.primaryColor,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.only(
                          // left: 10.w,
                          // right: 10.w,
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
                                  ? ColorConstantsThemeT2.subtextColor
                                      .withOpacity(0.2)
                                  : ColorConstantsdarkThemeT2.subtextColor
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
                          widget.fromBottomNav ? 15.h : 20.h,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness ==
                                  Brightness.light
                              ? ColorConstantsThemeT2.backgroundBoxColor
                              : ColorConstantsdarkThemeT2.backgroundBoxColor,
                          borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, -5),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Obx(() => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Total price",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.subtextColor
                                            : ColorConstantsdarkThemeT2
                                                .subtextColor,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 4,
                                    ),
                                    Text(
                                      getIndRupee(controller.actualPrice),
                                      style: TextStyle(
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2
                                                .inputTextcolor
                                            : ColorConstantsdarkThemeT2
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
                                  ? ColorConstantsThemeT2.backgroundBoxColor
                                  : ColorConstantsdarkThemeT2
                                      .backgroundBoxColor,
                              text: "Confirm order",
                              backColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor,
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
