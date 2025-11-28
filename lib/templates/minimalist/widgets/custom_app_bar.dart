/// Company: AppifyRetail.
/// Author: Jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The `CustomDrawer` widget handles displaying user information, such as the profile photo and name, if available.
/// It also contains a list of navigation options like "Home," "About Us," "Notifications," and "Support,".
/// The `customTile` widget is used to create individual list items in the drawer with icons and titles, and `customDivider` adds separation between items.

/// Modifications:
///
///

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/new_login_page.dart';
import '../../../constants/color_constants.dart';
import '../../../controller/main_page_controller.dart';
import '../../../controller/member_controller.dart';
import '../../../controller/product_controller.dart';
import '../pages/login/pages/new_login_page.dart';
import '../utils/modal_sheets.dart';
import '../pages/about/about_us.dart';
import '../pages/home/home_page.dart';
import '../pages/notifications/notification_page.dart';
import '../pages/support/support_page.dart';
import 'mini_widgets.dart';

AppBar customAppBar(BuildContext context, {bool showProfileIcon = true}) {
  return AppBar(
    leading: const CustomDrawer(),
    centerTitle: false,
    titleSpacing: 0,
    leadingWidth: 50.r,
    title: SizedBox(
      height: 55.r,
    ), // Image.asset("lib/assets/images/appify_logo.png" , height: 55.r),
    actions: [
      notificationButton(),
      if (!showProfileIcon) const SizedBox(width: 10),
      if (showProfileIcon) accountButton()
    ],
  );
}

