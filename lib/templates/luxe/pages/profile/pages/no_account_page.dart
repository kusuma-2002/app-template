import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../constants/color_constants.dart';
import '../../../widgets/mini_widget.dart';
import '../../auth/new_pages/login_page.dart';

class NoAccountPage extends StatelessWidget {
  const NoAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final secondaryTextColor = Theme.of(context).brightness == Brightness.light
        ? ColorConstantsThemeT3.subtextColor
        : ColorConstantsdarkThemeT3.textColor;
    Widget buildMenuItem(
        String svgPath, String title, Color textColor, Function onTap) {
      return ListTile(
        leading: SvgPicture.asset(svgPath,
            width: 24.w,
            height: 24.h,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.subtextColor
                : ColorConstantsdarkThemeT3.textColor),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: textColor,
            fontFamily: "Lato",
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: SvgPicture.asset(
          Theme.of(context).brightness == Brightness.light
              ? "lib/assets/icons/luxe/keyboard_arrow_down_light.svg"
              : "lib/assets/icons/luxe/keyboard_arrow_down.svg",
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
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.r), topRight: Radius.circular(15.r))),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            customOutlineButton(
                text: 'Login with password',
                outlineColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.primaryColor
                    : ColorConstantsdarkThemeT3.primaryColor,
                onTap: () {
                  Get.to(const NewLoginPage(loginpage: true));
                }),
            SizedBox(
              height: 12.h,
            ),
            customOutlineButton(
                text: 'Login/Signup with OTP',
                outlineColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.primaryColor
                    : ColorConstantsdarkThemeT3.primaryColor,
                onTap: () {
                  Get.to(const NewLoginPage(loginpage: false));
                }),
            SizedBox(
              height: 12.h,
            ),
            Text(
              'About us',
              style: TextStyle(
                  fontFamily: "Lato",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.subtextColor
                      : ColorConstantsdarkThemeT3.subtextColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 16.r),
            ),
            buildMenuItem(
                Theme.of(context).brightness == Brightness.light
                    ? "lib/assets/icons/luxe/policy.svg"
                    : "lib/assets/icons/luxe/policy2.svg",
                'Privacy policy',
                secondaryTextColor,
                () {}),
            Divider(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.textColor
                  : ColorConstantsdarkThemeT3.textColor,
              thickness: 0.2,
              height: 1,
            ),
            buildMenuItem(
                Theme.of(context).brightness == Brightness.light
                    ? "lib/assets/icons/luxe/terms.svg"
                    : "lib/assets/icons/luxe/terms2.svg",
                'Terms and conditions',
                secondaryTextColor,
                () {}),
          ],
        ),
      ),
    );
  }
}
