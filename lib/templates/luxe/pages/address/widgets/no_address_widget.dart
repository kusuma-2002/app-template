import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class NoAddressWidget extends StatelessWidget {
  const NoAddressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstantsThemeT3.disabledColor.withOpacity(0.2),
      body: Padding(
        padding: EdgeInsets.only(top: 70.h),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            SizedBox(
              width: double.infinity,
              // height: 350.r,
              child: SvgPicture.asset(
                height: 210.h,
                width: 210.w,
                Theme.of(context).brightness == Brightness.light
                    ? 'lib/assets/images/luxe/empty_address.svg'
                    : 'lib/assets/images/luxe/empty_address_dark.svg',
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
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                      fontFamily: "Lato italic",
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
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    fontFamily: "Lato italic",
                    fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      ),
    );
  }
}
