import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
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
            appBar: AppBar(
              leading: customBackButton(context),
            ),
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 27.r, vertical: 15.r),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.r),
                  child: SvgPicture.asset(
                      "lib/assets/images/professional/success.svg",
                      color: Theme.of(context).brightness == Brightness.light
                          ? Color.fromRGBO(27, 155, 63, 1)
                          : Color.fromRGBO(0, 216, 126, 1),
                      height: 100.r),
                ),
                Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Text(
                      //   'Yay! Payment successful',
                      //   style: TextStyle(
                      //     color: ColorConstantsThemeT2.primaryColor,
                      //     fontWeight: FontWeight.w700,
                      //     fontSize: 18.r,
                      //     fontStyle: FontStyle.italic,
                      //   ),
                      // ),
                      Text(
                        'Your order has been successfully placed. We’ll keep you posted!',
                        style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.textColor
                                  : ColorConstantsdarkThemeT2.textColor,
                          fontWeight: FontWeight.w400,
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
