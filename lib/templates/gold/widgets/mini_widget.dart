import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:shimmer/shimmer.dart';

/// Company: AppifyRetail.
/// Author: Jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
///

/// **App Icon Widget**: Displays the app's icon using an image asset with a specified size.
///  **Account Button**: Displays a user profile icon (from the cached network image or a default SVG icon) that navigates to the ProfilePage when tapped.
/// **Search Widget**: A stylized search button that leads to the SearchPage.
///  **Cart Items**: A widget that shows the cart icon, and when tapped, navigates to the CartPage. It also displays the total number of items in the cart if there are any.
///  **Notification Button**: Displays a notification icon with a badge indicating unread notifications. Tapping on it navigates to the NotificationPage.
/// **Title Text**: Displays a title with an optional back arrow that pops the current screen if tapped.
///  **Custom Buttons**: Several custom button widgets are defined, including `customElevatedButton`, `customOutlineButton`, and `customTextTileButton`, each with customizable styles, icons, and actions.
///  **Loading Widgets**: `customLoading` shows a circular loading indicator with a color based on the platform.
/// **Page Initialization**: This widget handles checking the app's state from shared preferences and displays either the HomePage, LoginPage, or OnBoardPage, wrapped in an `UpgradeAlert` for app updates.
/// **Shimmer Effects**: `shimmerEffect` applies a shimmer animation to a child widget, and `shimmerElement` creates a default shimmer element with a specified size.

/// Modifications:
///
///

Widget appIconWidget() {
  return Image.asset("lib/assets/images/template2/logo.png",
      alignment: Alignment.topCenter,
      fit: BoxFit.scaleDown,
      height: 200.r,
      width: 200.r);
}

// Widget accountButton() {
//   return Semantics(
//     button: true,
//     identifier: "btn_profile",
//     child: GetBuilder<MemberController>(builder: (controller) {
//       return controller.member == null
//           ? const SizedBox()
//           : Padding(
//               padding: EdgeInsets.only(right: 15.r),
//               child: GestureDetector(
//                   onTap: () => Get.to(() => const ProfilePage()),
//                   child: controller.member!.profilePhoto.trim().isURL
//                       ? Container(
//                           width: 36.r,
//                           height: 36.r,
//                           decoration: BoxDecoration(
//                               color: Colors.grey.shade300,
//                               shape: BoxShape.circle,
//                               image: DecorationImage(
//                                   image: CachedNetworkImageProvider(
//                                       controller.member!.profilePhoto))),
//                         )

// CircleAvatar(
//     backgroundColor: Colors.white.withOpacity(0.3),
//     backgroundImage: CachedNetworkImageProvider(
//         controller.member!.profilePhoto),
//     radius: 18.r)
//                       : Container(
//                           width: 40.r,
//                           height: 40.r,
//                           padding: EdgeInsets.all(9.r),
//                           decoration:
//                               const BoxDecoration(shape: BoxShape.circle),
//                           child: SvgPicture.asset(
//                               "lib/assets/icons/minimalist/Profile.svg",
//                               width: 15.r,
//                               color: Colors.black))),
//             );
//     }),
//   );
// }

// Widget searchWidget() {
//   return GestureDetector(
//     onTap: () => Get.to(() => const ProductCategoriesScreen()),
//     child: Container(
//       padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 13.r),
//       decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(30),
//           boxShadow: ColorConstants.lightBoxShadow,
//           border: Border.all(color: Colors.white, width: 2),
//           color: Colors.white),
//       child: Semantics(
//         enabled: true,
//         button: true,
//         focusable: true,
//         identifier: "search_btn",
//         child: Text("Search by Product,Brand or Category Name",
//             style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 color: Colors.black54,
//                 fontSize: 12.r,
//                 letterSpacing: 0.25.r)),
//       ),
//     ),
//   );
// }
// Widget searchWidget() {
//   return GestureDetector(
//     onTap: () => Get.to(() => const ProductCategoriesScreen()),
//     child: Container(
//       padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 13.r),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(30),
//         boxShadow: ColorConstants.lightBoxShadow,
//         border: Border.all(color: Colors.white, width: 2),
//         color: Colors.white,
//       ),
//       child: Semantics(
//         enabled: true,
//         button: true,
//         focusable: true,
//         identifier: "search_btn",
//         child: SizedBox(
//           height: 20.r,
//           width: 250.r,
//           child: Marquee(
//             text: "Search by Product, Brand or Category Name",
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               color: Colors.black54,
//               fontSize: 12.r,
//               letterSpacing: 0.25.r,
//             ),
//             scrollAxis: Axis.horizontal,
//             blankSpace: 50.0,
//             velocity: 30.0,
//             pauseAfterRound: const Duration(seconds: 1),
//             startPadding: 10.0, //
//             accelerationDuration: const Duration(seconds: 1),
//             decelerationDuration: const Duration(seconds: 1),
//           ),
//         ),
//       ),
//     ),
//   );
// }

