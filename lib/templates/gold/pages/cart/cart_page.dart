// CartPage.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/gold/get_started.dart';
import 'package:new_big_boss/templates/gold/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/gold/pages/home/home_page.dart';
import 'package:new_big_boss/templates/gold/pages/home/main_page.dart';
import 'package:new_big_boss/templates/gold/pages/profile/pages/edit_profile_page.dart';
import 'package:new_big_boss/templates/gold/widgets/outline_button.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/cart_controller.dart';
import '../../../../helper/google_analytics.dart';
import '../../../../models/product_preview_model.dart';
import '../../../../utils/mini_func.dart';
import '../../background_screen.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../address/address_page.dart';
import 'pages/order_confirmation_screen.dart';
import 'widgets/cart-item-widget.dart';

class CartPage extends StatefulWidget {
  final bool showBackButton;
  
  const CartPage({Key? key, this.showBackButton = false}) : super(key: key);

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late CartController controller;
  late MemberController memberController;
  late AddressController addressController;
  late Future<void> _fetchFuture;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CartController>();
    memberController = Get.find<MemberController>();
    addressController = Get.find<AddressController>();

    controller.resetFetchCartItems();

    // Create and store future so FutureBuilder doesn't refetch
    _fetchFuture = controller.fetchCartProducts();

    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});
  }

  // Pull-to-refresh logic
  Future<void> _refreshCart() async {
    controller.resetFetchCartItems();
    setState(() {
      _fetchFuture = controller.fetchCartProducts();
    });
  }

  Future<void> navigateOrderInfo() async {
    final isGuest = memberController.member == null ||
        memberController.member?.userId == null;
    if (isGuest) {
      Get.to(() => const GetStarted());
      return;
    }

    final isStockUpdated = await controller.getStockInfo(
      onError: (msg) => overlaySnackBar(message: msg, error: true),
    );
    if (isStockUpdated) return;

    final result = await controller.checkBeforeOrderConfirmation(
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

    controller.initAddSelection =
        addressController.getAddressList.firstWhere((add) => add.isDefault);

    if (result == OrderValidationResult.success) {
      Get.to(() => const AddressPage(
            isAddChange: true,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT4.backgroundColor
            : ColorConstantsdarkThemeT4.backgroundColor,
        appBar: customAppBar(
          centerTitle: true,
          context,
          title: "Bag",
          showBackButton: widget.showBackButton,
        ),
        body: RefreshIndicator(
          onRefresh: _refreshCart,
          child: FutureBuilder(
            future: _fetchFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return customLoading();
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error loading cart'),
                      ElevatedButton(
                        onPressed: _refreshCart,
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              return Obx(() {
                if (controller.getFetchedCartItems.isEmpty) {
                  return Container(
                    height: MediaQuery.of(context).size.height,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.primaryColorBottom
                        : ColorConstantsdarkThemeT4.primaryColorBottom,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          Theme.of(context).brightness == Brightness.light
                              ? "lib/assets/icons/gold/baglight.svg"
                              : "lib/assets/icons/gold/bagdark.svg",
                          fit: BoxFit.cover,
                          height: 300.r,
                        ),
                        SizedBox(height: 40.h),
                        Text(
                          "Your cart feels lonely!",
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                fontFamily: "Montserrat",
                                fontSize: 18.r,
                                fontStyle: FontStyle.italic,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT4.backgroundColor
                                    : ColorConstantsdarkThemeT4.textPrimary,
                              ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.r),
                          child: Text(
                            'Find something you love and start shopping now!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: "Montserrat",
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT4.backgroundColor
                                  : ColorConstantsdarkThemeT4.textPrimary,
                              fontSize: 16.sp,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(height: 40.h),
                        OutlinedButton(
                          onPressed: () {
                            final mainController =
                                Get.find<MainPageController>();
                            mainController.changeIndex(0);
                            Get.offAll(() => const HomePage());

                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT4.backgroundColor
                                  : ColorConstantsdarkThemeT4.textPrimary,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            padding: EdgeInsets.symmetric(
                                horizontal: 80.w, vertical: 14.h),
                          ),
                          child: Text(
                            'Start shopping',
                            style: TextStyle(
                              fontFamily: "Montserrat",
                              fontWeight: FontWeight.w600,
                              fontSize: 16.sp,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT4.backgroundColor
                                  : ColorConstantsdarkThemeT4.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: controller.getFetchedCartItems.length,
                        itemBuilder: (context, index) {
                          final product = controller.getFetchedCartItems[index];
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 2.r),
                            child: CartItemWidget(product: product),
                          );
                        },
                        separatorBuilder: (context, index) => SizedBox.shrink(),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.r, vertical: 16.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() => Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Total price:",
                                    style: TextStyle(
                                        fontFamily: "Montserrat",
                                        fontSize: 16.sp,
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT4.greyColor
                                            : ColorConstantsdarkThemeT4
                                                .subtextColor,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    getIndRupee(controller.actualPrice),
                                    style: TextStyle(
                                        fontFamily: "Montserrat",
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsTheme.inputTextcolor
                                            : ColorConstantsdarkTheme.textColor,
                                        fontSize: 28.sp,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              )),
                          Obx(() {
                            final isOrderDisabled =
                                controller.getFetchedCartItems.isEmpty ||
                                    controller.actualPrice == 0;
                            return Padding(
                              padding: EdgeInsets.only(top: 16.r),
                              child: customElevatedButton(
                                isTextBold: true,
                                useGradient: !isOrderDisabled,
                                isDisabled: isOrderDisabled,
                                textColor: isOrderDisabled
                                    ? Colors.grey
                                    : Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT4.text
                                        : ColorConstantsdarkThemeT4.text,
                                text: isOrderDisabled
                                    ? "No items available for order"
                                    : "Proceed with payment",
                                onTap: isOrderDisabled
                                    ? () {}
                                    : () => overlayLoading(navigateOrderInfo()),
                              ),
                            );
                          }),
                        ],
                      ),
                    )
                  ],
                );
              });
            },
          ),
        ),
      ),
    );
  }
}
