/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `ProfilePage` displays the user's profile information, including their name, contact details, and profile photo, with an option to edit the profile.
/// It offers various features like managing address book, notification preferences, sharing the app, and accessing support.
///  Additionally, users can log out with a confirmation dialog.
///
/// Modifications:
///
///

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/main_page_controller.dart';
import '../../../../controller/member_controller.dart';
import '../../../../utils/mini_func.dart';
import '../../utils/modal_sheets.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import '../address/address_page.dart';
import '../background_screen.dart';
import '../login/pages/new_login_page.dart';
import '../support/support_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends GetView<MemberController> {
  final bool showBackBtn;
  const ProfilePage({super.key, this.showBackBtn = true});

  @override
  Widget build(BuildContext context) {
    Widget getMoreProfile(String icon, String text, Function onTap) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.r, vertical: 8.r),
        child: Semantics(
          button: true,
          identifier: "btn_$text",
          excludeSemantics: true,
          onTap: () => onTap(),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            splashColor: ColorConstants.backgroundBoxColor,
            onTap: () => onTap(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 25.r, vertical: 15.r),
              decoration: BoxDecoration(
                  color: ColorConstants.isDark
                      ? const Color.fromARGB(1, 59, 49, 50)
                      : ColorConstants.boxColor,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: ColorConstants.boxShadow),
              child: Row(
                children: [
                  SvgPicture.asset(icon,
                      color: Colors.black54, width: 20.r, height: 20.r),
                  SizedBox(width: 12.r),
                  Text(text,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: ColorConstants.isDark
                              ? Colors.white
                              : Colors.black54,
                          fontSize: 14.r))
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: customAppBar(context, showProfileIcon: false),
        body:
            ListView(padding: EdgeInsets.symmetric(horizontal: 8.r), children: [
          Padding(
              padding: EdgeInsets.only(left: 12.r, right: 20.r, bottom: 20.r),
              child: showBackBtn
                  ? titleText("Profile", context)
                  : title("Profile", context)),
          GetBuilder<MemberController>(builder: (_) {
            return controller.member == null
                ? Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.r, vertical: 15.r),
                    child: customElevatedButton(
                      text: "Sign In Now",
                      isTextBold: true,
                      onTap: () {
                        Get.to(() => const NewLoginPage());
                        final MainPageController homePageController =
                            Get.find();
                        homePageController.setCurrentIndex = 0;
                      },
                    ))
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.r),
                    child: Row(children: [
                      Container(
                        width: 75.r,
                        height: 75.r,
                        padding: EdgeInsets.all(15.r),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          image: controller.member!.profilePhoto.isURL
                              ? DecorationImage(
                                  fit: BoxFit.cover,
                                  image: CachedNetworkImageProvider(
                                      controller.member!.profilePhoto))
                              : null,
                        ),
                        child: controller.member!.profilePhoto.isURL
                            ? null
                            : SvgPicture.asset(
                                "lib/assets/icons/minimalist/Profile.svg",
                                color: ColorConstants.primaryTextColor,
                                width: 40.spMin,
                                height: 40.spMin,
                              ),
                      ),
                      SizedBox(width: 15.r),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (controller.member!.firstName.isNotEmpty)
                            Semantics(
                              enabled: true,
                              child: Text(
                                controller.member!.firstName,
                                maxLines: 3,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.3.r,
                                        fontSize: 16.r,
                                        height: 1.2.r,
                                        color: ColorConstants.isDark
                                            ? Colors.white
                                            : ColorConstants.bigTextColor
                                        //  Colors.black87,
                                        ),
                              ),
                            ),
                          if (controller.member!.firstName.isNotEmpty)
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
                                    color: ColorConstants.bigTextColor,
                                    // color: Colors.black54,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.r,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: 110.r,
                            height: 34.r,
                            child: Semantics(
                              button: true,
                              identifier: "btn_edit_profile",
                              enabled: true,
                              focusable: true,
                              excludeSemantics: true,
                              onTap: () =>
                                  Get.to(() => const EditProfilePage()),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.all(5.r),
                                  backgroundColor:
                                      ColorConstants.buttonBackColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                ),
                                onPressed: () =>
                                    Get.to(() => const EditProfilePage()),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Edit Profile",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            // color: Colors.white,
                                            color:
                                                ColorConstants.buttonTextcolor,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.4.r,
                                            fontSize: 12.r,
                                          ),
                                    ),
                                    SizedBox(width: 8.r),
                                    SvgPicture.asset(
                                      "lib/assets/icons/Edit.svg",
                                      // color: Colors.white,
                                      color: ColorConstants.buttonTextcolor,
                                      width: 17.r,
                                      height: 17.r,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ))
                    ]));

            // ListTile(
            //     leading: Container(
            //       width: 55.spMin,
            //       height: 55.spMin,
            //       padding: EdgeInsets.all(15.r),
            //       decoration: BoxDecoration(
            //         color: Colors.white,
            //         borderRadius: BorderRadius.circular(55.r),
            //         image: controller.member!.profilePhoto.isURL
            //             ? DecorationImage(
            //                 image: CachedNetworkImageProvider(
            //                     controller.member!.profilePhoto))
            //             : null,
            //       ),
            //       child: controller.member!.profilePhoto.isURL
            //           ? null
            //           : SvgPicture.asset(
            //               "lib/assets/icons/Profile.svg",
            //               color: ColorConstants.primaryColor,
            //               width: 40.spMin,
            //               height: 40.spMin,
            //             ),
            //     ),
            //     title: Semantics(
            //       enabled: true,
            //       child: Text(
            //         controller.member!.firstName,
            //         maxLines: 1,
            //         style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            //               fontWeight: FontWeight.w600,
            //               letterSpacing: 0.3.r,
            //               fontSize: 16.r,
            //               color: ColorConstants.isDark
            //                   ? Colors.white
            //                   : Colors.black87,
            //             ),
            //       ),
            //     ),
            //     subtitle: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Semantics(
            //           enabled: true,
            //           child: Text(
            //             controller.member!.isRegisteredByMobile
            //                 ? controller.member!.mobileNo
            //                 : controller.member!.emailId,
            //             style:
            //                 Theme.of(context).textTheme.bodySmall?.copyWith(
            //                       color: ColorConstants.isDark
            //                           ? Colors.white
            //                           : Colors.black54,
            //                       fontSize: 13.r,
            //                     ),
            //           ),
            //         ),
            //         const SizedBox(height: 8),
            //         SizedBox(
            //           width: 110.r,
            //           height: 34.r,
            //           child: Semantics(
            //             button: true,
            //             identifier: "btn_edit_profile",
            //             enabled: true,
            //             focusable: true,
            //             excludeSemantics: true,
            //             onTap: () => Get.to(() => const EditProfilePage()),
            //             child: ElevatedButton(
            //               style: ElevatedButton.styleFrom(
            //                 padding: EdgeInsets.all(5.r),
            //                 backgroundColor: ColorConstants.primaryColor,
            //                 shape: RoundedRectangleBorder(
            //                   borderRadius: BorderRadius.circular(10.r),
            //                 ),
            //               ),
            //               onPressed: () =>
            //                   Get.to(() => const EditProfilePage()),
            //               child: Row(
            //                 mainAxisAlignment: MainAxisAlignment.center,
            //                 children: [
            //                   Text(
            //                     "Edit Profile",
            //                     style: Theme.of(context)
            //                         .textTheme
            //                         .bodySmall
            //                         ?.copyWith(
            //                           color: Colors.white,
            //                           fontWeight: FontWeight.bold,
            //                           letterSpacing: 0.4.r,
            //                           fontSize: 12.r,
            //                         ),
            //                   ),
            //                   SizedBox(width: 8.r),
            //                   SvgPicture.asset(
            //                     "lib/assets/icons/Edit.svg",
            //                     color: Colors.white,
            //                     width: 17.r,
            //                     height: 17.r,
            //                   ),
            //                 ],
            //               ),
            //             ),
            //           ),
            //         ),
            //       ],
            //     ),
            //   );
          }),
          const SizedBox(height: 30),
          if (controller.member != null)
            getMoreProfile("lib/assets/icons/minimalist/Location.svg",
                "Address Book", () => Get.to(() => const AddressPage())),
          // if (controller.member != null)
          //   getMoreProfile("lib/assets/icons/minimalist/Location.svg", "new Orders",
          //       () => Get.to(() => OrdersScreen())),
          if (controller.member != null)
            getMoreProfile(
                "lib/assets/icons/minimalist/Notification.svg",
                "Notification Preferences",
                () => notificationPrefernce(context)),
          getMoreProfile(
              "lib/assets/icons/minimalist/Upload.svg",
              "Share the App",
              () => overlayLoading(shareApp(
                  onError: (msg) =>
                      overlaySnackBar(message: msg, error: true)))),
          if (controller.member != null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 15.w, horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                      child: customElevatedButton(
                          text: "Support",
                          leadIcon: "lib/assets/icons/minimalist/Phone.svg",
                          leadIconColor: ColorConstants.buttonTextcolor,
                          isRounded: true,
                          isSmall: true,
                          onTap: () => Get.to(() => const SupportPage()))),
                  SizedBox(width: 17.r),
                  Expanded(
                      child: customElevatedButton(
                          text: "Logout",
                          leadIcon: "lib/assets/icons/minimalist/Logout.svg",
                          leadIconColor: ColorConstants.buttonTextcolor,
                          isRounded: true,
                          isSmall: true,
                          onTap: () => showPageExitDialog(
                              title: "Are you sure that you want to Logout?",
                              context: context,
                              onTap: () => overlayLoading(controller.logout(
                                  onSucces: () => Get.offAll(
                                      () => const NewLoginPage())))))),
                ],
              ),
            ),
          const SizedBox(height: 100)
        ]),
      ),
    );
  }
}