// Widget cartItems({bool showCartIcon = false}) {
//   final CartController cartController = Get.find();
//   return SizedBox(
//     width: 52.r,
//     child: Obx(
//       () => !showCartIcon && cartController.getCartItemsMap.isEmpty
//           ? const SizedBox()
//           : GestureDetector(
//               onTap: () => Get.to(() => const CartPage(
//                     showBackBtn: true,
//                   )),
//               child: Container(
//                 padding: const EdgeInsets.all(3),
//                 decoration: const BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.white12,
//                 ),
//                 child: Stack(
//                   alignment: Alignment.center,
//                   children: [
//                     Padding(
//                         padding: EdgeInsets.all(9.r),
//                         child: Semantics(
//                           identifier: "btn_cart",
//                           button: true,
//                           enabled: true,
//                           excludeSemantics: true,
//                           child: SvgPicture.asset(
//                               "lib/assets/icons/minimalist/Buy.svg",
//                               width: 25.r,
//                               color: Colors.black),
//                         )),
//                     if (cartController.getCartItemsMap.isNotEmpty)
//                       Positioned(
//                           right: 7,
//                           top: 5,
//                           child: SizedBox(
//                             width: 15.r,
//                             height: 15.r,
//                             child: CircleAvatar(
//                               backgroundColor: ColorConstants.primaryColor,
//                               child: FittedBox(
//                                   child: Text(
//                                       cartController.totalItems().toString(),
//                                       textAlign: TextAlign.center,
//                                       style: TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           color: Colors.white,
//                                           fontSize: 10.r))),
//                             ),
//                           ))
//                   ],
//                 ),
//               )),
//     ),
//   );
// }

// Widget notificationButton() {
//   final NotificationController notificationController = Get.find();
//   final MemberController memberController = Get.find();
//   return memberController.member == null
//       ? SizedBox(width: 15.r)
//       : Obx(() {
//           final count = notificationController.getUnReadNotifications;
//           return Center(
//             child: Padding(
//               padding: EdgeInsets.only(left: 7.r, right: 5.r),
//               child: GestureDetector(
//                   onTap: () => Get.to(() => const NotificationPage()),
//                   child: Stack(
//                     children: [
//                       SizedBox(
//                           width: 25.r,
//                           height: 35.r,
//                           child: Semantics(
//                             enabled: true,
//                             focusable: true,
//                             button: true,
//                             excludeSemantics: true,
//                             identifier: "btn_notifications",
//                             child: SvgPicture.asset(
//                                 "lib/assets/icons/minimalist/Notification.svg",
//                                 color: Colors.black),
//                           )),
//                       if (count > 0)
//                         Positioned(
//                             top: 0,
//                             right: 0,
//                             child: Container(
//                               padding: EdgeInsets.all(2.r),
//                               constraints: BoxConstraints(
//                                   maxWidth: 16.r, maxHeight: 16.r),
//                               decoration: BoxDecoration(
//                                 color: ColorConstants.primaryColor,
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Center(
//                                   child: FittedBox(
//                                       child: Text(
//                                 count > 99 ? "99+" : count.toString(),
//                                 style: const TextStyle(
//                                     color: Colors.white,
//                                     fontWeight: FontWeight.w900),
//                               ))),
//                             ))
//                     ],
//                   )),
//             ),
//           );
//         });
// }

Widget titleText(String title, BuildContext context) {
  final backWidget = Navigator.canPop(context)
      ? GestureDetector(
          onTap: () => Get.back(),
          child: Padding(
            padding: EdgeInsets.only(right: 12.r),
            child: Semantics(
              identifier: "btn_back_arrow",
              button: true,
              enabled: true,
              excludeSemantics: true,
              child: SvgPicture.asset(
                "lib/assets/icons/minimalist/Arrow.svg",
                width: 20.r,
                height: 20.r,
                fit: BoxFit.fitHeight,
              ),
            ),
          ))
      : null;
  return Row(
    children: [
      if (backWidget != null) backWidget,
      Semantics(
        enabled: true,
        child: Text(title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 32.r,
                fontWeight: FontWeight.w400,
                color: const Color.fromRGBO(15, 15, 15, 1))),
      ),
    ],
  );
}

