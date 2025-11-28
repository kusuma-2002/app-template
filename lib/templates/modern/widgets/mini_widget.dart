/// Company: ThreadNest Fashions.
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

import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:marquee/marquee.dart';
import 'package:new_big_boss/templates/modern/pages/profile/account_page.dart';
import 'package:shimmer/shimmer.dart';
import '../../../constants/color_constants.dart';
import '../../../controller/member_controller.dart';
import '../../../controller/notification_controller.dart';
import '../pages/home/categories/Product_category.dart';
import '../pages/notifications/notifications_page.dart';

Widget appIconWidget() {
  return Image.asset("lib/assets/images/icon_tr.png",
      alignment: Alignment.topCenter,
      fit: BoxFit.cover,
      height: 150.r,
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
Widget searchWidget() {
  return GestureDetector(
    onTap: () => Get.to(() => const ProductCategoryPage()),
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 13.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: ColorConstantsTheme.lightBoxShadow,
        border: Border.all(color: Colors.white, width: 2),
        color: Colors.white,
      ),
      child: Semantics(
        enabled: true,
        button: true,
        focusable: true,
        identifier: "search_btn",
        child: SizedBox(
          height: 20.r,
          width: 250.r,
          child: Marquee(
            text: "Search by Product, Brand or Category Name",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black54,
              fontSize: 12.r,
              letterSpacing: 0.25.r,
            ),
            scrollAxis: Axis.horizontal,
            blankSpace: 50.0,
            velocity: 30.0,
            pauseAfterRound: const Duration(seconds: 1),
            startPadding: 10.0, //
            accelerationDuration: const Duration(seconds: 1),
            decelerationDuration: const Duration(seconds: 1),
          ),
        ),
      ),
    ),
  );
}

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

Widget notificationButton() {
  final NotificationController notificationController = Get.find();
  final MemberController memberController = Get.find();
  return memberController.member == null
      ? SizedBox(width: 15.r)
      : Obx(() {
          final count = notificationController.getUnReadNotifications;
          return Center(
            child: Padding(
              padding: EdgeInsets.only(left: 7.r, right: 5.r),
              child: GestureDetector(
                  onTap: () => Get.to(() => const NotificationPage()),
                  child: Stack(
                    children: [
                      SizedBox(
                          width: 25.r,
                          height: 35.r,
                          child: Semantics(
                            enabled: true,
                            focusable: true,
                            button: true,
                            excludeSemantics: true,
                            identifier: "btn_notifications",
                            child: SvgPicture.asset(
                                "lib/assets/icons/minimalist/Notification.svg",
                                color: Colors.black),
                          )),
                      if (count > 0)
                        Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(2.r),
                              constraints: BoxConstraints(
                                  maxWidth: 16.r, maxHeight: 16.r),
                              decoration: BoxDecoration(
                                color: ColorConstantsTheme.primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                  child: FittedBox(
                                      child: Text(
                                count > 99 ? "99+" : count.toString(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900),
                              ))),
                            ))
                    ],
                  )),
            ),
          );
        });
}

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

Widget title(String title, BuildContext context) {
  return Text(title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
          // fontSize: 32.r,
          fontSize: 32.r,
          // fontWeight: FontWeight.w400,
          // fontFamily: "Nunito",
          fontWeight: FontWeight.w600,
          color: const Color.fromRGBO(15, 15, 15, 1)));
}

Widget accountButton() {
  return Semantics(
    button: true,
    identifier: "btn_profile",
    child: GetBuilder<MemberController>(builder: (controller) {
      return controller.member == null
          ? const SizedBox()
          : Padding(
              padding: EdgeInsets.only(right: 15.r),
              child: GestureDetector(
                  onTap: () => Get.to(() => const AccountPage()),
                  child: controller.member!.profilePhoto.trim().isURL
                      ? Container(
                          width: 36.r,
                          height: 36.r,
                          decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                  image: CachedNetworkImageProvider(
                                      controller.member!.profilePhoto))),
                        )

                      // CircleAvatar(
                      //     backgroundColor: Colors.white.withOpacity(0.3),
                      //     backgroundImage: CachedNetworkImageProvider(
                      //         controller.member!.profilePhoto),
                      //     radius: 18.r)
                      : Container(
                          width: 40.r,
                          height: 40.r,
                          padding: EdgeInsets.all(9.r),
                          decoration:
                              const BoxDecoration(shape: BoxShape.circle),
                          child: SvgPicture.asset(
                              "lib/assets/icons/minimalist/Profile.svg",
                              width: 15.r,
                              color: Colors.black))),
            );
    }),
  );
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
          color: const Color.fromRGBO(15, 15, 15, 1)));
}

