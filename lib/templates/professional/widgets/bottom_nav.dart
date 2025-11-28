import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import '../../../controller/cart_controller.dart';

// class BottomNavBar extends StatelessWidget {
//   const BottomNavBar({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final MainPageController controller = Get.find();
//     final CartController cartController = Get.find();

//     return Obx(
//       () {
//         final selectedIndex = controller.currentIndex;

//         return Container(
//           padding: EdgeInsets.symmetric(horizontal: 12.w),
//           // height: 60.h,
//           decoration: BoxDecoration(
//             color: Theme.of(context).brightness == Brightness.light
//                 ? Colors.white
//                 : const Color(0xFF1D1B20),
//             borderRadius: BorderRadius.only(
//               topLeft: Radius.circular(24.r),
//               topRight: Radius.circular(24.r),
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 6,
//                 offset: Offset(0, -2.h),
//               ),
//             ],
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: List.generate(5, (index) {
//               final isSelected = selectedIndex == index;

//               final iconPath = [
//                 "lib/assets/icons/professional/home.svg",
//                 "lib/assets/icons/professional/box.svg",
//                 "lib/assets/icons/professional/shopping_cart.svg",
//                 "lib/assets/icons/professional/category.svg",
//                 "lib/assets/icons/professional/person.svg",
//               ][index];

//               final selectedIconPath = [
//                 "lib/assets/icons/professional/home_selected.svg",
//                 "lib/assets/icons/professional/box_selected.svg",
//                 "lib/assets/icons/professional/shopping_cart_selected.svg",
//                 "lib/assets/icons/professional/category_selected.svg",
//                 "lib/assets/icons/professional/person_selected.svg",
//               ][index];

//               return GestureDetector(
//                 onTap: () => controller.setCurrentIndex = index,
//                 child: SizedBox(
//                   width: 60.w,
//                   height: 60.h,
//                   child: Stack(
//                     clipBehavior: Clip.none,
//                     alignment: Alignment.center,
//                     children: [
//                       if (isSelected)
//                         Positioned(
//                           top: -16.h,
//                           child: Container(
//                             height: 70.h,
//                             width: 70.w,
//                             decoration: BoxDecoration(
//                               color: Theme.of(context).brightness ==
//                                       Brightness.light
//                                   ? ColorConstantsThemeT2.primaryColor
//                                   : ColorConstantsdarkThemeT2.primaryColor,
//                               shape: BoxShape.circle,
//                               border: Border.all(
//                                 color: Theme.of(context).brightness ==
//                                         Brightness.light
//                                     ? Colors.white
//                                     : const Color(0xFF1D1B20),
//                                 width: 4.w,
//                               ),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.15),
//                                   blurRadius: 6.r,
//                                   offset: Offset(0, 4.h),
//                                 ),
//                               ],
//                             ),
//                             child: Center(
//                               child: SvgPicture.asset(
//                                 selectedIconPath,
//                                 height: 24.h,
//                                 width: 24.w,
//                                 color: Theme.of(context).brightness ==
//                                         Brightness.light
//                                     ? Colors.white
//                                     : Colors.white,
//                               ),
//                             ),
//                           ),
//                         )
//                       else
//                         SvgPicture.asset(
//                           iconPath,
//                           height: 24.h,
//                           width: 24.w,
//                           color:
//                               Theme.of(context).brightness == Brightness.light
//                                   ? ColorConstantsThemeT2.primaryColor
//                                   : ColorConstantsdarkThemeT2.primaryColor,
//                         ),
//                       if (index == 2 && cartController.totalItems() > 0)
//                         Positioned(
//                           right: isSelected ? 8.w : 14.w,
//                           top: isSelected ? 2.h : 16.h,
//                           child: Container(
//                             height: 10.h,
//                             width: 10.w,
//                             decoration: BoxDecoration(
//                               color: Colors.red,
//                               shape: BoxShape.circle,
//                               border: Border.all(
//                                 color: Colors.white,
//                                 width: 1.5.w,
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               );
//             }),
//           ),
//         );
//       },
//     );
//   }
// }

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final MainPageController controller = Get.find();
    final CartController cartController = Get.find();

    return Obx(
      () {
        final selectedIndex = controller.currentIndex;

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : const Color(0xFF1D1B20),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.r),
              topRight: Radius.circular(24.r),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 6,
                offset: Offset(0, -2.h),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(5, (index) {
              final isSelected = selectedIndex == index;

              final iconPath = [
                "lib/assets/icons/professional/home.svg",
                "lib/assets/icons/professional/box.svg",
                "lib/assets/icons/professional/shopping_cart.svg",
                "lib/assets/icons/professional/category.svg",
                "lib/assets/icons/professional/person.svg",
              ][index];

              final selectedIconPath = [
                "lib/assets/icons/professional/home_selected.svg",
                "lib/assets/icons/professional/box_selected.svg",
                "lib/assets/icons/professional/shopping_cart_selected.svg",
                "lib/assets/icons/professional/category_selected.svg",
                "lib/assets/icons/professional/person_selected.svg",
              ][index];

              return GestureDetector(
                onTap: () => controller.setCurrentIndex = index,
                child: SizedBox(
                  width: 60.w,
                  height: 60.h,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      // Always present - unselected icon
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOutCubic,
                        opacity: isSelected ? 0.0 : 1.0,
                        child: SvgPicture.asset(
                          iconPath,
                          height: 24.h,
                          width: 24.w,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor,
                        ),
                      ),

                      // Always present - selected icon with animation
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 600),
                        // curve: Curves.easeInOutQuart,
                        curve: Curves.linear,
                        top: isSelected ? -24.h : 20.h,
                        left: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 450),
                          // curve: Curves.easeInOutCubic,
                          curve: Curves.linear,
                          opacity: isSelected ? 1.0 : 0.0,
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 550),
                            // curve: Curves.easeInOutBack,
                            curve: Curves.linear,
                            scale: isSelected ? 1.0 : 0.8,
                            child: Container(
                              height: 80.h,
                              width: 80.w,
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT2.primaryColor
                                    : ColorConstantsdarkThemeT2.primaryColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? Colors.white
                                      : const Color(0xFF1D1B20),
                                  width: 4.w,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 6.r,
                                    offset: Offset(0, 4.h),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  selectedIconPath,
                                  height: 24.h,
                                  width: 24.w,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (index == 2 && cartController.totalItems() > 0)
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 600),
                          // curve: Curves.easeInOut,
                          curve: Curves.linear,
                          right: isSelected ? 10.w : 14.w,
                          top: isSelected ? -4.h : 16.h,
                          child: Container(
                            height: 10.h,
                            width: 10.w,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5.w,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
