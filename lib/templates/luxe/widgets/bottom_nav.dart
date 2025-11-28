import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import '../../../controller/cart_controller.dart';

class BottomNavBar extends GetView<MainPageController> {
  BottomNavBar({super.key});

  final CartController cartController = Get.find();

  Widget _buildNavItem(
    BuildContext context,
    String iconPath,
    String label,
    int index, {
    int? count,
  }) {
    final isSelected = controller.currentIndex == index;
    final brightness = Theme.of(context).brightness;

    final iconColor = isSelected
        ? (brightness == Brightness.light
            ? ColorConstantsThemeT3.primaryColor
            : ColorConstantsdarkThemeT3.primaryColor)
        : (brightness == Brightness.light
            ? ColorConstantsThemeT3.subtextColor
            : ColorConstantsdarkThemeT3.textColor);

    return GestureDetector(
      onTap: () => controller.setCurrentIndex = index,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 80.w,
        padding: EdgeInsets.only(
          top: 8.h, // Reduced top padding to make room for the indicator
          bottom: 6.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8.h), // Space for the icon and label
            Stack(
              clipBehavior: Clip.none,
              children: [
                SvgPicture.asset(
                  iconPath,
                  height: 18.h,
                  width: 18.w,
                  color: iconColor,
                ),
                if (count != null && count > 0)
                  Positioned(
                    right: -6.w,
                    top: -6.h,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: brightness == Brightness.light
                            ? ColorConstantsThemeT3.deleteIconColor
                            : ColorConstantsdarkThemeT3.deleteIconColor,
                        shape: BoxShape.circle,
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16.w,
                        minHeight: 16.h,
                      ),
                      child: Center(
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontFamily: "Lato",
                            color: brightness == Brightness.light
                                ? ColorConstantsThemeT3.backgroundBoxColor
                                : ColorConstantsdarkThemeT3.textColor,
                            fontSize: 9.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                fontFamily: "Lato",
                fontSize: 9.sp,
                color: iconColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primaryColor = brightness == Brightness.light
        ? ColorConstantsThemeT3.primaryColor
        : ColorConstantsdarkThemeT3.primaryColor;

    return Obx(
      () => Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            clipBehavior: Clip.hardEdge,
            height: 60.h,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.disabledColor
                      : Colors.transparent,
                  offset: const Offset(0, -1),
                  blurRadius: 1,
                ),
              ],
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.backgroundBoxColor
                  : const Color(0xFF000000),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.h),
                topRight: Radius.circular(20.h),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context,
                  "lib/assets/icons/luxe/home.svg",
                  "Home",
                  0,
                ),
                Obx(
                  () => _buildNavItem(
                    context,
                    "lib/assets/icons/luxe/shopping_cart.svg",
                    "Cart",
                    2,
                    count: cartController.totalItems(),
                  ),
                ),
                _buildNavItem(
                  context,
                  "lib/assets/icons/luxe/orders.svg",
                  "Orders",
                  1,
                ),
                _buildNavItem(
                  context,
                  "lib/assets/icons/luxe/category.svg",
                  "Category",
                  3,
                ),
              ],
            ),
          ),
          Positioned(
            top: -1.h,
            left: 22.w +
                (controller.currentIndex == 0
                    ? 0
                    : controller.currentIndex == 2
                        ? 80.w
                        : controller.currentIndex == 1
                            ? 160.w
                            : 240.w),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 2.h,
              width: 80.w,
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(2.h),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