enum DrawerStatus {
  open,
  closed,
}

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  final overlayController = OverlayPortalController();
  final MemberController memberController = Get.find();
  final ProductController productController = Get.find();
  final MainPageController mainPageController = Get.find();

  DrawerStatus _drawerStatus = DrawerStatus.closed;

  void setDrawer() async {
    if (_drawerStatus == DrawerStatus.open) {
      setState(() {
        _drawerStatus = DrawerStatus.closed;
      });
      Future.delayed(
          const Duration(milliseconds: 300), () => overlayController.hide());
    } else {
      overlayController.show();
      Future.delayed(
          const Duration(milliseconds: 50),
          () => setState(() {
                _drawerStatus = DrawerStatus.open;
              }));
    }
  }

  Widget customTile(
      {required String icon, required String title, required Function onTap}) {
    return Semantics(
      button: true,
      enabled: true,
      excludeSemantics: true,
      identifier: "btn_$title",
      onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
      child: ListTile(
        titleAlignment: ListTileTitleAlignment.center,
        contentPadding: EdgeInsets.only(left: 30.r),
        minVerticalPadding: 1,
        dense: true,
        onTap: () {
          setDrawer();
          onTap();
        },
        leading: SvgPicture.asset(
          icon,
          // color: Colors.black,
          color: ColorConstants.textNeutral, //{kusuma}
          width: 20.r,
          height: 20.r,
        ),
        title: Text(title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 16.r,
                color: ColorConstants.textNeutral,
                // color: Colors.black,
                fontWeight: FontWeight.w200)),
      ),
    );
  }

  Widget customDivider() => Divider(
        color: ColorConstants.textNeutral.withOpacity(0.12),
        // color: Colors.black12
      );

  Widget drawer(BuildContext context) {
    final MemberController controller = Get.find();

    return Semantics(
      enabled: true,
      focusable: true,
      identifier: "menu",
      child: Stack(
        children: [
          GestureDetector(
            onTap: () => setDrawer(),
            child: Container(
              width: 1.sw,
              color: ColorConstants.textNeutral.withOpacity(0.45),
              // color: Colors.black45,
            ),
          ),
          AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: _drawerStatus == DrawerStatus.open ? 0 : -0.8.sw,
              top: 0,
              bottom: 0,
              width: 0.8.sw,
              child: Dismissible(
                key: const Key("drawer_dismiss"),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) {
                  setDrawer();
                  overlayController.hide();
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: ColorConstants.boxColor,
                      borderRadius: BorderRadius.only(
                          topRight: Radius.circular(15.r),
                          bottomRight: Radius.circular(15.r))),
                  child: Column(children: [
                    SizedBox(height: 50.r),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: setDrawer,
                        icon: Semantics(
                          excludeSemantics: true,
                          // enabled: true,
                          identifier: "btn_close_side_menu",
                          child: SvgPicture.asset(
                            "lib/assets/icons/x.svg",
                            color: ColorConstants.primaryTextColor,
                          ),
                        ),
                      ),
                    ),
                    if (controller.member != null)
                      Padding(
                        padding: EdgeInsets.only(
                            left: 15.r, right: 15.r, bottom: 40.r),
                        child: Row(
                          children: [
                            Container(
                                width: 70.r,
                                height: 70.r,
                                padding: EdgeInsets.all(15.r),
                                decoration: BoxDecoration(
                                  color: ColorConstants.boxColor,
                                  gradient: ColorConstants.whiteGradient,
                                  boxShadow: ColorConstants.boxShadow,
                                  borderRadius: BorderRadius.circular(55.r),
                                  image: controller.member!.profilePhoto.isURL
                                      ? DecorationImage(
                                          //  fit: BoxFit.cover,
                                          image: CachedNetworkImageProvider(
                                              controller.member!.profilePhoto))
                                      : null,
                                ),
                                child: controller.member!.profilePhoto.isURL
                                    ? null
                                    : SvgPicture.asset(
                                        "lib/assets/icons/minimalist/Profile.svg",
                                        color: ColorConstants.textNeutral,
                                        width: 40.r,
                                        height: 40.r,
                                      )),
                            SizedBox(width: 15.r),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (controller.member!.firstName.isNotEmpty)
                                    Semantics(
                                      enabled: true,
                                      child: Text(controller.member!.firstName,
                                          maxLines: 3,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.3.r,
                                                  fontSize: 16.r,
                                                  height: 1.2.r,
                                                  color: ColorConstants
                                                      .textNeutral
                                                      .withOpacity(0.87)
                                                  // color: Colors.black87
                                                  )),
                                    ),
                                  SizedBox(height: 3.r),
                                  Semantics(
                                    enabled: true,
                                    child: Text(
                                        controller.member!.isRegisteredByMobile
                                            ? controller.member!.mobileNo
                                            : controller.member!.emailId,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                color: ColorConstants
                                                    .textNeutral
                                                    .withOpacity(0.54),
                                                // color: Colors.black54,
                                                fontSize: 13.r,
                                                fontWeight: FontWeight.w600)),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),

                    SizedBox(
                      height: 430.h,
                      child: SingleChildScrollView(
                        child: Column(children: [
                          customTile(
                              icon: "lib/assets/icons/minimalist/Home.svg",
                              title: "Home",
                              onTap: () {
                                Future.delayed(
                                    const Duration(milliseconds: 100), () {
                                  mainPageController.setCurrentIndex = 0;
                                  Get.offAll(() => const HomePage());
                                });
                              }),
                          customDivider(),
                          customTile(
                              icon: "lib/assets/icons/minimalist/About.svg",
                              title: "About Us",
                              onTap: () => Get.to(() => const AboutUs())),
                          customDivider(),
                          if (memberController.member != null)
                            customTile(
                                icon:
                                    "lib/assets/icons/minimalist/Notification.svg",
                                title: "Notifications",
                                onTap: () =>
                                    Get.to(() => const NotificationPage())),
                          if (memberController.member != null) customDivider(),
                          customTile(
                              icon: "lib/assets/icons/minimalist/Phone.svg",
                              title: "Support",
                              onTap: () => Get.to(() => const SupportPage())),
                          customDivider(),
                          if (memberController.member != null)
                            customTile(
                                icon: "lib/assets/icons/minimalist/Logout.svg",
                                title: "Logout",
                                onTap: () => showActionConfirmation(
                                    mainTitle:
                                        "Are you sure that you want to Logout?",
                                    onTap: () {
                                      overlayLoading(controller.logout(
                                          onSucces: () => Get.offAll(
                                              () => const NewLoginPage())));
                                    })),
                        ]),
                      ),
                    ),
                    //  customDivider(),
                    // const Spacer(),
                    Text(
                      "App Version: ${mainPageController.getAppVersion}",
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontSize: 16.r, color: Colors.black26),
                    ),
                    //  Image.asset("lib/assets/images/appify_logo.png" , height: 60.r),
                    SizedBox(height: 25.r),
                  ]),
                ),
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
        controller: overlayController,
        overlayChildBuilder: (context) => drawer(context),
        child: CircleAvatar(
          backgroundColor: Colors.transparent,
          radius: 30.r,
          child: IconButton(
              splashColor: Colors.transparent,
              color: Colors.transparent,
              splashRadius: 24.r,
              onPressed: () {
                FocusScope.of(context).unfocus();
                setDrawer();
              },
              icon: Semantics(
                identifier: "btn_menu",
                excludeSemantics: true,
                child: SvgPicture.asset(
                  "lib/assets/icons/minimalist/Hamburger.svg",
                  // color: Colors.black
                  color: ColorConstants.bigTextColor,
                ),
              )),
        ));
  }
}
