import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/pages/home/category_products.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../home/widgets/product_widget.dart';

class SimilarProductsList extends GetView<ProductController> {
  final int proID;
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

    final int displayCount = products.length >= 2 ? 2 : products.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: EdgeInsets.only(bottom: 15.h, left: 6.w, right: 6.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Similar products",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.iconColor
                          : ColorConstantsdarkTheme.textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15.r,
                      letterSpacing: 0.3.r,
                    ),
              ),
              if (products.length > 2)
                GestureDetector(
                  onTap: () {
                    Get.to(() => CategoryProductsPage(
                          categoryName: getFeaturedCategoryName(products.first.breadCrumb),
                        ));
                  },
                  child: Text(
                    "View all",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontFamily: "Montserrat",
                    decoration: TextDecoration.underline,
                      fontSize: 12.sp,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT4.textPrimary
                          : ColorConstantsdarkThemeT4.primaryColorBottom,
                    ),
                  ),
                ),
            ],
          ),
        ),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 285.r,
            crossAxisSpacing: 16.r,
            mainAxisSpacing: 20.r,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductWidget(product: product);
          },
        ),

        SizedBox(height: 10.h),
      ],
    );
  }
}
