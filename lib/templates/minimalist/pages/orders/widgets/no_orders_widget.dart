/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// A widget that displays an image and a message indicating no orders, styled with custom font size and primary color.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constants/color_constants.dart';

class NoOrdersWidget extends StatelessWidget {
  const NoOrdersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 25.r),
        Image.asset("lib/assets/images/minimalist/no-items.png",
            width: 168.r, height: 168.r),
        SizedBox(height: 5.r),
        Text(
          "You have no orders yet!",
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontSize: 18.r, color: ColorConstants.primaryColor),
        )
      ],
    );
  }
}

// Appify@123
