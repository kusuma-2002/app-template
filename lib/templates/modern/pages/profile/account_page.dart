import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/templates/modern/pages/address/address_page.dart';
import 'package:new_big_boss/templates/modern/pages/profile/pages/edit_profile_page.dart';
import 'package:new_big_boss/templates/modern/pages/support/support_page.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/modern/widgets/modal_sheets.dart';
import 'package:new_big_boss/utils/custom_logger.dart';
import 'package:url_launcher/link.dart';

import '../../../../constants/string_constants.dart';
import '../../../../utils/mini_func.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({Key? key}) : super(key: key);

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final MemberController memberController = Get.find();

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final scaffoldBackgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final textColor = Theme.of(context).brightness == Brightness.light
        ? ColorConstantsTheme.backgroundBoxColor
        : ColorConstantsTheme.textColor;
    final secondaryTextColor = Theme.of(context).brightness == Brightness.light
        ? ColorConstantsTheme.subtextColor
        : ColorConstantsdarkTheme.textColor;

    final MainPageController mainPageController = Get.find();

    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsTheme.primaryColor
              : ColorConstantsdarkTheme.primaryColor,
          title: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Text(
              "Account",
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsdarkTheme.textColor
                    : ColorConstantsTheme.textColor,
              ),
            ),
          )),
      body: GetBuilder<MemberController>(
        builder: (controller) {
          if (controller.member == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.r),
                      topRight: Radius.circular(20.r),
                    ),
                    child: Container(
                      color: scaffoldBackgroundColor,
                      child: ListView(
                        padding: EdgeInsets.only(top: 24.r),
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.r),
                            child: customElevatedButton(
                              text: "Sign In Now",
                              isTextBold: true,
                              backColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.primaryColor
                                  : ColorConstantsdarkTheme.primaryColor,
                              textColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.backgroundBoxColor
                                  : ColorConstantsdarkTheme.backgroundBoxColor,
                              onTap: () {
                                Get.to(() => const NewLoginPage());
                                try {
                                  final MainPageController homePageController =
                                      Get.find();
                                  homePageController.setCurrentIndex = 0;
                                } catch (e) {
                                  CustomLogger.error(e.toString());
                                }
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 16, top: 28),
                            child: Text(
                              'About us',
                              style: TextStyle(
                                color: secondaryTextColor,
                                fontFamily: "Plus Jakarta Sans",
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Link(
                              uri: Uri.parse(StringConstants.privacyUrl),
                              target: LinkTarget.self,
                              builder: (context, openLink) {
                                return _buildMenuItem(
                                    Theme.of(context).brightness ==
                                            Brightness.light
                                        ? "lib/assets/icons/modern/policy.svg"
                                        : "lib/assets/icons/modern/polic.svg",
                                    "Privacy policy",
                                    secondaryTextColor,
                                    () =>
                                        openLink != null ? openLink() : () {});
                              }),
                          Divider(
                            color: Theme.of(context).brightness ==
                                    Brightness.light
                                ? ColorConstantsTheme.textColor.withOpacity(0.1)
                                : ColorConstantsdarkTheme.textColor,
                            thickness: 1,
                            height: 16.r,
                          ),
                          Link(
                              uri: Uri.parse(StringConstants.termsAndCon),
                              target: LinkTarget.self,
                              builder: (context, openLink) {
                                return _buildMenuItem(
                                    Theme.of(context).brightness ==
                                            Brightness.light
                                        ? "lib/assets/icons/modern/terms.svg"
                                        : "lib/assets/icons/modern/doc.svg",
                                    "Terms and conditions",
                                    secondaryTextColor,
                                    () =>
                                        openLink != null ? openLink() : () {});
                              }),
                          Divider(
                            color: Theme.of(context).brightness ==
                                    Brightness.light
                                ? ColorConstantsTheme.textColor.withOpacity(0.1)
                                : ColorConstantsdarkTheme.textColor,
                            thickness: 1,
                            height: 16.r,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: primaryColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.backgroundBoxColor
                                        .withOpacity(0.2)
                                    : ColorConstantsdarkTheme.backgroundBoxColor
                                        .withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: ClipOval(
                          child: controller.member!.profilePhoto.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: controller.member!.profilePhoto,
                                  fit: BoxFit.cover,
                                  width: 56.w,
                                  height: 56.w,
                                  placeholder: (context, url) => Container(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment(-0.45, -0.45),
                                        end: Alignment(1.25, 1.32),
                                        colors: [
                                          Color(0xFF00E55C),
                                          Color(0xFF0063AF)
                                        ],
                                        stops: [-0.2413, 1.3221],
                                      ),
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment(-0.45, -0.45),
                                        end: Alignment(1.25, 1.32),
                                        colors: [
                                          Color(0xFF00E55C),
                                          Color(0xFF0063AF)
                                        ],
                                        stops: [-0.2413, 1.3221],
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${memberController.member!.firstName.isNotEmpty ? memberController.member!.firstName[0].toUpperCase() : ""}${memberController.member!.lastName.isNotEmpty ? memberController.member!.lastName[0].toUpperCase() : ""}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 22,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment(-0.45, -0.45),
                                      end: Alignment(1.25, 1.32),
                                      colors: [
                                        Color(0xFF00E55C),
                                        Color(0xFF0063AF)
                                      ],
                                      stops: [-0.2413, 1.3221],
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${memberController.member!.firstName.isNotEmpty ? memberController.member!.firstName[0].toUpperCase() : ""}${memberController.member!.lastName.isNotEmpty ? memberController.member!.lastName[0].toUpperCase() : ""}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 22,
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${controller.member?.firstName} ${controller.member?.lastName}',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 18.sp,
                                fontFamily: 'Plus Jakata Regular',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              '${controller.member?.mobileNo}',
                              style: TextStyle(
                                color: textColor,
                                fontFamily: 'Plus Jakata Regular',
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: SvgPicture.asset(
                          Theme.of(context).brightness == Brightness.light
                              ? 'lib/assets/icons/modern/edithicon.svg'
                              : 'lib/assets/icons/modern/edit-2.svg',
                        ),
                        onPressed: () {
                          Get.to(() => const EditProfilePage());
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.r),
                      topRight: Radius.circular(20.r),
                    ),
                    child: Container(
                      padding: EdgeInsets.only(top: 12.h),
                      color: scaffoldBackgroundColor,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              child: _buildMenuItem(
                                  Theme.of(context).brightness ==
                                          Brightness.light
                                      ? "lib/assets/icons/modern/address-book.svg"
                                      : "lib/assets/icons/modern/add2.svg",
                                  'Address book',
                                  secondaryTextColor,
                                  () => Get.to(const AddressPage())),
                            ),
                            Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                      .withOpacity(0.1)
                                  : ColorConstantsdarkTheme.textColor,
                              thickness: 1,
                              height: 16.r,
                            ),
                            _buildMenuItem(
                                Theme.of(context).brightness == Brightness.light
                                    ? "lib/assets/icons/modern/notification-settings-01.svg"
                                    : "lib/assets/icons/modern/notif2.svg",
                                'Notification preferences',
                                secondaryTextColor, () {
                              return notificationPrefernce(context);
                            }),
                            Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                      .withOpacity(0.1)
                                  : ColorConstantsdarkTheme.textColor,
                              thickness: 1,
                              height: 16.r,
                            ),
                            _buildMenuItem(
                                Theme.of(context).brightness == Brightness.light
                                    ? "lib/assets/icons/modern/share-08.svg"
                                    : "lib/assets/icons/modern/share2.svg",
                                'Share our application',
                                secondaryTextColor, () {
                              return overlayLoading(shareApp(
                                  onError: (msg) => overlaySnackBar(
                                      message: msg, error: true)));
                            }),
                            Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                      .withOpacity(0.1)
                                  : ColorConstantsdarkTheme.textColor,
                              thickness: 1,
                              height: 16.r,
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                  left: 16.w, top: 12.h, bottom: 12.h),
                              child: Text(
                                'About us',
                                style: TextStyle(
                                  color: secondaryTextColor,
                                  fontFamily: "Plus Jakarta Sans",
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Link(
                                uri: Uri.parse(StringConstants.privacyUrl),
                                target: LinkTarget.self,
                                builder: (context, openLink) {
                                  return _buildMenuItem(
                                      Theme.of(context).brightness ==
                                              Brightness.light
                                          ? "lib/assets/icons/modern/policy.svg"
                                          : "lib/assets/icons/modern/polic.svg",
                                      "Privacy policy",
                                      secondaryTextColor,
                                      () => openLink != null
                                          ? openLink()
                                          : () {});
                                }),
                            Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                      .withOpacity(0.1)
                                  : ColorConstantsdarkTheme.textColor,
                              thickness: 1,
                              height: 16.r,
                            ),
                            Link(
                                uri: Uri.parse(StringConstants.termsAndCon),
                                target: LinkTarget.self,
                                builder: (context, openLink) {
                                  return _buildMenuItem(
                                      Theme.of(context).brightness ==
                                              Brightness.light
                                          ? "lib/assets/icons/modern/terms.svg"
                                          : "lib/assets/icons/modern/doc.svg",
                                      "Terms and conditions",
                                      secondaryTextColor,
                                      () => openLink != null
                                          ? openLink()
                                          : () {});
                                }),
                            Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                      .withOpacity(0.1)
                                  : ColorConstantsdarkTheme.textColor,
                              thickness: 1,
                              height: 16.r,
                            ),
                            SizedBox(height: 55.h),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                              ),
                              child: Row(
                                children: [
                                  if (controller.member != null)
                                    Expanded(
                                      child: customOutlineButton(
                                          onTap: () => showLogout(context),
                                          text: "Logout",
                                          outlineColor: Theme.of(context)
                                                      .brightness ==
                                                  Brightness.light
                                              ? ColorConstantsTheme.primaryColor
                                              : ColorConstantsdarkTheme
                                                  .primaryColor),
                                    ),
                                  const SizedBox(width: 8),
                                  if (controller.member != null)
                                    Expanded(
                                      child: customElevatedButton(
                                          onTap: () =>
                                              Get.to(() => const SupportPage()),
                                          backColor: Theme.of(context)
                                                      .brightness ==
                                                  Brightness.light
                                              ? ColorConstantsTheme.primaryColor
                                              : ColorConstantsdarkTheme
                                                  .primaryColor,
                                          text: 'Support',
                                          textColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsTheme
                                                      .backgroundBoxColor
                                                  : ColorConstantsdarkTheme
                                                      .backgroundBoxColor),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),
                            Center(
                              child: Text(
                                "App Version: ${mainPageController.getAppVersion}",
                                style: TextStyle(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsTheme.disabledColor
                                      : ColorConstantsdarkTheme.textColor,
                                  fontFamily: "Plus Jakata Sans",
                                  fontWeight: FontWeight.w600,
                                  fontStyle: FontStyle.italic,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                            SizedBox(height: 40.h),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildMenuItem(
      String svgPath, String title, Color textColor, Function onTap) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        padding: EdgeInsets.only(left: 16.w, top: 12, right: 20.h),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      svgPath,
                    ),
                    SizedBox(
                      width: 12.w,
                    ),
                    Text(
                      title,
                      style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: "Plus Jagratha ",
                          color: textColor,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                SvgPicture.asset(
                  "lib/assets/icons/modern/arro.svg",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.subtextColor
                      : ColorConstantsdarkTheme.textColor,
                ),
              ],
            ),
            SizedBox(
              height: 4.h,
            ),
          ],
        ),
      ),
    );
  }
}
