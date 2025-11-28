import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../background_screen.dart';
import '../../../widgets/mini_widget.dart';

class PayementFailPage extends GetView<CartController> {
  final bool isBuyNow;
  const PayementFailPage({super.key, required this.isBuyNow});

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
              // actions: [accountButton()],
            ),
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 27.r, vertical: 15.r),
              children: [
                // Text("Payment failed",
                //     style: TextStyle(
                //         color: ColorConstants.redDark.withOpacity(0.85),
                //         fontSize: 32.r)),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.r),
                  child: SvgPicture.asset("lib/assets/icons/gold/fail.svg",
                      height: 100.r),
                ),
                // Text(
                //     "Please retry payment again or choose for cash on delivery to proceed",
                //     style: TextStyle(
                //         fontSize: 16.r,
                //         fontWeight: FontWeight.w500,
                //         color: Colors.black)),
                Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Uh-oh! Payment didn’t go through',
                        style: TextStyle(
                          color: Color.fromRGBO(225, 27, 27, 1),
                          fontWeight: FontWeight.w700,
                          fontSize: 18.r,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Text(
                        'Try again in a moment.\n If money was debited, it’ll be refunded shortly',
                        style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.textColor,
                          fontWeight: FontWeight.w400,
                          fontSize: 18.r,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      )
                    ],
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.r),
                  child: Semantics(
                    enabled: true,
                    child: customElevatedButton(
                        useGradient: true,
                        text: 'Retry payment',
                        isTextBold: true,
                        textColor: ColorConstantsThemeT4.text,
                        // outlineColor: ColorConstantsTheme.primaryColor,
                        onTap: () => Get.back()),
                  ),
                ),
                // customElevatedButton(
                //     text: 'Cash on delivery',
                //     onTap: () => pageLoading(
                //         context,
                //         controller.initCod(
                //             isBuyNow: isBuyNow,
                //             onError: (msg) =>
                //                 overlaySnackBar(message: msg, error: true)))),
              ],
            ),
          ),
        ));
  }
}
