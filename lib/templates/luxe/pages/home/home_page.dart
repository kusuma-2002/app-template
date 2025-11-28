/// Company: AppifyRetail.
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
import 'package:new_big_boss/constants/color_constants.dart';
import '../../../../controller/main_page_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../utils/routes.dart';
import '../../background_screen.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/modal_sheets.dart';
import '../cart/cart_page.dart';
import '../orders/order_page.dart';
import '../profile/account_page.dart';
import 'categories/Product_category.dart';
import 'main_page.dart';

class HomePage extends GetView<MainPageController> {
  HomePage({super.key});

  final pages = [
    const MainPage(),
    const OrdersPage(),
    const CartPage(fromBottomNav: true),
    const ProductCategoryPage(),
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
          showPageExitBottomSheet(
            title: "Are you sure that you want to close the app?",
            context: context,
            onTap: () => SystemNavigator.pop(),
          );
        } else {
          controller.setCurrentIndex = 0;
        }
      },
      child: Backgroundscreen(
        page: Obx(() => SafeArea(
              child: Scaffold(
                backgroundColor:
                    Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.backgroundBoxColor
                        : ColorConstantsdarkThemeT3.backgroundBoxColor,
                resizeToAvoidBottomInset: false,
                body: Stack(
                  children: [
                    pages[controller.currentIndex],
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: BottomNavBar(),
                    ),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}
