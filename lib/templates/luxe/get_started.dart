import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../constants/color_constants.dart';
import 'pages/auth/new_pages/login_page.dart';
import 'widgets/mini_widget.dart';

class GetStarted extends StatelessWidget {
  const GetStarted({super.key});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.loginGradient
              : ColorConstantsdarkThemeT3.primaryGradient,
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(top: 170.h),
              child: Image.asset(
                "lib/assets/images/luxe/logo.png",
              ),
            ),
            const Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
              decoration: BoxDecoration(
                color: isLight
                    ? ColorConstantsThemeT3.backgroundBoxColor
                    : ColorConstantsdarkThemeT3.backgroundBoxColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Shop smarter,\nfaster, And better.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.textColor
                            : ColorConstantsdarkThemeT3.textColor,
                        fontSize: 25.r,
                        fontFamily: "Lato Italic",
                        fontWeight: FontWeight.w900,
                        height: 1.h,
                        letterSpacing: 0.r),
                  ),
                  SizedBox(
                    height: 24.h,
                  ),
                  customElevatedButton(
                    onTap: () {
                      Get.to(() => const NewLoginPage(loginpage: true));
                    },
                    backColor: isLight
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    text: "Login with password",
                  ),
                  SizedBox(height: 10.h),
                  customOutlineButton(
                    onTap: () {
                      Get.to(() => const NewLoginPage(loginpage: false));
                    },
                    outlineColor: isLight
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    text: "Login/Signup with OTP",
                  ),
                  const SizedBox(
                    height: 30,
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
