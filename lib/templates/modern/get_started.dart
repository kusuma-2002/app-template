import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/modern/pages/home/home_page.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';


class GetStarted extends StatelessWidget {
  const GetStarted({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                SizedBox(height: 150.h),
                Center(
                  child: Image.asset(
                    "lib/assets/images/icon_tr.png",
                    width: 180.w,
                    height: 180.h,
                    fit: BoxFit.contain,
                  ),
                ),
                Text(
                  "Shop Smarter, \n Faster, And Better.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorConstantsTheme.subtextColor,
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 160.h),
                customElevatedButton(
                  backColor: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.primaryColor
                      : ColorConstantsdarkTheme.primaryColor,
                    onTap: () {
                  Get.off(HomePage());
                },
                  textColor: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.backgroundBoxColor
                      : ColorConstantsdarkTheme.backgroundBoxColor,
                  text: "Let's get started",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
