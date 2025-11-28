import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/custom_back_button.dart';
import 'otp_sign_in.dart';
import 'password_sign_in.dart';

class NewLoginPage extends GetView<AuthController> {
  final bool loginpage;
  const NewLoginPage({super.key, required this.loginpage});

  @override
  Widget build(BuildContext context) {
    controller.selectedValue.value == false;
    return Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Container(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.emptyscreenColor
                : ColorConstantsdarkThemeT3.subtexdarktColor,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: Padding(
                padding: EdgeInsets.only(top: 26.h),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 15.h),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.backgroundBoxColor
                        : ColorConstantsdarkThemeT3.backgroundBoxColor,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24.r)),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 5.w, bottom: 4.h),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: customBackButton(context),
                        ),
                      ),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: 25.w, bottom: 10.h),
                          child: Text(
                            loginpage
                                ? 'Login via password'
                                : "Login/Signup via OTP",
                            style: TextStyle(
                              fontFamily: "Lato",
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                              fontSize: 25.r,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: loginpage
                              ? const PasswordSignIn()
                              : const OtpSignin(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ));
  }
}
