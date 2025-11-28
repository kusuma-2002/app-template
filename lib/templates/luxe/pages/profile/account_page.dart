import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/luxe/background_screen.dart';
import 'package:url_launcher/link.dart';
import '../../../../constants/string_constants.dart';
import '../../../../utils/mini_func.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../../widgets/modal_sheets.dart';
import '../address/address_page.dart';
import '../auth/new_pages/login_page.dart';
import '../support/support_page.dart';
import 'pages/edit_profile_page.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({Key? key}) : super(key: key);

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final MemberController memberController = Get.find();

  @override
  Widget build(BuildContext context) {
    final isLightTheme = Theme.of(context).brightness == Brightness.light;
    final secondaryTextColor = isLightTheme
        ? ColorConstantsThemeT3.subtextColor
        : ColorConstantsdarkThemeT3.textColor;

    final MainPageController mainPageController = Get.find();

    return Backgroundscreen(
      page: SafeArea(
        child: Scaffold(
          backgroundColor:
              //  isLightTheme
              //     ? ColorConstantsThemeT3.backgroundBoxColor
              //     : ColorConstantsdarkThemeT3.primartdarkColor,
              memberController.member != null
                  ? isLightTheme
                      ? ColorConstantsThemeT3.backgroundBoxColor
                      : ColorConstantsdarkThemeT3.primartdarkColor
                  : isLightTheme
                      ? ColorConstantsThemeT3.disabledColor.withOpacity(0.2)
                      : ColorConstantsdarkThemeT3.primartdarkColor,
          appBar: AppBar(
            // backgroundColor: isLightTheme
            //     ? ColorConstantsThemeT3.primaryColor
            //     : ColorConstantsdarkThemeT3.backgroundBoxColor,
            backgroundColor: memberController.member != null
                ? isLightTheme
                    ? ColorConstantsThemeT3.primaryColor
                    : ColorConstantsdarkThemeT3.backgroundBoxColor
                : isLightTheme
                    ? ColorConstantsThemeT3.backgroundBoxColor
                    : ColorConstantsdarkThemeT3.backgroundBoxColor,
            leading: Padding(
              padding: EdgeInsets.only(left: 10.w),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  size: 23.r,
                  color: memberController.member != null
                      ? isLightTheme
                          ? ColorConstantsThemeT3.backgroundBoxColor
                          : ColorConstantsdarkThemeT3.textColor
                      : isLightTheme
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                ),
                onPressed: () => Get.back(),
              ),
            ),
            title: Padding(
              padding: EdgeInsets.only(left: 85.w),
              child: Text(
                "Profile",
                style: TextStyle(
                  fontFamily: "Lato",
                  fontSize: 18.r,
                  fontWeight: FontWeight.w600,
                  color: memberController.member != null
                      ? isLightTheme
                          ? ColorConstantsThemeT3.backgroundBoxColor
                          : ColorConstantsdarkThemeT3.textColor
                      : isLightTheme
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                ),
              ),
            ),
          ),
          body: GetBuilder<MemberController>(
            builder: (controller) {
              final member = controller.member;

              if (member == null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 20.h),
                      child: customElevatedButton(
                        text: 'Login with password',
                        backColor: isLightTheme
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.primaryColor,
                        onTap: () =>
                            Get.to(const NewLoginPage(loginpage: true)),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                      ),
                      child: customOutlineButton(
                        text: 'Login/Signup with OTP',
                        outlineColor: isLightTheme
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.primaryColor,
                        onTap: () =>
                            Get.to(const NewLoginPage(loginpage: false)),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                      ),
                      child: Text(
                        'About us',
                        style: TextStyle(
                          fontFamily: "Lato",
                          color: secondaryTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 16.r,
                        ),
                      ),
                    ),
                    SizedBox(height: 15.h),
                    Link(
                        uri: Uri.parse(StringConstants.termsAndCon),
                        target: LinkTarget.self,
                        builder: (context, openLink) {
                          return _buildMenuItem(
                              Theme.of(context).brightness == Brightness.light
                                  ? "lib/assets/icons/luxe/terms.svg"
                                  : "lib/assets/icons/luxe/terms2.svg",
                              "Terms and conditions",
                              secondaryTextColor,
                              () => openLink != null ? openLink() : () {});
                        }),
                    SizedBox(height: 12.h),
                    Link(
                        uri: Uri.parse(StringConstants.privacyUrl),
                        target: LinkTarget.self,
                        builder: (context, openLink) {
                          return _buildMenuItem(
                              Theme.of(context).brightness == Brightness.light
                                  ? "lib/assets/icons/luxe/policy.svg"
                                  : "lib/assets/icons/luxe/policy2.svg",
                              "Privacy policy",
                              secondaryTextColor,
                              () => openLink != null ? openLink() : () {});
                        }),
                    SizedBox(height: 12.h),
                    _buildMenuItem(
                      isLightTheme
                          ? "lib/assets/icons/luxe/support.svg"
                          : "lib/assets/icons/luxe/support2.svg",
                      'Support',
                      secondaryTextColor,
                      () => Get.to(() => const SupportPage()),
                    ),
                    const Spacer(),
                    Padding(
                      padding: EdgeInsets.only(bottom: 20.h),
                      child: Center(
                        child: Text(
                          "App Version: ${mainPageController.getAppVersion}",
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontStyle: FontStyle.italic,
                            color: isLightTheme
                                ? ColorConstantsThemeT3.disabledColor
                                : ColorConstantsdarkThemeT3.textColor
                                    .withOpacity(0.7),
                            fontSize: 13.r,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1.r,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              final initials =
                  '${member.firstName.isNotEmpty ? member.firstName[0].toUpperCase() : ''}${member.lastName.isNotEmpty ? member.lastName[0].toUpperCase() : ''}';

              return Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                        color: isLightTheme
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.backgroundBoxColor,
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(30.r),
                            bottomRight: Radius.circular(30.r))),
                    child: GestureDetector(
                      onTap: () => Get.to(() => const EditProfilePage()),
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: 20.w, right: 20.w, bottom: 25.h, top: 10.h),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isLightTheme
                                ? ColorConstantsThemeT3.backgroundBoxColor
                                : ColorConstantsdarkThemeT3.primartdarkColor,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: isLightTheme
                                  ? ColorConstantsThemeT3.disabledColor
                                  : ColorConstantsdarkThemeT3.textColor,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  gradient: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.loginGradient
                                      : ColorConstantsdarkThemeT3
                                          .primaryGradient,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: member.profilePhoto.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: member.profilePhoto,
                                          fit: BoxFit.cover,
                                        )
                                      : Center(
                                          child: Text(
                                            initials,
                                            style: TextStyle(
                                              fontFamily: "Lato",
                                              color: ColorConstantsThemeT3
                                                  .backgroundBoxColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 22,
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
                                      '${member.firstName} ${member.lastName}',
                                      style: TextStyle(
                                        fontFamily: "Lato",
                                        color: secondaryTextColor,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      member.mobileNo,
                                      style: TextStyle(
                                        fontFamily: "Lato",
                                        color: secondaryTextColor,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: isLightTheme
                          ? ColorConstantsThemeT3.backgroundBoxColor
                          : ColorConstantsdarkThemeT3.primartdarkColor,
                      child: ListView(
                        padding: EdgeInsets.only(top: 20.h),
                        children: [
                          _buildMenuItem(
                            isLightTheme
                                ? "lib/assets/icons/luxe/address_book.svg"
                                : "lib/assets/icons/luxe/address_book2.svg",
                            'Address book',
                            secondaryTextColor,
                            () => Get.to(
                                () => const AddressPage(showtitle: true)),
                          ),
                          SizedBox(height: 10.h),
                          _buildMenuItem(
                            isLightTheme
                                ? "lib/assets/icons/luxe/notification_settings.svg"
                                : "lib/assets/icons/luxe/notification_settings2.svg",
                            'Notification preferences',
                            secondaryTextColor,
                            () => notificationPrefernce(context),
                          ),
                          SizedBox(height: 10.h),
                          _buildMenuItem(
                            isLightTheme
                                ? "lib/assets/icons/luxe/share.svg"
                                : "lib/assets/icons/luxe/share2.svg",
                            'Share our application',
                            secondaryTextColor,
                            () => overlayLoading(shareApp(
                              onError: (msg) =>
                                  overlaySnackBar(message: msg, error: true),
                            )),
                          ),
                          SizedBox(height: 12.h),
                          Padding(
                            padding: EdgeInsets.only(left: 20.w),
                            child: Text(
                              'About us',
                              style: TextStyle(
                                fontFamily: "Lato",
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                        .withOpacity(0.7)
                                    : ColorConstantsdarkThemeT3.textColor,
                                fontSize: 15.r,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: 13.h),
                          Link(
                              uri: Uri.parse(StringConstants.termsAndCon),
                              target: LinkTarget.self,
                              builder: (context, openLink) {
                                return _buildMenuItem(
                                    Theme.of(context).brightness ==
                                            Brightness.light
                                        ? "lib/assets/icons/luxe/terms.svg"
                                        : "lib/assets/icons/luxe/terms2.svg",
                                    "Terms and conditions",
                                    secondaryTextColor,
                                    () =>
                                        openLink != null ? openLink() : () {});
                              }),
                          SizedBox(height: 10.h),
                          Link(
                              uri: Uri.parse(StringConstants.privacyUrl),
                              target: LinkTarget.self,
                              builder: (context, openLink) {
                                return _buildMenuItem(
                                    Theme.of(context).brightness ==
                                            Brightness.light
                                        ? "lib/assets/icons/luxe/policy.svg"
                                        : "lib/assets/icons/luxe/policy2.svg",
                                    "Privacy policy",
                                    secondaryTextColor,
                                    () =>
                                        openLink != null ? openLink() : () {});
                              }),
                          SizedBox(height: 10.h),
                          _buildMenuItem(
                            isLightTheme
                                ? "lib/assets/icons/luxe/support.svg"
                                : "lib/assets/icons/luxe/support2.svg",
                            'Support',
                            secondaryTextColor,
                            () => Get.to(() => const SupportPage()),
                          ),
                          SizedBox(height: 25.h),
                          Center(
                            child: Text(
                              "App Version: ${mainPageController.getAppVersion}",
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                fontFamily: "Lato",
                                color: isLightTheme
                                    ? ColorConstantsThemeT3.disabledColor
                                        .withOpacity(0.5)
                                    : ColorConstantsdarkThemeT3.textColor,
                                fontSize: 13.r,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.1.r,
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 22.w),
                            child: Row(
                              children: [
                                Expanded(
                                  child: customOutlineButton(
                                    onTap: () => showLogout(context),
                                    text: "Logout",
                                    outlineColor: isLightTheme
                                        ? ColorConstantsThemeT3.primaryColor
                                        : ColorConstantsdarkThemeT3
                                            .primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      String svgPath, String title, Color textColor, VoidCallback onTap) {
    final isLightTheme = Theme.of(context).brightness == Brightness.light;

    return Padding(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isLightTheme
                ? ColorConstantsThemeT3.disabledColor
                : ColorConstantsdarkThemeT3.textColor,
          ),
        ),
        child: ListTile(
          leading: SvgPicture.asset(svgPath, width: 24, height: 24),
          title: Text(
            title,
            style: TextStyle(
              fontFamily: "Lato",
              fontSize: 13.sp,
              color: isLightTheme
                  ? ColorConstantsThemeT3.subtextColor.withOpacity(0.9)
                  : ColorConstantsdarkThemeT3.textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: Padding(
            padding: const EdgeInsets.only(right: 20),
            child: SvgPicture.asset(
              "lib/assets/icons/luxe/right_arrow.svg",
              color: isLightTheme
                  ? ColorConstantsThemeT3.subtextColor.withOpacity(0.9)
                  : ColorConstantsdarkThemeT3.textColor,
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          dense: true,
          onTap: onTap,
        ),
      ),
    );
  }
}
