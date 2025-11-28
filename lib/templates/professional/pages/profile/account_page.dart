import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/professional/get_started.dart';
import 'package:new_big_boss/templates/professional/pages/address/address_page.dart';

import 'package:new_big_boss/templates/professional/pages/profile/pages/edit_profile_page.dart';
import 'package:new_big_boss/templates/professional/pages/profile/pages/no_account_page.dart';
import 'package:new_big_boss/templates/professional/pages/support/support_page.dart';
import 'package:new_big_boss/templates/professional/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/professional/widgets/mini_widget.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../constants/string_constants.dart';
import '../../../../utils/mini_func.dart';
import '../../widgets/modal_sheets.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({Key? key}) : super(key: key);

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final MemberController memberController = Get.find();
  MainPageController mainPageController = Get.find();

  void openTermsLink(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch $uri');
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = ColorConstantsThemeT2.primaryColor;
    final textColor = Theme.of(context).brightness == Brightness.light
        ? ColorConstantsThemeT2.textColor
        : ColorConstantsdarkThemeT2.textColor;
    final secondaryTextColor = Theme.of(context).brightness == Brightness.light
        ? ColorConstantsdarkThemeT2.textColor
        : ColorConstantsThemeT2.textColor;
    final thickness =
        Theme.of(context).brightness == Brightness.light ? 0.2 : 1.0;

    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
          backgroundColor: ColorConstantsThemeT2.primaryColor,
          title: Padding(
            padding: EdgeInsets.only(left: 7.sp),
            child: title('Account', context, Colors.white),
          )),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.r),
        child: GetBuilder<MemberController>(builder: (controller) {
          if (controller.member == null) {
            return const NoAccountPage();
          }

          return Stack(
            children: [
              Positioned(
                top: 45.h,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsdarkThemeT2.textColor
                        : ColorConstantsThemeT2.textColor,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30.r),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 11.r),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 54.h,
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: Column(
                              children: [
                                Text(
                                  'Hello!',
                                  style: TextStyle(
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT2.subtextColor
                                          : ColorConstantsdarkThemeT2.textColor,
                                      fontSize: 24.r,
                                      fontWeight: FontWeight.bold),
                                ),
                                controller.member!.firstName != ""
                                    ? Center(
                                        child: Text(
                                          '${controller.member!.firstName} ${controller.member!.lastName}',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.light
                                                    ? ColorConstantsThemeT2
                                                        .subtextColor
                                                    : ColorConstantsdarkThemeT2
                                                        .textColor,
                                            fontSize: 18.r,
                                            fontFamily: 'Plus Jakata Regular',
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      )
                                    : const SizedBox(),
                                Text(
                                  '+91 ${controller.member!.mobileNo}',
                                  style: TextStyle(
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT2.subtextColor
                                        : ColorConstantsdarkThemeT2.textColor,
                                    fontFamily: 'Plus Jakata Regular',
                                    fontSize: 14.r,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 10.h,
                          ),
                          buildMenuItem(
                            'lib/assets/icons/professional/address-book.svg',
                            'Address  book',
                            secondaryTextColor,
                            () => Get.to(() => const AddressPage(
                                  showtitle: true,
                                )),
                          ),
                          Opacity(
                            opacity: 0.2.r,
                            child: Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsdarkThemeT2.subtextColor,
                              thickness: thickness,
                              height: 1.h,
                            ),
                          ),
                          buildMenuItem(
                              'lib/assets/icons/professional/notification-settings-01.svg',
                              'Notification  preferences',
                              secondaryTextColor, () {
                            notificationPrefernce(context);
                          }),
                          Opacity(
                            opacity: 0.2.r,
                            child: Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsdarkThemeT2.subtextColor,
                              thickness: thickness,
                              height: 1,
                            ),
                          ),
                          buildMenuItem(
                              'lib/assets/icons/professional/share-08.svg',
                              'Share  our  application',
                              secondaryTextColor, () {
                            overlayLoading(shareApp(
                                onError: (msg) => overlaySnackBar(
                                    message: msg, error: true)));
                          }),
                          Opacity(
                            opacity: 0.2.r,
                            child: Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsdarkThemeT2.subtextColor,
                              thickness: thickness,
                              height: 1,
                            ),
                          ),
                          SizedBox(
                            height: 12.r,
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 15.w),
                            child: Text(
                              'About us',
                              style: TextStyle(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.subtextColor
                                      : ColorConstantsdarkThemeT2.subtextColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16.r),
                            ),
                          ),
                          Link(
                              uri: Uri.parse(StringConstants.privacyUrl),
                              target: LinkTarget.self,
                              builder: (context, openLink) {
                                return buildMenuItem(
                                    "lib/assets/icons/professional/policy.svg",
                                    "Privacy  policy",
                                    secondaryTextColor,
                                    () => openLink!());
                              }),
                          Opacity(
                            opacity: 0.2.r,
                            child: Divider(
                              color: textColor,
                              thickness: thickness,
                              height: 1,
                            ),
                          ),
                          // Link(
                          //   uri: Uri.parse(StringConstants.termsAndCon),
                          //   target: LinkTarget.self,
                          //   builder: (context, openLink) {
                          //     return buildMenuItem(
                          //         "lib/assets/icons/professional/document-validation.svg",
                          //         "Terms and Conditions",
                          //         secondaryTextColor,
                          //         () => openTermsLink(
                          //             StringConstants.termsAndCon));
                          //   },
                          // ),
                          GestureDetector(
                            onTap: () =>
                                openTermsLink(StringConstants.termsAndCon),
                            child: buildMenuItem(
                              "lib/assets/icons/professional/document-validation.svg",
                              "Terms  and  conditions",
                              secondaryTextColor,
                              () => openTermsLink(
                                  "https://appi-fy.ai/terms-conditions/"),
                            ),
                          ),
                          Opacity(
                            opacity: 0.2.r,
                            child: Divider(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsdarkThemeT2.subtextColor,
                              thickness: thickness,
                              height: 1.h,
                            ),
                          ),

                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: customOutlineButton(
                                    isRoundedHaf: true,
                                    text: 'Logout',
                                    onTap: () {
                                      showPageExitDialog(
                                          title:
                                              'Are you sure that you want to Logout of your account',
                                          context: context,
                                          onTap: () {
                                            overlayLoading(controller.logout(
                                                onSucces: () => Get.offAll(
                                                    () => const GetStarted())));
                                          });
                                    },
                                    outlineColor:
                                        Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.primaryColor
                                            : ColorConstantsdarkThemeT2
                                                .primaryColor),
                              ),
                              SizedBox(
                                width: 7.r,
                              ),
                              Expanded(
                                child: customElevatedButton(
                                  isRounded: true,
                                  backColor: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.primaryColor
                                      : ColorConstantsdarkThemeT2.primaryColor,
                                  text: 'Support',
                                  onTap: () {
                                    Get.to(() => const SupportPage());
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 18,
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              "App Version: ${mainPageController.getAppVersion}",
                              style: TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT2.disabledColor
                                    : ColorConstantsdarkThemeT2.subtextColor,
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0.h,
                left: 109.w,
                child: Stack(
                  children: [
                    Container(
                      height: 100.h,
                      width: 100.w,
                      decoration: BoxDecoration(
                          color: ColorConstantsThemeT2.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsdarkThemeT2.textColor
                                  : ColorConstantsThemeT2.textColor,
                              width: 3.0.h)),
                      child: ClipOval(
                        child: controller.member!.profilePhoto.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: controller.member!.profilePhoto,
                                fit: BoxFit.cover,
                              )
                            : Center(
                                child: Text(
                                  '${controller.member!.firstName.isNotEmpty ? controller.member!.firstName[0].toUpperCase() : ''}${controller.member!.lastName.isNotEmpty ? controller.member!.lastName[0].toUpperCase() : ''}',
                                  style: TextStyle(
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsdarkThemeT2.textColor
                                        : ColorConstantsThemeT2.buttontextcolor,
                                    fontSize: 40.r,
                                    fontFamily: 'Plus Jakata Regular',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                        right: 0.w,
                        top: 3.h,
                        child: GestureDetector(
                          onTap: () => Get.to(() => const ProfileEditScreen()),
                          child: Container(
                            height: 28.h,
                            width: 33.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12.r),
                                  topRight: Radius.circular(12.r),
                                  bottomLeft: Radius.circular(12.r),
                                  bottomRight: Radius.circular(12.r)),
                              // shape: BoxShape.circle,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsdarkThemeT2.textColor
                                  : ColorConstantsThemeT2.buttontextcolor,
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                'lib/assets/icons/professional/edit.svg',
                                height: 15.r,
                                width: 15.r,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget buildMenuItem(
      String svgPath, String title, Color textColor, Function onTap) {
    return ListTile(
      leading: SvgPicture.asset(
        svgPath,
        width: 24.r,
        height: 24.r,
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT2.subtextColor
            : ColorConstantsdarkThemeT2.textColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          letterSpacing: 0,
          fontSize: 14.r,
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT2.subtextColor
              : ColorConstantsdarkThemeT2.textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: SvgPicture.asset(
        Theme.of(context).brightness == Brightness.light
            ? "lib/assets/icons/professional/keyboard_arrow_down_light.svg"
            : "lib/assets/icons/professional/keyboard_arrow_down.svg",
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      dense: true,
      onTap: () => onTap(),
    );
  }
}
