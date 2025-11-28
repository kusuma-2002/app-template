import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../constants/color_constants.dart';
// import 'pages/home/home_page.dart';
import 'pages/auth/new_pages/login_page.dart';
import 'widgets/mini_widget.dart';

class GetStarted extends StatelessWidget {
  const GetStarted({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 120),
            child: Center(child: Image.asset("lib/assets/images/icon_tr.png")),
          ),
          const SizedBox(
            height: 25,
          ),
          Text(
            "Shop Smarter, \n Faster, And Better.",
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.textColor
                    : ColorConstantsdarkThemeT2.textColor,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic),
          ),
          const Spacer(),
          Padding(
            padding: EdgeInsets.only(left: 20.0.r, right: 20.0.r, bottom: 60.r),
            child: Column(
              children: [
                customOutlineButton(
                    onTap: () {
                      Get.to(() => (const NewLoginPage(
                            loginpage: true,
                          )));
                    },
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.primaryColor
                            : ColorConstantsdarkThemeT2.primaryColor,
                    text: "Login with password"),
                SizedBox(
                  height: 10.r,
                ),
                customOutlineButton(
                    onTap: () {
                      Get.to(() => const NewLoginPage(
                            loginpage: false,
                          ));
                    },
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.primaryColor
                            : ColorConstantsdarkThemeT2.primaryColor,
                    text: "Login/Signup with OTP"),
              ],
            ),
          )
        ],
      ),
    );
  }
}
