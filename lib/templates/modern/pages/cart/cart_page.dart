import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/controller/product_controller.dart';
import 'package:new_big_boss/templates/modern/pages/address/address_page.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/modern/pages/profile/pages/edit_profile_page.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/cart_controller.dart';
import '../../../../helper/google_analytics.dart';
import '../../../../utils/mini_func.dart';
import '../../background_screen.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart' as mini_wid;
import '../../widgets/mini_widget.dart';
import 'pages/order_confirmation_screen.dart';
import 'widgets/cart-item-widget.dart';

// class CartPage extends StatefulWidget {
//   const CartPage({
//     super.key,
//   });

//   @override
//   State<CartPage> createState() => _CartPageState();
// }

// class _CartPageState extends State<CartPage> {
//   late CartController controller;
//   @override
//   void initState() {
//     super.initState();
//     controller = Get.find<CartController>();

//     controller.resetFetchCartItems();

//     GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});
//   }

//   @override
//   Widget build(BuildContext context) {
//     // GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});

//     Future<void> navigateOrderInfo() async {
//       final memberController = Get.find<MemberController>();
//       final cartController = Get.find<CartController>();
//       final AddressController addressController = Get.find();

//       final isGuest = memberController.member == null ||
//           memberController.member?.userId == null;

//       if (isGuest) {
//         Get.to(() => const NewLoginPage());
//         return;
//       }

//       final isStockUpdated = await cartController.getStockInfo(
//         onError: (msg) => overlaySnackBar(message: msg, error: true),
//       );

//       if (isStockUpdated) return;

//       final result = await cartController.checkBeforeOrderConfirmation(
//         isBuyNow: false,
//         onError: (msg) => overlaySnackBar(message: msg, error: true),
//       );

//       if (result == OrderValidationResult.missingAddress) {
//         Get.to(() => const AddressPage(isAddChange: true));
//         return;
//       }

//       if (result == OrderValidationResult.missingEmail) {
//         Get.to(() => const EditProfilePage());
//         return;
//       }

//       cartController.initAddSelection =
//           addressController.getAddressList.firstWhere((add) => add.isDefault);

//       if (result == OrderValidationResult.success) {
//         Get.to(() => const OrderConfirmPage());
//       }
//     }

//     return Backgroundscreen(
//       page: Scaffold(
//         backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//         appBar: customAppBar(
//           context,
//           title: "Shopping Cart",
//         ),
//         body: FutureBuilder(
//             future: controller.fetchCartProducts(),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return customLoading();
//               }
//               return Obx(() {
//                 // if (controller.getCartItemsMap.isEmpty) {
//                 if (controller.getFetchedCartItems.isEmpty) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         SvgPicture.asset("lib/assets/images/modern/cart.svg",
//                             color:
//                                 Theme.of(context).brightness == Brightness.dark
//                                     ? ColorConstantsdarkTheme.textColor
//                                     : ColorConstantsTheme.greyColor),
//                         const SizedBox(height: 20),
//                         Text(
//                           "Your cart feels lonely!",
//                           style: Theme.of(context)
//                               .textTheme
//                               .bodyLarge
//                               ?.copyWith(
//                                   fontFamily: "Plus Jakarta Sans italic",
//                                   fontSize: 18.r,
//                                   color: Theme.of(context).brightness ==
//                                           Brightness.light
//                                       ? ColorConstantsTheme.textColor
//                                       : ColorConstantsdarkTheme.textColor),
//                         ),
//                         Text(
//                           "Find something you love and start shopping now!",
//                           textAlign: TextAlign.center,
//                           style: Theme.of(context)
//                               .textTheme
//                               .bodyLarge
//                               ?.copyWith(
//                                   fontFamily: "Plus Jakarta Sans italic",
//                                   fontSize: 18.r,
//                                   fontWeight: FontWeight.w700,
//                                   color: ColorConstantsTheme.primaryColor),
//                         )
//                       ],
//                     ),
//                   );
//                 }

