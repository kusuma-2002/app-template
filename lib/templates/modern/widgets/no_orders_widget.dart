import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../constants/color_constants.dart';

class NoOrdersWidget extends StatelessWidget {
  const NoOrdersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 25.h),
        SvgPicture.asset(
          "lib/assets/images/modern/orders.svg",
          color: Theme.of(context).brightness == Brightness.dark
              ? ColorConstantsdarkTheme.textColor
              : ColorConstantsTheme.greyColor,
        ),
        SizedBox(height: 5.r),
        Text(
          "No orders yet? Let’s fix that!",
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 18.sp,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.textColor
                    : ColorConstantsdarkTheme.textColor,
                fontFamily: "Plus Jakarta Sans italic",
              ),
        ),
        Text(
          "Shop Now And Get The Best Deals\nDelivered To Your Doorstep!",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 18.sp,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor,
              fontFamily: "Plus Jakarta Sans italic",
              fontWeight: FontWeight.bold),
        )
      ],
    );
  }
}
