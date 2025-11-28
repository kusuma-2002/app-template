import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constants/color_constants.dart';

class ProductInfoWidget extends StatelessWidget {
  final String? brand;
  final String productName;
  const ProductInfoWidget({super.key, this.brand, required this.productName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            productName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.iconColor
                    : ColorConstantsdarkTheme.textColor,
                fontWeight: FontWeight.w700,
                fontSize: 18.sp),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
