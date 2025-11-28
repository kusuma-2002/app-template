import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/gold/background_screen.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/gold/pages/auth/new_pages/login_page.dart';

class GetStarted extends StatefulWidget {
  const GetStarted({super.key});

  @override
  State<GetStarted> createState() => _GetStartedState();
}

class _GetStartedState extends State<GetStarted> {
  bool _isPasswordLogin = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backgroundscreen(
        page: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    SizedBox(height: 80.h),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 280.w,
                            height: 240.h,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20.r),
                              child: Image.asset(
                                "lib/assets/images/logo.png",
                                width: 280.w,
                                height: 240.h,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: 182.h,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.backgroundColor
                    : ColorConstantsdarkThemeT4.backgroundColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32.r),
                  topRight: Radius.circular(32.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32.r),
                    topRight: Radius.circular(32.r),
                  ),
                  gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        ColorConstantsThemeT4.Cardbacground2,
                        ColorConstantsThemeT4.Cardbackground1,
                      ]),
                ),
                child: Container(
                  margin: EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.backgroundColor
                        : ColorConstantsdarkThemeT4.backgroundColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32.r),
                      topRight: Radius.circular(32.r),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 24.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        customOutlineButton(
                          onTap: () {
                            setState(() {
                              _isPasswordLogin = true;
                            });
                            Get.to(() => (NewLoginPage(
                                  loginpage: true,
                                )));
                          },
                          outlineColor:
                              Theme.of(context).brightness == Brightness.light
                                  ?  ColorConstantsThemeT4.Cardbackground1
                                  : ColorConstantsdarkThemeT4.textPrimary,
                          text: "Login with password",
                          textColor:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT4.text
                                  : ColorConstantsdarkThemeT4.textPrimary,
                          bgColor:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT4.backgroundColor
                                  : ColorConstantsdarkThemeT4.backgroundColor,
                        ),
                        SizedBox(height: 16.h),
                        customGradientButton(
                            onTap: () {
                              setState(() {
                                _isPasswordLogin = false;
                              });
                              Get.to(() => NewLoginPage(
                                    loginpage: false,
                                  ));
                            },
                            text: "Login / signup with OTP",
                            gradientColors: Theme.of(context).brightness == Brightness.light? [
                              ColorConstantsThemeT4.primaryColor,
                              ColorConstantsThemeT4.secondary,
                            ]: [
                              ColorConstantsdarkThemeT4.primaryColor,
                              ColorConstantsdarkThemeT4.secondary,
                            ],
                            textColor: ColorConstantsThemeT4.text),
                      ],
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