Widget customElevatedButton(
    {required String text,
    required Function onTap,
    String? leadIcon,
    Color? leadIconColor,
    bool isLeadIconEdge = false,
    String? trailIcon,
    Color? trailIconColor,
    Color? textColor,
    Color? backColor,
    bool isRounded = false,
    bool smallsize = false,
    bool isTextBold = false,
    isSmall = false}) {
  return Container(
    height: smallsize ? 45 : 60.r,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(isRounded ? 50 : 25.r),
    ),
    child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: backColor ?? ColorConstantsTheme.primaryColor,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: isSmall ? 15.r : 25.r),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isRounded ? 50 : 15))),
        onPressed: () => onTap(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadIcon != null)
              Semantics(
                excludeSemantics: true,
                child: SvgPicture.asset(
                  leadIcon,
                  color: leadIconColor,
                  width: 22.r,
                  height: 22.r,
                ),
              ),
            if (isLeadIconEdge) const Spacer(),
            if (leadIcon != null) SizedBox(width: 15.r),
            Text(text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  letterSpacing: 0.5.r,
                  // fontWeight: isTextBold ? FontWeight.w800 : FontWeight.w600,
                  fontWeight: FontWeight.bold,
                  color: textColor ??
                      (ColorConstantsTheme.isNewDark
                          ? Colors.black
                          : Colors.white.withOpacity(0.95)),
                  fontSize: 12.r,
                )),
            if (trailIcon != null) SizedBox(width: 20.r),
            if (isLeadIconEdge) const Spacer(),
            if (trailIcon != null)
              SvgPicture.asset(trailIcon,
                  width: 20.r,
                  height: 20.r,
                  color: trailIconColor ?? ColorConstantsTheme.primaryColor),
          ],
        )),
  );
}

Widget customNewElevatedButton(
    {required String text,
    required Function onTap,
    String? leadIcon,
    Color? leadIconColor,
    bool isLeadIconEdge = false,
    String? trailIcon,
    Color? trailIconColor,
    Color? textColor,
    Color? backColor,
    bool isRounded = false,
    bool smallsize = false,
    bool isTextBold = false,
    isSmall = false}) {
  return Container(
    height: smallsize ? 45 : 50.r,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(isRounded ? 50 : 15.r),
    ),
    child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: backColor ?? ColorConstantsTheme.primaryColor,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: isSmall ? 15.r : 25.r),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isRounded ? 50 : 10))),
        onPressed: () => onTap(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadIcon != null)
              Semantics(
                excludeSemantics: true,
                child: SvgPicture.asset(
                  leadIcon,
                  color: leadIconColor,
                  width: 22.r,
                  height: 22.r,
                ),
              ),
            if (isLeadIconEdge) const Spacer(),
            if (leadIcon != null) SizedBox(width: 15.r),
            Text(text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  letterSpacing: 0.5.r,
                  // fontWeight: isTextBold ? FontWeight.w800 : FontWeight.w600,
                  fontWeight: FontWeight.bold,
                  color: textColor ??
                      (ColorConstantsTheme.isNewDark
                          ? Colors.black
                          : Colors.white.withOpacity(0.95)),
                  fontSize: 12.r,
                )),
            if (trailIcon != null) SizedBox(width: 20.r),
            if (isLeadIconEdge) const Spacer(),
            if (trailIcon != null)
              SvgPicture.asset(trailIcon,
                  width: 20.r,
                  height: 20.r,
                  color: trailIconColor ?? ColorConstantsTheme.primaryColor),
          ],
        )),
  );
}

Widget customOutlineButton(
    {required String text,
    required Color outlineColor,
    required Function onTap,
    bool isRounded = false,
    isSmall = false,
    Color? bgColor}) {
  return Semantics(
    button: true,
    identifier: "btn_$text",
    // excludeSemantics: true,
    child: InkWell(
        splashColor: outlineColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(15),
        onTap: () => onTap(),
        child: Container(
          height: 60.r,
          padding: EdgeInsets.symmetric(horizontal: isSmall ? 10.r : 25.r),
          decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(isRounded ? 50 : 15),
              border: Border.all(width: 1.2, color: outlineColor)),
          child: Center(
            child: Text(text,
                textAlign: TextAlign.center,
                softWrap: false,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: outlineColor,
                    fontSize: 13.sp,
                    letterSpacing: 0.3.r)),
          ),
        )),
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
          color: ColorConstantsTheme.primaryColor, size: 20));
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
              Theme.of(context).brightness == Brightness.light
                  ? 'lib/assets/icons/modern/line-arrow-left.svg'
                  : 'lib/assets/icons/modern/line-arrow-left1.svg',
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.textColor
                  : ColorConstantsdarkTheme.textColor,
              width: 20.r,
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
                color: ColorConstantsTheme.isDark
                    ? Colors.white54
                    : Colors.black)),
        TextButton(
          onPressed: () => onTap(),
          child: Text(
            buttonText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: ColorConstantsTheme.primaryColor),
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
                color: Theme.of(Get.context!).brightness == Brightness.light
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                strokeWidth: 4.r,
              )
            : CupertinoActivityIndicator(
                color: Theme.of(Get.context!).brightness == Brightness.light
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                radius: 12.r,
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
