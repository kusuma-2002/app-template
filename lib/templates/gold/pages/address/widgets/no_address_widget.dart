import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/pages/address/pages/save_address_page.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';

import '../../../../../constants/color_constants.dart';

class NoAddressWidget extends StatelessWidget {
  const NoAddressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT4.primaryColorBottom
          : ColorConstantsdarkThemeT4.primaryColorBottom,
      body: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 20.h),
            child: SizedBox(
              width: 311.w,
              child: SvgPicture.asset(
                fit: BoxFit.contain,
                Theme.of(context).brightness == Brightness.light
                    ? 'lib/assets/images/gold/addresslight.svg'
                    : 'lib/assets/images/gold/addressdark.svg',
              ),
            ),
          ),
          SizedBox(height: 25.r),
          Padding(
            padding: EdgeInsets.only(left: 20.r, right: 20.r),
            child: Text(
              "Where Should We Send Your Goodies?",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 18.r,
                    fontStyle: FontStyle.italic,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.backgroundColor
                        : ColorConstantsdarkThemeT4.textPrimary,
                    fontFamily: "Montserrat Italic",
                  ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: 20.r, right: 20.r),
            child: Text(
              "Save Your Address For A Smooth And Speedy Checkout!",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18.r,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.backgroundColor
                      : ColorConstantsdarkThemeT4.textPrimary,
                  fontFamily: "Montserrat Italic",
                  fontWeight: FontWeight.bold),
            ),
          ),

          SizedBox(
              height: 25
                  .r), // Replace the customOutlineButton in your NoAddressWidget with this:

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: OutlinedButton(
              onPressed: () =>
                  Get.to(() => SaveAddressPage(pageContext: context)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: Colors.white, // White outline
                  width: 1.0,
                ),
                backgroundColor: Colors.transparent, // Transparent background
                foregroundColor: Colors.white, // White text color
                minimumSize: Size(double.infinity, 53), // Full width, 53 height
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                padding: EdgeInsets.symmetric(vertical: 16.h),
              ),
              child: Text(
                "Add new address",
                style: TextStyle(
                  fontFamily: "Montserrat bold",
                  fontWeight: FontWeight.w900,
                  fontSize: 16.sp,
                  letterSpacing: 0.5,
                  color: Colors.white,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
