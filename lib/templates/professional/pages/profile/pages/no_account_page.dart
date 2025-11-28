import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/professional/pages/auth/new_pages/login_page.dart';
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
            color: textColor,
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
              : ColorConstantsdarkThemeT2.backgroundBoxColor,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.r), topRight: Radius.circular(15.r))),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.r, vertical: 15.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            customOutlineButton(
                text: 'Login with password',
                outlineColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkThemeT2.primaryColor,
                onTap: () {
                  mainPageController.changeIndex(0);
                  Get.to(const NewLoginPage(loginpage: true));
                }),
            SizedBox(
              height: 12.r,
            ),
            customOutlineButton(
                text: 'Login/Signup with OTP',
                outlineColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkThemeT2.primaryColor,
                onTap: () {
                  mainPageController.changeIndex(0);
                  Get.to(const NewLoginPage(loginpage: false));
                }),
            SizedBox(
              height: 12.r,
            ),
            Text(
              'About us',
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.subtextColor
                      : ColorConstantsdarkThemeT2.subtextColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 16.r),
            ),
            buildMenuItem(
                "lib/assets/icons/professional/policy.svg",
                'Privacy policy',
                secondaryTextColor,
                () => openTermsLink(StringConstants.privacyUrl)),
            Divider(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor,
              thickness: 0.2,
              height: 1,
            ),
            buildMenuItem(
                "lib/assets/icons/professional/document-validation.svg",
                'Terms and conditions',
                secondaryTextColor,
                () => openTermsLink(StringConstants.termsAndCon)),
          ],
        ),
      ),
    );
  }
}