//                 final productController = Get.find<ProductController>();

//                 return Column(
//                   children: [
//                     Expanded(
//                       child: ListView.builder(
//                         padding: EdgeInsets.symmetric(horizontal: 20.r),
//                         itemCount: controller.getFetchedCartItems.length,
//                         itemBuilder: (context, index) {
//                           final product = controller.getFetchedCartItems[index];

//                           return Column(
//                             children: [
//                               CartItemWidget(
//                                 key: ValueKey(product.priceID),
//                                 cartProductModel: product,
//                               ),
//                               Divider(
//                                 color: Theme.of(context).brightness ==
//                                         Brightness.light
//                                     ? ColorConstantsTheme.subtextColor
//                                         .withOpacity(0.2)
//                                     : ColorConstantsdarkTheme.subtextColor
//                                         .withOpacity(0.2),
//                                 thickness: 1,
//                                 height: 16.r,
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//                     Container(
//                       width: double.infinity,
//                       padding: EdgeInsets.symmetric(
//                           horizontal: 20.r, vertical: 16.r),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Obx(() => Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                       "Total order (${controller.getCartItems.where((item) => item.stock > 0).length})",
//                                       style: TextStyle(
//                                           fontFamily: "Plus Jakarta Sans",
//                                           fontSize: 18.sp,
//                                           color: Theme.of(context).brightness ==
//                                                   Brightness.light
//                                               ? ColorConstantsTheme.textColor
//                                               : ColorConstantsdarkTheme
//                                                   .textColor,
//                                           fontWeight: FontWeight.w600)),
//                                   Text(
//                                     getIndRupee(
//                                         // controller.getInStockTotalPrice()
//                                         controller.actualPrice),
//                                     style: TextStyle(
//                                         fontFamily: "Plus Jakarta Sans",
//                                         color: Theme.of(context).brightness ==
//                                                 Brightness.light
//                                             ? ColorConstantsTheme.textColor
//                                             : ColorConstantsdarkTheme.textColor,
//                                         fontSize: 18.sp,
//                                         fontWeight: FontWeight.w700),
//                                   ),
//                                 ],
//                               )),
//                           Obx(() {
//                             final isOrderDisabled =
//                                 controller.getFetchedCartItems.isEmpty ||
//                                     controller.actualPrice == 0;
//                             return Column(
//                               children: [
//                                 Padding(
//                                   padding: EdgeInsets.only(top: 16.r),
//                                   child: mini_wid.customElevatedButton(
//                                     textColor: Theme.of(context).brightness ==
//                                             Brightness.light
//                                         ? ColorConstantsTheme.backgroundBoxColor
//                                         : ColorConstantsdarkTheme
//                                             .backgroundBoxColor,
//                                     text: isOrderDisabled
//                                         ? "No items available for order"
//                                         : "Confirm Order",
//                                     backColor: isOrderDisabled
//                                         ? Colors.grey
//                                         : (Theme.of(context).brightness ==
//                                                 Brightness.light
//                                             ? ColorConstantsTheme.primaryColor
//                                             : ColorConstantsdarkTheme
//                                                 .primaryColor),
//                                     onTap: isOrderDisabled
//                                         ? () {}
//                                         : () =>
//                                             overlayLoading(navigateOrderInfo()),
//                                   ),
//                                 ),
//                               ],
//                             );
//                           })
//                         ],
//                       ),
//                     )
//                   ],
//                 );
//               });
//             }),
//       ),
//     );
//   }
// }

class CartPage extends StatefulWidget {
  const CartPage({
    super.key,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late CartController controller;
  late Future<void> _fetchFuture;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CartController>();

    controller.resetFetchCartItems();

    // Create future once and store it
    _fetchFuture = controller.fetchCartProducts();

    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewCart, {});
  }

  // Add method to refresh cart
  Future<void> _refreshCart() async {
    controller.resetFetchCartItems();
    setState(() {
      _fetchFuture = controller.fetchCartProducts();
    });
  }

