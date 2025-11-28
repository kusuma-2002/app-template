/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `ProductInfoWidget` displays the brand and product name for a product.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constants/color_constants.dart';

class ProductInfoWidget extends StatelessWidget {
  final String brand;
  final String productName;
  const ProductInfoWidget(
      {super.key, required this.brand, required this.productName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.r, left: 8.r, right: 10.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(brand,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: ColorConstants.primaryColor,
                  // color: ColorConstants.bigTextColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.r)),
          SizedBox(height: 4.r),
          Text(productName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: ColorConstants.bigTextColor, //{kusuma}
                  fontWeight: FontWeight.w500,
                  height: 1.05.r,
                  fontSize: 22.r)),
        ],
      ),
    );
  }
}
