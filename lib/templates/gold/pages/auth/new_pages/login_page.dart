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
     
      resizeToAvoidBottomInset: true,
      body: Backgroundscreen(
        page: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Container(
            
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  
                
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
      ),
    );
  }
}
