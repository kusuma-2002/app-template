import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/gold/pages/support/support_page.dart';
import 'package:url_launcher/link.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../widgets/mini_widget.dart';

class NoAccountPage extends StatelessWidget {
  const NoAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    void openTermsLink(String urlString) async {
      final Uri uri = Uri.parse(urlString);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Could not launch $uri');
      }
    }

    MainPageController mainPageController = Get.find();
    final secondaryTextColor = Theme.of(context).brightness == Brightness.light
        ? ColorConstantsThemeT2.subtextColor
        : ColorConstantsdarkThemeT2.textColor;

    Widget buildMenuItem(
        String svgPath, String title, Color textColor, Function onTap) {
      return ListTile(
        leading: SvgPicture.asset(svgPath,
            width: 24,
            height: 24,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.subtextColor
                : ColorConstantsdarkThemeT2.textColor),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT4.textPrimary
                : Color(0xFFA5995A),
            fontFamily: "Plus Jakata Regular",
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: SvgPicture.asset(
          Theme.of(context).brightness == Brightness.light
              ? "lib/assets/icons/professional/keyboard_arrow_down_light.svg"
              : "lib/assets/icons/professional/keyboard_arrow_down.svg",
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        dense: true,
        onTap: () => onTap(),
      );
    }

    return Container(
      height: double.infinity,
      decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT2.backgroundBoxColor
              : ColorConstantsdarkThemeT4.backgroundColor,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.r), topRight: Radius.circular(15.r))),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 15.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            customElevatedButton(
                text: 'Login/Signup with OTP',
                useGradient: true,
                onTap: () {
                  mainPageController.changeIndex(0);
                  Get.to(const NewLoginPage(loginpage: false));
                }),
            SizedBox(
              height: 12.r,
            ),
            customOutlineButton(
                text: 'Login with password',
                outlineColor: ColorConstantsThemeT4.goldAccent,
                onTap: () {
                  mainPageController.changeIndex(0);
                  Get.to(const NewLoginPage(loginpage: true));
                }),
            SizedBox(
              height: 12.r,
            ),
            Container(
              // margin: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Text(
                      'About us',
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey[600]
                            : ColorConstantsdarkThemeT4.textPrimary,
                        fontSize: 16.sp,
                        fontFamily: "Montserrat",
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    child: Column(
                      children: [
                        _buildMenuItem(
                            "lib/assets/icons/gold/article.svg",
                            "Terms and conditions",
                            () => openTermsLink(
                                "https://appi-fy.ai/terms-conditions/"),
                            context),
                        Link(
                          uri: Uri.parse(StringConstants.privacyUrl),
                          target: LinkTarget.self,
                          builder: (context, openLink) {
                            return _buildMenuItem(
                                "lib/assets/icons/gold/policy.svg",
                                "Privacy policy",
                                () => openLink!(),
                                context);
                          },
                        ),
                        _buildMenuItem("lib/assets/icons/gold/help.svg",
                            "Support", () => Get.to(SupportPage()), context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      String svgPath, String title, VoidCallback onTap, BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      height: 50.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        gradient: LinearGradient(
          colors:  [
            ColorConstantsThemeT4.outlineSecondary,
            ColorConstantsThemeT4.outlinePrimary,
          ],
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: LinearGradient(
            colors: [ColorConstantsThemeT4.outlinePrimary, ColorConstantsThemeT4.outlineSecondary],
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? const Color(0xFFFFFFFF)
                : ColorConstantsdarkThemeT4.backgroundColor,
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(11.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      svgPath,
                      color: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.primaryColor:ColorConstantsdarkThemeT4.primaryColor,
                      width: 24.w,
                      height: 24.w,
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                            fontSize: 14.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT4.textPrimary
                                    : ColorConstantsThemeT4.primaryColorBottom,
                            fontWeight: FontWeight.w400,
                            fontFamily: "Montserrat"),
                      ),
                    ),
                    SvgPicture.asset(
                      color: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.primaryColor:ColorConstantsdarkThemeT4.primaryColor,
                        "lib/assets/icons/gold/gradientarrowdown.svg"),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
