/// Company: ThreadNest Fashions.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The HomePage widget in this Flutter app is the main entry point with a bottom navigation bar for navigating between different pages such as the Home page, Orders, Cart, and Profile.
///  It uses a floating action button for order confirmation.
/// The bottom navigation bar is customizable with icons and labels, and it supports showing a cart animation when there are items in the cart.
/// The page leverages GetX for state management and provides functionality like showing overlay images, navigating to routes, and confirming app exit.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/pages/orders/order_page.dart';
import 'package:new_big_boss/templates/modern/widgets/bottom_nav.dart';
import '../../../../controller/main_page_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../utils/routes.dart';
import '../../background_screen.dart';
import '../../widgets/modal_sheets.dart';
import '../cart/cart_page.dart';
import '../profile/account_page.dart';
import 'categories/Product_category.dart';
import 'main_page.dart';

class HomePage extends GetView<MainPageController> {
  HomePage({super.key});

  final pages = [
    const MainPage(),
    const ProductCategoryPage(),
    const CartPage(),
    const OrdersPage(),
    const AccountPage()
  ];

  @override
  Widget build(BuildContext context) {
    if (Routes.navString.isNotEmpty) {
      final route = Routes.navString;
      CustomLogger.info(
          "<<< route is : <<<< $route   > >> ${controller.currentIndex}  >>.");
      Future.delayed(const Duration(milliseconds: 500), () {
        if (controller.currentIndex != 4) {
          Get.toNamed(route);
        }
        Routes.navString = "";
      });
    }
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (controller.currentIndex == 0) {
          showPageExit(
            title: "Are you sure that you want to close the app?",
            
            context: context,
            onTap: () => SystemNavigator.pop(),
          );
        } else {
          controller.setCurrentIndex = 0;
        }
      },
      child: Backgroundscreen(
        page: Obx(
          () => Scaffold(
              resizeToAvoidBottomInset: false,
              body: Stack(
                children: [
                  pages[controller.currentIndex],
                ],
              ),
              bottomNavigationBar: BottomNavBar()
              // AnimatedBottomNavigationBar.builder(
              //   height: 62.r,
              //   itemCount: navIcons.length,
              //   elevation: 10,
              //   shadow: const BoxShadow(
              //       color: Colors.black12, spreadRadius: 10, blurRadius: 15),
              //   backgroundGradient: LinearGradient(
              //       begin: Alignment.topCenter,
              //       end: Alignment.bottomCenter,
              //       colors: [Colors.white, ColorConstants.scaffoldBgColor]),
              //   tabBuilder: (int index, bool isActive) {
              //     return GestureDetector(
              //       onTap: () => controller.setCurrentIndex = index,
              //       child: Semantics(
              //         button: true,
              //         identifier: "btn_${navItems[index]}",
              //         child: Column(
              //           crossAxisAlignment: CrossAxisAlignment.center,
              //           mainAxisAlignment: MainAxisAlignment.center,
              //           children: [
              //             if (index != 2)
              //               Padding(
              //                 padding: EdgeInsets.only(top: 6.r),
              //                 child: SvgPicture.asset(
              //                   navIcons[index],
              //                   color: isActive
              //                       ? ColorConstants.primaryColor
              //                       : Colors.black,
              //                   width: 24.r,
              //                   height: 24.r,
              //                 ),
              //               ),
              //             if (index == 2)
              //               Stack(
              //                 children: [
              //                   Obx(
              //                     () => cartController.totalItems() > 0
              //                         ? Padding(
              //                             padding: EdgeInsets.only(
              //                                 left: 5.r, right: 5.r, top: 3.r),
              //                             child: Image.asset(
              //                               "lib/assets/images/cart animation 01 1.gif",
              //                               width: 26.r,
              //                               height: 27.r,
              //                             ),
              //                           )
              //                         : Padding(
              //                             padding: EdgeInsets.only(
              //                                 left: 5.r, top: 6.r, right: 5.r),
              //                             child: SvgPicture.asset(
              //                               navIcons[index],
              //                               color: isActive
              //                                   ? ColorConstants.primaryColor
              //                                   : Colors.black,
              //                               width: 24.r,
              //                               height: 24.r,
              //                             ),
              //                           ),
              //                   ),
              //                   Obx(() {
              //                     return cartController.totalItems() > 0
              //                         ? Positioned(
              //                             right: 0,
              //                             top: 1.r,
              //                             child: Container(
              //                               width: 15.r,
              //                               height: 15.r,
              //                               padding: EdgeInsets.all(2.r),
              //                               decoration: BoxDecoration(
              //                                   shape: BoxShape.circle,
              //                                   color: ColorConstants
              //                                       .primaryColor),
              //                               child: Center(
              //                                   child: FittedBox(
              //                                       child: Text(
              //                                 cartController
              //                                     .totalItems()
              //                                     .toString(),
              //                                 textAlign: TextAlign.center,
              //                                 style: Theme.of(context)
              //                                     .textTheme
              //                                     .bodySmall
              //                                     ?.copyWith(
              //                                         color: Colors.white,
              //                                         fontWeight:
              //                                             FontWeight.bold,
              //                                         fontSize: 9.r),
              //                               ))),
              //                             ))
              //                         : const SizedBox();
              //                   })
              //                 ],
              //               ),
              //             Text(
              //               navItems[index],
              //               textAlign: TextAlign.center,
              //               style: Theme.of(context)
              //                   .textTheme
              //                   .bodySmall
              //                   ?.copyWith(
              //                       color: isActive
              //                           ? ColorConstants.primaryColor
              //                           : Colors.black,
              //                       height: 1.3.r,
              //                       fontSize: 13.r,
              //                       fontWeight: FontWeight.w500,
              //                       letterSpacing: 0.2.r),
              //             )
              //           ],
              //         ),
              //       ),
              //     );
              //   },
              //   activeIndex: controller.currentIndex,
              //   gapLocation: GapLocation.center,
              //   notchSmoothness: NotchSmoothness.verySmoothEdge,
              //   leftCornerRadius: 32,
              //   rightCornerRadius: 32,
              //   onTap: (index) => controller.setCurrentIndex = index,
              //   //other params
              // )
              ),
        ),
      ),
    );
  }
}