Widget title(String title, BuildContext context, [Color? color]) {
  return Text(title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 20.r,
          fontFamily: "Montserrat",
          // letterSpacing: -0.5,
          fontWeight: FontWeight.w600,
          color: color ??
              (Theme.of(Get.context!).brightness == Brightness.light
                  ? ColorConstantsThemeT4.textPrimary
                  : ColorConstantsdarkThemeT4.textPrimary)));
  // color: Theme.of(context).brightness == Brightness.light
  //   ? Colors.black
  //   : Colors.white
}

Widget bigTitle(
    {required String title, double? fontSize, BuildContext? context}) {
  return Text(title,
      style: Theme.of(context!).textTheme.titleLarge?.copyWith(
          // fontSize: 32.r,
          fontSize: fontSize,
          // fontWeight: FontWeight.w400,
          // fontFamily: "Nunito",
          fontWeight: FontWeight.w600,
          color: Theme.of(Get.context!).brightness == Brightness.light
              ? ColorConstantsThemeT2.textColor
              : ColorConstantsdarkThemeT2.textColor));
}

Widget customElevatedButton({
  required String text,
  required Function onTap,
  String? leadIcon,
  Color? leadIconColor,
  bool isLeadIconEdge = false,
  String? trailIcon,
  Color? trailIconColor,
  Color? textColor,
  Color? backColor,
  List<Color>? gradientColors,
  bool useGradient = false,
  bool isRoundedHaf = false,
  bool isRounded = false,
  bool isTextBold = false,
  bool isSmall = false,
  bool isDisabled = false, // NEW PARAM
}) {
  final bool isDarkMode = Theme.of(Get.context!).brightness == Brightness.dark;
  final defaultGradientColors = !isDarkMode
      ? [
          ColorConstantsThemeT4.primaryColor,
          ColorConstantsThemeT4.secondary,
        ]
      : [
          ColorConstantsdarkThemeT4.primaryColor,
          ColorConstantsdarkThemeT4.secondary,
        ];

  final finalGradientColors = gradientColors ?? defaultGradientColors;

  // final bool isDarkMode = Theme.of(Get.context!).brightness == Brightness.dark;
  final bool shouldUseGradient = useGradient || isDarkMode;

  return Opacity(
    opacity: isDisabled ? 0.3 : 1.0, // lower opacity if disabled
    child: Container(
      height: isSmall ? 45 : 53,
      width: isSmall ? 100.w : double.infinity,
      decoration: BoxDecoration(
        gradient: shouldUseGradient
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  ColorConstantsThemeT4.primaryColor,
                  ColorConstantsThemeT4.secondary,
                ],
              )
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  ColorConstantsdarkThemeT4.primaryColor,
                  ColorConstantsdarkThemeT4.secondary,
                ],
              ),
        color: !shouldUseGradient
            ? backColor ?? ColorConstantsThemeT4.primaryColor
            : ColorConstantsdarkThemeT4.primaryColor,
        borderRadius: BorderRadius.circular(isRounded ? 24.r : 8.r),
        border: Border.all(
          color: ColorConstantsThemeT4.borderBtn,
          width: 0.5,
        ),
      ),
      child: Container(
        margin: shouldUseGradient ? const EdgeInsets.all(0.5) : EdgeInsets.zero,
        decoration: BoxDecoration(
          gradient: shouldUseGradient
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: finalGradientColors,
                )
              : null,
          color: !shouldUseGradient
              ? backColor ?? ColorConstantsThemeT4.primaryColor
              : null,
          borderRadius: BorderRadius.circular(isRounded ? 24.r : 7.5.r),
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: shouldUseGradient
                ? Colors.transparent
                : backColor ?? ColorConstantsThemeT4.primaryColor,
            elevation: 0,
            shadowColor: Colors.transparent,
            padding: EdgeInsets.symmetric(horizontal: isSmall ? 15.r : 35.r),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                isRounded ? 24.r : (isRoundedHaf ? 12.r : 7.5.r),
              ),
            ),
          ),
          onPressed: isDisabled ? null : () => onTap(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLeadIconEdge) const Spacer(),
              Text(
                text,
                style: TextStyle(
                  letterSpacing: 0.5.r,
                  fontWeight: isTextBold ? FontWeight.w700 : FontWeight.w400,
                  fontFamily: "Montserrat",
                  color: shouldUseGradient
                      ? (textColor ?? ColorConstantsThemeT4.primaryTextColor)
                      : (textColor ??
                          ColorConstantsdarkThemeT4.primaryTextColor),
                  fontSize: isSmall ? 14.sp : 16.sp,
                ),
              ),
              if (trailIcon != null) SizedBox(width: 20.r),
              if (trailIcon != null)
                SvgPicture.asset(
                  trailIcon,
                  width: 20.r,
                  height: 20.r,
                  color: trailIconColor ?? ColorConstants.primaryLightColor,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget customOutlineButton({
  required String text,
  required Color outlineColor,
  Color? textColor,
  required Function onTap,
  bool isRounded = false,
  bool isRoundedHaf = false,
  bool isSmall = false,
  Color? bgColor,
}) {
  // Auto-detect dark mode
  final bool isDarkMode = Theme.of(Get.context!).brightness == Brightness.dark;

  // Use white colors in dark mode, otherwise use provided colors
  final Color finalOutlineColor = isDarkMode ? Colors.white : outlineColor;
  final Color finalTextColor =
      isDarkMode ? Colors.white : (textColor ?? outlineColor);

  return Semantics(
    button: true,
    identifier: "btn_$text",
    child: InkWell(
      splashColor: finalOutlineColor.withOpacity(0.3),
      borderRadius: BorderRadius.circular(8.r),
      onTap: () => onTap(),
      child: Container(
        height: isSmall ? 45 : 53,
        width: isSmall ? 100 : double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          gradient: LinearGradient(
            begin: Alignment(-0.999, -0.017),
            end: Alignment(0.999, 0.017),
            stops: [0.2224, 0.9977],
            colors: [
              isDarkMode ? Colors.white : ColorConstantsThemeT4.outlinePrimary,
              isDarkMode ? Colors.white : ColorConstantsThemeT4.outlineSecondary
            ],
          ),
        ),
        child: Container(
          margin: EdgeInsets.all(0.5),
          decoration: BoxDecoration(
            color: bgColor ??
                (isDarkMode
                    ? ColorConstantsdarkThemeT4.backgroundColor
                    : Colors.white),
            borderRadius: BorderRadius.circular(7.5.r),
          ),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "Montserrat bold",
                fontWeight: FontWeight.w900,
                color: finalTextColor,
                fontSize: isSmall ? 14.sp : 16.sp,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget customGradientButton({
  required String text,
  required Function onTap,
  bool isRounded = false,
  bool isSmall = false,
  List<Color>? gradientColors,
  Color? textColor,
}) {
  return Semantics(
    button: true,
    identifier: "btn_$text",
    child: InkWell(
      splashColor: Colors.white.withOpacity(0.3),
      borderRadius: BorderRadius.circular(isRounded ? 25.r : 8.r),
      onTap: () => onTap(),
      child: Container(
        height: isSmall ? 40 : 53,
        width: double.infinity,
        decoration: BoxDecoration(
          // Gradient border implementation
          gradient: LinearGradient(
            end: Alignment(-0.999, -0.017),
            begin: Alignment(0.999, 0.017),
            stops: [0.2224, 0.9977],
            colors: gradientColors ??
                [
                  ColorConstantsThemeT4.outlinePrimary,
                  ColorConstantsThemeT4.outlineSecondary,
                ],
          ),
          borderRadius: BorderRadius.circular(7.5.r),
        ),
        child: Container(
          margin: const EdgeInsets.all(0.5),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradientColors ??
                  [
                    ColorConstantsThemeT4.outlinePrimary,
                    ColorConstantsThemeT4.outlineSecondary,
                  ],
            ),
            borderRadius: BorderRadius.circular(isRounded ? 24.5.r : 7.5.r),
          ),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "Montserrat bold",
                fontWeight: FontWeight.w900,
                color: textColor,
                fontSize: isSmall ? 14.sp : 16.sp,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget closeButton({Function? onTap}) {
  return IconButton(
      splashRadius: 20,
      onPressed: () {
        if (onTap != null) {
          onTap();
        }
        Get.back();
      },
      icon: Icon(Icons.close_rounded,
          color: ColorConstants.primaryColor, size: 20));
}

Widget? customBackButton(BuildContext context) {
  return Navigator.canPop(context)
      ? IconButton(
          splashRadius: 20.r,
          onPressed: () => Get.back(),
          icon: Semantics(
            excludeSemantics: true,
            identifier: "btn_back",
            child: SvgPicture.asset(
              "lib/assets/icons/professional/arrow_back.svg",
              width: 17.r,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor,
            ),
          ))
      : null;
}

Widget customTextTileButton(
    BuildContext context, String leadText, String buttonText, Function onTap) {
  return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(leadText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: ColorConstants.isDark ? Colors.white54 : Colors.black)),
        TextButton(
          onPressed: () => onTap(),
          child: Text(
            buttonText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: ColorConstants.primaryColor),
          ),
        )
      ]);
}

void overlayLoading(Future<dynamic> asynFunction) {
  Get.showOverlay(
      opacity: 0.3,
      loadingWidget: customLoading(),
      asyncFunction: () async => asynFunction);
}

Widget customLoading() {
  return Center(
    child:
        // CircularProgressIndicator.adaptive(
        //   backgroundColor: ColorConstants.primaryColor,
        //   strokeWidth: 4.r,
        // )

        (kIsWeb || Platform.isAndroid)
            ? CircularProgressIndicator(
                color:  ColorConstantsThemeT4.primaryColorTop,
                strokeWidth: 4.r,
              )
            : CupertinoActivityIndicator(
                radius: 14.r,
                color: ColorConstantsThemeT4.primaryColorTop,
              ),
  );
}

Widget shimmerEffect({required Widget child}) {
  return Shimmer.fromColors(
      baseColor: const Color.fromARGB(17, 0, 0, 0),
      highlightColor: Colors.black12,
      // direction: ShimmerDirection.,
      period: const Duration(seconds: 2),
      child: child);
}

Widget shimmerElement(
    {double width = 50, double height = 50, double radius = 8}) {
  return shimmerEffect(
      child: Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(radius)),
  ));
}

Future<bool> showPageExitBottomSheet({
  required BuildContext context,
  required Function onTap,
  String? title,
}) async {
  bool isConfirmed = false;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).brightness == Brightness.light
        ? ColorConstantsTheme.backgroundBoxColor
        : ColorConstantsdarkTheme.backgroundBoxColor,
    builder: (context) {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsTheme.backgroundBoxColor
              : ColorConstantsdarkTheme.backgroundBoxColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 20.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title ?? "Are you sure you want to cancel the order?",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14.r,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
            ),
            SizedBox(height: 20.r),
            customElevatedButton(
              isSmall: true,
              isRounded: true,
              backColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor,
              text: "Yes",
              textColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsdarkTheme.textColor
                  : ColorConstantsTheme.textColor,
              onTap: () {
                isConfirmed = true;
                Navigator.of(context).pop();
                onTap();
              },
            ),
            SizedBox(height: 10.r),
            customOutlineButton(
                isSmall: true,
                text: "No",
                onTap: () {
                  isConfirmed = false;
                  Navigator.of(context).pop();
                },
                outlineColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                textColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.textColor
                    : ColorConstantsdarkThemeT4.textPrimary),
          ],
        ),
      );
    },
  );

  return isConfirmed;
}
