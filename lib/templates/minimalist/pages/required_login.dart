/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The `RequiredLogin` includes an icon, a descriptive message, and a "Login" button.
///The button navigates to the login page and triggers a function passed via `onTapFunc` to perform additional actions when the user clicks it.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/new_login_page.dart';

import '../../../constants/color_constants.dart';
import '../widgets/mini_widgets.dart';
import 'login/pages/new_login_page.dart';

class RequiredLogin extends StatelessWidget {
  final String text;
  const RequiredLogin({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 23.r, vertical: 15.r),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.r),
                margin: EdgeInsets.only(right: 12.r),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: ColorConstants.primaryColor, width: 1.4.r)),
                child: SvgPicture.asset("lib/assets/icons/minimalist/Login.svg",
                    width: 26.r, height: 26.r),
              ),
              Text(
                "Login to Continue",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(fontSize: 18.r, fontWeight: FontWeight.w500),
              )
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 20.r),
            child: RichText(
                text: TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: 20.r,
                        fontWeight: FontWeight.w500,
                        height: 1.2.r,
                        letterSpacing: 0.1.r),
                    text: "Please ",
                    children: [
                  TextSpan(
                      text: "log in",
                      style: TextStyle(
                          color: ColorConstants.primaryColor,
                          decoration: TextDecoration.underline)),
                  TextSpan(text: " $text. Your"),
                  const TextSpan(
                      text: " seamless experience",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w700)),
                  const TextSpan(text: " is just a login away!"),
                ])),
          ),
          customElevatedButton(
              text: "Login",
              onTap: () {
                Get.to(() => const NewLoginPage());
                // onTapFunc();
              })
        ],
      ),
    );
  }
}
