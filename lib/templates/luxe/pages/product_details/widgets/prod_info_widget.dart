import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constants/color_constants.dart';

class ProductInfoWidget extends StatelessWidget {
  final String? brand;
  final String productName;
  final bool? outOfStock;
  const ProductInfoWidget(
      {super.key, this.brand, required this.productName, this.outOfStock});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.h, left: 2.w, right: 10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(brand ?? "",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.primaryColor
                      : ColorConstantsdarkThemeT3.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 10.r)),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }
}
