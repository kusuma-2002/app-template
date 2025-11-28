import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../constants/color_constants.dart';

class NoOrdersWidget extends StatelessWidget {
  const NoOrdersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT4.primaryColorBottom
          : ColorConstantsdarkThemeT4.primaryColorBottom,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 30),
            child: SvgPicture.asset(
              fit: BoxFit.cover,
              Theme.of(context).brightness == Brightness.light
                  ? "lib/assets/icons/gold/order.svg"
                  : "lib/assets/icons/gold/orderdark.svg",
            ),
          ),
          SizedBox(height: 25.r),
          Text(
            "No orders yet? Let’s fix that!",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18.r,
                  fontStyle: FontStyle.italic,
                  color: ColorConstantsThemeT4.backgroundColor,
                  fontFamily: "Montserrat",
                ),
          ),
          Text(
            "Shop Now And Get The Best Deals\nDelivered To Your Doorstep!",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 18.r,
                color: ColorConstantsThemeT4.backgroundColor,
                fontStyle: FontStyle.italic,
                fontFamily: "Montserrat",
                fontWeight: FontWeight.bold),
          )
        ],
      ),
    );
  }
}
