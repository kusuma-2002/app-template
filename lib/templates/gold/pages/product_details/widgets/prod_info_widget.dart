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
      padding: EdgeInsets.only(bottom: 5.r, left: 2.r, right: 10.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(brand ?? "",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12)),
          SizedBox(height: 4.r),
          Text(
            productName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.textColor
                    : ColorConstantsdarkThemeT2.textColor,
                fontWeight: FontWeight.w400,
                fontSize: 22.r),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
