/// Company: AppifyRetail.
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
import '../../../../../utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../home/category_products.dart';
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
            padding: EdgeInsets.only(bottom: 15.r),
            child: Row(
              children: [
                Text("Similar products",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.textColor
                            : ColorConstantsdarkThemeT3.textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15.r,
                        letterSpacing: 0.3.r)),
                const Spacer(),
                if (products.length > 2)
                  GestureDetector(
                    onTap: () {
                      final catName =
                          getFeaturedCategoryName(products.first.breadCrumb);
                      Get.to(() => CategoryProductsPage(categoryName: catName));
                    },
                    child: Semantics(
                        enabled: true,
                        identifier: "btn_view_all",
                        focusable: true,
                        button: true,
                        excludeSemantics: true,
                        child: Row(
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "View all",
                                  style: TextStyle(
                                    fontFamily: "Lato",
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11.r,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3.primaryColor
                                        : ColorConstantsdarkThemeT3.textColor,
                                  ),
                                ),
                                Container(
                                  height: 0.8.h,
                                  width: 40.w,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.primaryColor
                                      : ColorConstantsdarkThemeT3.textColor,
                                ),
                              ],
                            ),
                            const SizedBox(width: 6),
                          ],
                        )),
                  )
              ],
            ),
          ),
        GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length > 2 ? 2 : products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                mainAxisExtent: 140.r,
                mainAxisSpacing: 20.r),
            itemBuilder: (context, index) {
              return Align(
                  alignment: Alignment(index % 2 == 0 ? 0.15 : -0.15, 0),
                  child: ProductWidget(product: products[index]));
            }),
      ],
    );
  }
}
