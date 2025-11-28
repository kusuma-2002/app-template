import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/otp_sign_in.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/password_sign_in.dart';

import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/miniwidgets.dart';

// import 'package:shared_preferences/shared_preferences.dart';

// Appify@123

class NewLoginPage extends GetView<AuthController> {
  const NewLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Backgroundscreen(
          page: SafeArea(
            child: Column(
              children: [
                appIconWidget(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 17.w,vertical: 20.h),
                      child: pageTitle('Login', context),
                    ),
                    Padding(
                      padding:  EdgeInsets.symmetric(horizontal: 19.w),
                      child: Text(
                        'Login via',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color:Theme.of(context).brightness==Brightness.light? Colors.black:Colors.white
                        ),
                      ),
                    ),
                    
                    Padding(
                      padding:  EdgeInsets.symmetric(horizontal: 4.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 150.w,
                            child: Row(
                              children: [
                                Obx(
                                  () => Radio<LoginType>(
                                    value: LoginType.password,
                                    groupValue: controller.selectedValue.value,
                                    activeColor: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.primaryColor
                                        : ColorConstantsdarkTheme.primaryColor,
                                    onChanged: (value) {
                                      controller.selectedValue.value = value!;
                                    },
                                  ),
                                ),
                                Text(
                                  'Password',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.textColor
                                        : ColorConstantsdarkTheme.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 85.r,
                            child: Row(
                              children: [
                                Obx(
                                  () => Radio<LoginType>(
                                    value: LoginType.otp,
                                    groupValue: controller.selectedValue.value,
                                    activeColor: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.primaryColor
                                        : ColorConstantsdarkTheme.primaryColor,
                                    onChanged: (value) {
                                      controller.selectedValue.value = value!;
                                    },
                                  ),
                                ),
                                Text(
                                  'OTP',
                                  style: TextStyle(
                                    fontSize: 14.r,

                                    fontWeight: FontWeight.w600,
                                   color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.textColor
                                        : ColorConstantsdarkTheme.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Obx(
                      () => controller.isPwdLogin
                          ?  const PasswordSignIn()
                          : const OtpSignin(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


