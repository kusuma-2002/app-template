import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';

import '../../../../../constants/enum.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/mini_widgets.dart';
import '../../background_screen.dart';
import '../widgets/otp_signin.dart';
import '../widgets/password_signin.dart';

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
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.r, vertical: 14.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.r),
                        child: title("Welcome !", context),
                      ),
                      Text(
                        'Login via :',
                        style: TextStyle(
                          fontSize: 18.r,
                          color: ColorConstants.bigTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 150.r,
                            child: Row(
                              children: [
                                Obx(
                                  () => Theme(
                                    data: Theme.of(context).copyWith(
                                      unselectedWidgetColor:
                                          ColorConstants.primaryColor,
                                    ),
                                    child: Radio<LoginType>(
                                      value: LoginType.password,
                                      groupValue:
                                          controller.selectedValue.value,
                                      activeColor: ColorConstants.bigTextColor,
                                      // activeColor: Colors.black,
                                      onChanged: (value) {
                                        controller.selectedValue.value = value!;
                                      },
                                    ),
                                  ),
                                ),
                                Text(
                                  'Password',
                                  style: TextStyle(
                                      fontSize: 14.r,
                                      fontWeight: FontWeight.w400,
                                      color: ColorConstants.bigTextColor

                                      // color: Colors.black,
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
                                  () => Theme(
                                    data: Theme.of(context).copyWith(
                                        unselectedWidgetColor:
                                            ColorConstants.boxColor),
                                    child: Radio<LoginType>(
                                      value: LoginType.otp,
                                      groupValue:
                                          controller.selectedValue.value,
                                      activeColor: ColorConstants.bigTextColor,
                                      focusColor: ColorConstants.bigTextColor,
                                      // activeColor: Colors.black,
                                      onChanged: (value) {
                                        controller.selectedValue.value = value!;
                                      },
                                    ),
                                  ),
                                ),
                                Text(
                                  'OTP',
                                  style: TextStyle(
                                      fontSize: 14.r,
                                      fontWeight: FontWeight.w400,
                                      color: ColorConstants.bigTextColor
                                      // color: Colors.black,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Obx(
                      () => controller.isPwdLogin
                          ? const PasswordSignIn()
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
