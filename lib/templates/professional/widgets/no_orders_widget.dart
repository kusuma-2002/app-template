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
        SizedBox(
          width: double.infinity,
          height: 382.r,
          child: SvgPicture.asset(
            fit: BoxFit.cover,
            Theme.of(context).brightness == Brightness.light
                ? "lib/assets/icons/professional/no_orders.svg"
                : "lib/assets/icons/professional/no_orders_dark.svg",
          ),
        ),
        SizedBox(height: 5.r),
        Text(
          "No orders yet? Let’s fix that!",
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 18.r,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.textColor
                    : ColorConstantsdarkThemeT2.textColor,
                fontFamily: "Plus Jakarta Sans italic",
              ),
        ),
        Text(
          "Shop Now And Get The Best Deals\nDelivered To Your Doorstep!",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 18.r,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.primaryColor
                  : ColorConstantsdarkThemeT2.primaryColor,
              fontFamily: "Plus Jakarta Sans italic",
              fontWeight: FontWeight.bold),
        )
      ],
    );
  }
}
