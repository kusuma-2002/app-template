import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/mini_widget.dart';
import 'otp_sign_in.dart';
import 'password_sign_in.dart';

class NewLoginPage extends GetView<AuthController> {
  final bool loginpage;
  const NewLoginPage({super.key, required this.loginpage});

  @override
  Widget build(BuildContext context) {
    controller.selectedValue.value == false;
    // loginpage ? true : controller.selectedValue.value == false;
    return Scaffold(
      appBar: AppBar(
        leading: customBackButton(context),
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT2.loginColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
      ),
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Container(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT2.loginColor
              : ColorConstantsdarkThemeT2.backgroundBoxColor,
          child: SafeArea(
            child: Column(
              children: [
                appIconWidget(),
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 20.r),
                    child: Text(
                      loginpage ? 'Login via password' : "Login/Signup via OTP",
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.textColor
                            : ColorConstantsdarkThemeT2.textColor,
                        fontSize: 23.r,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8,),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child:
                        loginpage ? const PasswordSignIn() : const OtpSignin(),
                    //  Obx(
                    //   () => controller.isPwdLogin
                    //       ? const PasswordSignIn()
                    //       : const OtpSignin(),
                    // ),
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