  Future<void> navigateOrderInfo() async {
    final memberController = Get.find<MemberController>();
    final cartController = Get.find<CartController>();
    final AddressController addressController = Get.find();

    final isGuest = memberController.member == null ||
        memberController.member?.userId == null;

    if (isGuest) {
      Get.to(() => const NewLoginPage());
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
      Get.to(() => const EditProfilePage());
      return;
    }

    cartController.initAddSelection =
        addressController.getAddressList.firstWhere((add) => add.isDefault);

    if (result == OrderValidationResult.success) {
      Get.to(() => const OrderConfirmPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: customAppBar(
          context,
          title: "Shopping Cart",
          // Add refresh action if needed
          // actions: [
          //   IconButton(
          //     icon: Icon(Icons.refresh),
          //     onPressed: _refreshCart,
          //   ),
          // ],
        ),
        body: RefreshIndicator(
          onRefresh: _refreshCart,
          child: FutureBuilder(
            future: _fetchFuture, // Use stored future
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return customLoading();
              }

              // Handle errors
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
                  return SingleChildScrollView(
                    // For RefreshIndicator
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height - 200,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                                "lib/assets/images/modern/cart.svg",
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? ColorConstantsdarkTheme.textColor
                                    : ColorConstantsTheme.greyColor),
                            const SizedBox(height: 20),
                            Text(
                              "Your cart feels lonely!",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontFamily: "Plus Jakarta Sans italic",
                                      fontSize: 18.r,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor),
                            ),
                            Text(
                              "Find something you love and start shopping now!",
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontFamily: "Plus Jakarta Sans italic",
                                      fontSize: 18.r,
                                      fontWeight: FontWeight.w700,
                                      color: ColorConstantsTheme.primaryColor),
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        key: ValueKey(
                            'cart_${controller.getFetchedCartItems.length}'),
                        padding: EdgeInsets.symmetric(horizontal: 20.r),
                        itemCount: controller.getFetchedCartItems.length,
                        itemBuilder: (context, index) {
                          final product = controller.getFetchedCartItems[index];

                          return Column(
                            children: [
                              CartItemWidget(
                                key: ValueKey(
                                    '${product.priceID}_${product.stock}'),
                                cartProductModel: product,
                              ),
                              Divider(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.subtextColor
                                        .withOpacity(0.2)
                                    : ColorConstantsdarkTheme.subtextColor
                                        .withOpacity(0.2),
                                thickness: 1,
                                height: 16.r,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    Container(
                      width: double.infinity,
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
                                      "Total order (${controller.getCartItems.where((item) => item.stock > 0).length})",
                                      style: TextStyle(
                                          fontFamily: "Plus Jakarta Sans",
                                          fontSize: 18.sp,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsTheme.textColor
                                              : ColorConstantsdarkTheme
                                                  .textColor,
                                          fontWeight: FontWeight.w600)),
                                  Text(
                                    getIndRupee(controller.actualPrice),
                                    style: TextStyle(
                                        fontFamily: "Plus Jakarta Sans",
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsTheme.textColor
                                            : ColorConstantsdarkTheme.textColor,
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              )),
                          Obx(() {
                            final isOrderDisabled =
                                controller.getFetchedCartItems.isEmpty ||
                                    controller.actualPrice == 0;
                            return Column(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 16.r),
                                  child: mini_wid.customElevatedButton(
                                    textColor: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.backgroundBoxColor
                                        : ColorConstantsdarkTheme
                                            .backgroundBoxColor,
                                    text: isOrderDisabled
                                        ? "No items available for order"
                                        : "Confirm Order",
                                    backColor: isOrderDisabled
                                        ? Colors.grey
                                        : (Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsTheme.primaryColor
                                            : ColorConstantsdarkTheme
                                                .primaryColor),
                                    onTap: isOrderDisabled
                                        ? () {}
                                        : () =>
                                            overlayLoading(navigateOrderInfo()),
                                  ),
                                ),
                              ],
                            );
                          })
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
