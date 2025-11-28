import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../constants/color_constants.dart';

class NoOrdersWidget extends StatelessWidget {
  const NoOrdersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // color: Color(0xFFF6F6F6),
      color: Theme.of(context).brightness == Brightness.light
          ? Color(0xFFF6F6F6)
          : ColorConstantsdarkThemeT3.backgroundBoxColor,
      child: Padding(
        padding: EdgeInsets.only(top: 80.h),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: SvgPicture.asset(
                height: 230.h,
                width: 230.w,
                Theme.of(context).brightness == Brightness.light
                    ? "lib/assets/images/luxe/empty_orders.svg"
                    : "lib/assets/images/luxe/empty_orders_dark.svg",
              ),
            ),
            SizedBox(
              height: 15.h,
            ),
            Text(
              "No orders yet? Let’s fix that!",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 18.r,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.textColor
                        : ColorConstantsdarkThemeT3.textColor,
                    fontFamily: "Lato Italic",
                  ),
            ),
            Text(
              "Shop Now And Get The Best Deals\nDelivered To Your Doorstep!",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18.r,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.primaryColor
                      : ColorConstantsdarkThemeT3.primaryColor,
                  fontFamily: "Lato Italic",
                  fontWeight: FontWeight.bold),
            )
          ],
        ),
      ),
    );
  }
}
