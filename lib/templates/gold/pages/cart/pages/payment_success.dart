import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/pages/home/home_page.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/mini_widget.dart';

class SuccessPage extends GetView<CartController> {
  const SuccessPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Future.delayed(const Duration(milliseconds: 600),
              () => FocusScope.of(context).unfocus());
          return true;
        },
        child: Backgroundscreen(
          page: Scaffold(
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 27.r, vertical: 60.r),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.r),
                  child: SvgPicture.asset(
                      "lib/assets/icons/gold/payment_logo.svg",
                      height: 100.r),
                ),
                Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Yay!',
                        style: TextStyle(
                          fontFamily: "Montserrat",
                          color: ColorConstantsTheme.primaryColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 18.r,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Text(
                        'Your order has been successfully placed!',
                        style: TextStyle(
                          fontFamily: "Montserrat",
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.textColor,
                          fontWeight: FontWeight.w400,
                          fontSize: 18.r,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      customOutlineButton(
                          text: "Continue Shopping ",
                          outlineColor: ColorConstantsThemeT4.darkGold,
                          onTap: () => Get.to(HomePage()))
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
