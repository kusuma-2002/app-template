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

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/cart_controller.dart';
import '../../../../controller/main_page_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../utils/modal_sheets.dart';
import '../../../../utils/routes.dart';
import '../background_screen.dart';
import '../cart/cart_page.dart';
import '../orders/new_orders_page.dart';
import '../profile/profile_page.dart';
import 'main_page.dart';

class HomePage extends GetView<MainPageController> {
  const HomePage({super.key});

  final pages = const [
    MainPage(),
    OrdersScreen(),
    CartPage(),
    ProfilePage(showBackBtn: false),
    // OrderConfirmPage()
  ];

  @override
  Widget build(BuildContext context) {
    List<String> navIcons = [
      "lib/assets/icons/minimalist/Home.svg",
      "lib/assets/icons/minimalist/Bag.svg",
      "lib/assets/icons/minimalist/Buy.svg",
      "lib/assets/icons/minimalist/Profile.svg",
    ];

    List<String> navItems = [
      "Home",
      "Orders",
      "Cart",
      "Profile",
    ];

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

    final CartController cartController = Get.find();
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (controller.currentIndex == 0) {
          showPageExitDialog(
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
              // backgroundColor: ColorConstants.scaffoldBgColor, //{kusuma added}
              resizeToAvoidBottomInset: false,
              body: Stack(
                children: [
                  pages[controller.currentIndex],
                ],
              ),
              // floatingActionButtonLocation:
              //     FloatingActionButtonLocation.centerDocked,
              // floatingActionButton: Semantics(
              //     identifier: "btn_order_confirmation",
              //     enabled: true,
              //     focusable: true,
              //     button: true,
              //     onTap: () => controller.setCurrentIndex = 4,
              //     excludeSemantics: true,
              // child: Container(
              //   decoration: BoxDecoration(shape: BoxShape.circle),
              //   width: 35.r,
              //   height: 35.r,
              // )
              // FloatingActionButton(
              //     backgroundColor: Colors.black,
              //     shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(40)),
              //     onPressed: () => controller.setCurrentIndex = 4,
              //     child: SvgPicture.asset("lib/assets/icons/Wallet.svg",
              //         color: Colors.white, width: 35.r, height: 35.r)),
              // ),
              bottomNavigationBar: AnimatedBottomNavigationBar.builder(
                height: 62.r,
                itemCount: navIcons.length,
                elevation: 10,
                shadow: const BoxShadow(
                    color: Colors.black12, spreadRadius: 10, blurRadius: 15),
                // backgroundGradient: LinearGradient(
                //     begin: Alignment.topCenter,
                //     end: Alignment.bottomCenter,
                //     colors: [Colors.white, ColorConstants.scaffoldBgColor]),
                tabBuilder: (int index, bool isActive) {
                  return GestureDetector(
                    onTap: () => controller.setCurrentIndex = index,
                    child: Semantics(
                      button: true,
                      identifier: "btn_${navItems[index]}",
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (index != 2)
                            Padding(
                              padding: EdgeInsets.only(top: 6.r),
                              child: SvgPicture.asset(
                                navIcons[index],
                                color: isActive
                                    ? ColorConstants.primaryIconColor
                                    // ColorConstants.primaryColor{kusuma}
                                    : ColorConstants.secondaryTextColor,
                                // Colors.black,
                                width: 24.r,
                                height: 24.r,
                              ),
                            ),
                          if (index == 2)
                            Stack(
                              children: [
                                Obx(
                                  () => cartController.totalItems() > 0
                                      ? Padding(
                                          padding: EdgeInsets.only(
                                              left: 5.r, right: 5.r, top: 3.r),
                                          child: Image.asset(
                                            "lib/assets/images/minimalist/cart animation 01 1.gif",
                                            width: 26.r,
                                            height: 27.r,
                                            color:
                                                ColorConstants.primaryIconColor,
                                          ),
                                        )
                                      : Padding(
                                          padding: EdgeInsets.only(
                                              left: 5.r, top: 6.r, right: 5.r),
                                          child: SvgPicture.asset(
                                            navIcons[index],
                                            color: isActive
                                                ? ColorConstants
                                                    .primaryIconColor
                                                // ColorConstants.primaryColor{kusuma}
                                                : ColorConstants
                                                    .secondaryTextColor,
                                            // Colors.black,
                                            width: 24.r,
                                            height: 24.r,
                                          ),
                                        ),
                                ),
                                Obx(() {
                                  return cartController.totalItems() > 0
                                      ? Positioned(
                                          right: 4,
                                          top: 5.r,
                                          child: Container(
                                            width: 10.r,
                                            height: 10.r,
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: ColorConstants
                                                    .primaryIconColor
                                                // ColorConstants.primaryColor,{kusuma}
                                                ),
                                          ),
                                        )
                                      : const SizedBox();
                                })
                              ],
                            ),
                          Text(
                            navItems[index],
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isActive
                                        ? ColorConstants.primaryIconColor
                                        // ColorConstants.primaryColor{kusuma}
                                        : ColorConstants.secondaryTextColor,
                                    //  Colors.black,
                                    height: 1.3.r,
                                    fontSize: 13.r,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.2.r),
                          )
                        ],
                      ),
                    ),
                  );
                },
                activeIndex: controller.currentIndex,
                gapLocation: GapLocation.none,
                notchSmoothness: NotchSmoothness.verySmoothEdge,
                leftCornerRadius: 22,
                rightCornerRadius: 22,
                onTap: (index) => controller.setCurrentIndex = index,
              )),
        ),
      ),
    );
  }
}
