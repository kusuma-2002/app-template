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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final MainPageController controller = Get.find();
  final pages = [
    MainPage(),
    const ProductCategoryPage(),
     OrdersPage(),
    const CartPage(),
    const AccountPage(),
  ];

  bool isKeyboardOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkKeyboard();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    _checkKeyboard();
  }

  void _checkKeyboard() {
    final bottomInset = WidgetsBinding.instance.window.viewInsets.bottom;
    final keyboardIsOpen = bottomInset > 0.0;
    if (isKeyboardOpen != keyboardIsOpen) {
      setState(() {
        isKeyboardOpen = keyboardIsOpen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Handle route navigation if any
    if (Routes.navString.isNotEmpty) {
      final route = Routes.navString;
      CustomLogger.info("<<< route is : <<<< $route   > >> ${controller.currentIndex}  >>.");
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
           backgroundColor:Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.backgroundColor:ColorConstantsdarkThemeT4.backgroundColor,
            resizeToAvoidBottomInset: true,
            body: Stack(
              children: [
                pages[controller.currentIndex],
                if (controller.isAnimating)
                  AnimatedBuilder(
                    animation: controller.animation,
                    builder: (context, child) {
                      final slideDirection = controller.targetIndex > controller.currentIndex
                          ? const Offset(1.0, 0.0)
                          : const Offset(-1.0, 0.0);

                      return Opacity(
                        opacity: Curves.easeInCubic.transform(controller.animation.value),
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: slideDirection,
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: controller.animationController,
                              curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
                            ),
                          ),
                          child: pages[controller.targetIndex],
                        ),
                      );
                    },
                  ),
              ],
            ),
            bottomNavigationBar: isKeyboardOpen ? const SizedBox.shrink() : const BottomNavBar(),
          ),
        ),
      ),
    );
  }
}
