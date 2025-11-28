import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/color_constants.dart';

class NoAddressWidget extends StatelessWidget {
  const NoAddressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            SizedBox(
              width: double.infinity,
              height: 350.r,
              child: Image.asset(
                fit: BoxFit.fitWidth,
                Theme.of(context).brightness == Brightness.light
                    ? 'lib/assets/images/professional/Address light.png'
                    : 'lib/assets/images/professional/Address dark.png',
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
                          ? ColorConstantsThemeT2.textColor
                          : ColorConstantsdarkThemeT2.textColor,
                      fontFamily: "Plus Jakarta Sans italic",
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
                        ? ColorConstantsThemeT2.primaryColor
                        : ColorConstantsdarkThemeT2.primaryColor,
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
