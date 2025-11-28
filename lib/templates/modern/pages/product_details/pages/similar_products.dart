/// Company: ThreadNest Fashions.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `SimilarProductsList` widget displays a grid of products that match the current item's category, excluding the current product.
///  If no similar products are found, it returns an empty space.
/// It uses a `GridView` to show matching items dynamically based on category ID.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../home/widgets/product_widget.dart';

class SimilarProductsList extends GetView<ProductController> {
  final int proID;
  // final int? categoryID;
  const SimilarProductsList({super.key, required this.proID});

  @override
  Widget build(BuildContext context) {
    List<ProductPreviewModel> products = [];

    final proViewInfo = controller.getProductList
        .firstWhereOrNull((pro) => pro.productID == proID);

    if (proViewInfo == null) {
      return const SizedBox.shrink();
    }

    final String? catName = getCategoryName(proViewInfo.breadCrumb);
    if (catName == null || catName.isEmpty) {
      return const SizedBox.shrink();
    }

    products = controller.getProductList
        .where((pro) =>
            pro.categoryName?.toLowerCase().trim() ==
                catName.toLowerCase().trim() &&
            pro.productID != proID)
        .toList();

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (products.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 15.h, left: 6.w),
            child: Text("Products similar to this item",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.iconColor
                        : ColorConstantsdarkTheme.textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.r,
                    letterSpacing: 0.3.r)),
          ),
        GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 300.r,
                mainAxisSpacing: 20.r),
            itemBuilder: (context, index) {
              return Align(
                  alignment: Alignment(index % 2 == 0 ? 0.15 : -0.15, 0),
                  child: ProductWidget(product: products[index]));
            }),

        //  ),
      ],
    );
  }
}
