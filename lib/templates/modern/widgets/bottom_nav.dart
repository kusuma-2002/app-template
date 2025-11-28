import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';

import '../../../controller/cart_controller.dart';

class BottomNavBar extends GetView<MainPageController> {
  BottomNavBar({
    super.key,
  });

  final CartController cartController = Get.find();

  Widget _buildNavItem(
    String svgPath,
    int index, {
    int? count,
  }) {
    final isLightMode = Theme.of(Get.context!).brightness == Brightness.light;
    final isSelected = controller.currentIndex == index;

    Color iconColor = isSelected
        ? (isLightMode
            ? ColorConstantsTheme.primaryColor
            : ColorConstantsdarkTheme.primaryColor)
        : (isLightMode
            ? ColorConstantsTheme.subtextColor
            : ColorConstantsdarkTheme.textColor);

    Color badgeColor = isLightMode
        ? ColorConstantsTheme.primaryColor
        : ColorConstantsdarkTheme.primaryColor;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SvgPicture.asset(
          svgPath,
          height: 22.r,
          width: 22.r,
          color: iconColor,
        ),
        if (count != null && count > 0)
          Positioned(
            right: -4,
            top: 0,
            child: Container(
              height: 8.r,
              width: 8.r,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLightMode = Theme.of(context).brightness == Brightness.light;

    return Obx(
      () => SafeArea(
        top: false,
        bottom: false,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0.r),
              topRight: Radius.circular(20.0.r),
            ),
            boxShadow: [
              BoxShadow(
                color: isLightMode
                    ? ColorConstantsTheme.subtextColor.withOpacity(0.2)
                    : ColorConstantsdarkTheme.textColor.withOpacity(0.1),
                blurRadius: 1,
                spreadRadius: 0.2.r,
              ),
            ],
          ),
          child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0.r),
                topRight: Radius.circular(20.0.r),
              ),
              // child: SizedBox(
              //   height: MediaQuery.of(context).size.height/9,
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                currentIndex: controller.currentIndex,
                onTap: (index) => controller.setCurrentIndex = index,
                selectedItemColor: isLightMode
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                unselectedItemColor: isLightMode
                    ? ColorConstantsTheme.subtextColor
                    : ColorConstantsdarkTheme.textColor,
                selectedLabelStyle: TextStyle(
                  fontSize: 10.sp, // Custom font size
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: TextStyle(fontSize: 10.sp),
                iconSize: 24.r, // Controls the overall icon size
                items: [
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(
                          bottom: 4.h), // Controls icon-label gap
                      child:
                          _buildNavItem("lib/assets/icons/modern/home.svg", 0),
                    ),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: _buildNavItem(
                          "lib/assets/icons/modern/layers.svg", 1),
                    ),
                    label: 'Categories',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: _buildNavItem(
                        "lib/assets/icons/modern/cart.svg",
                        2,
                        count: cartController.totalItems(),
                      ),
                    ),
                    label: 'Cart',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: _buildNavItem(
                          "lib/assets/icons/modern/orders.svg", 3),
                    ),
                    label: 'Orders',
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: _buildNavItem(
                          "lib/assets/icons/modern/account.svg", 4),
                    ),
                    label: 'Account',
                  ),
                ],
              )),
          // ),
        ),
      ),
    );
  }
}
