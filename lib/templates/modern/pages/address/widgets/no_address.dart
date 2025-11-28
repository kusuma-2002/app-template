import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../constants/color_constants.dart';

class NoAddressWidget extends StatelessWidget {
  const NoAddressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: SvgPicture.asset(
                "lib/assets/images/modern/loaction.svg",
                color: Theme.of(context).brightness == Brightness.dark
                    ? ColorConstantsdarkTheme.textColor
                    : ColorConstantsTheme.greyColor,
                // width: 200.r, // Optional: scale as needed
                // height: 200.r,
              ),
            ),
            SizedBox(height: 25.r),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.r),
              child: Text(
                "Where Should We Send Your Goodies?",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 18.r,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                      fontFamily: "Plus Jakarta Sans italic",
                    ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.r),
              child: Text(
                "Save Your Address For A Smooth And Speedy Checkout!",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 18.r,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.primaryColor
                        : ColorConstantsdarkTheme.primaryColor,
                    fontFamily: "Plus Jakarta Sans italic",
                    fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      ),
    );
  }
}
