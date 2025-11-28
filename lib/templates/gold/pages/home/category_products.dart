import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/product_controller.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:new_big_boss/utils/mini_func.dart';

import '../../../../models/product_preview_model.dart';
import 'widgets/product_widget.dart';

class CategoryProductsPage extends StatefulWidget {
  final String categoryName;

  const CategoryProductsPage({
    super.key,
    required this.categoryName,
  });

  @override
  State<CategoryProductsPage> createState() => _CategoryProductsPageState();
}

class _CategoryProductsPageState extends State<CategoryProductsPage> {
  late ScrollController scrollController;
  final ProductController controller = Get.find();

  @override
  void initState() {
    controller.resetCategoryProductInfo();
    scrollController = ScrollController();
    controller.getFeaturedPaginatedProducts(
        breadcrumb: widget.categoryName ?? '');
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
              scrollController.offset &&
          controller.hasMoreCategoryProducts) {
        controller.categoryPageNo.value = controller.categoryPageNo.value + 1;
        controller.getFeaturedPaginatedProducts(
            breadcrumb: widget.categoryName ?? '');
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  String getThirdCategoryName(String? fullCategoryName) {
    if (fullCategoryName == null || fullCategoryName.isEmpty) {
      return 'Category';
    }

    List<String> categories =
        fullCategoryName.split('>').map((e) => e.trim()).toList();

    if (categories.length >= 3) {
      return categories[2];
    } else if (categories.isNotEmpty) {
      return categories.last;
    } else {
      return 'Category';
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> buildRows(List<ProductPreviewModel> products) {
      List<Widget> rows = [];

      for (int i = 0; i < products.length; i += 2) {
        // Get the pair of products for this row
        final currentPair = <ProductPreviewModel>[];
        currentPair.add(products[i]);
        if (i + 1 < products.length) {
          currentPair.add(products[i + 1]);
        }

        // Calculate required height for each product in this row
        final heights =
            currentPair.map((product) => _getRequiredHeight(product)).toList();

        // Use the maximum height for consistency within the row
        final maxHeight =
            heights.isNotEmpty ? heights.reduce(math.max) : shortDetailsHeight;

        // Create the first widget
        final first = ProductWidget(
          product: products[i],
          fixedDetailsHeight: maxHeight, // Apply consistent height
        );

        // Create the second widget (if exists)
        final second = (i + 1 < products.length)
            ? ProductWidget(
                product: products[i + 1],
                fixedDetailsHeight: maxHeight, // Apply consistent height
              )
            : const SizedBox(); // Empty space if odd count

        rows.add(
          Padding(
            padding: EdgeInsets.only(bottom: 20.r),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: 8.r),
                    child: first,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 8.r),
                    child: second,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return rows;
    }

    final isLight = Theme.of(context).brightness == Brightness.light;

    String displayCategoryName = getCategoryName(widget.categoryName);

    return Scaffold(
        backgroundColor: isLight
            ? ColorConstantsTheme.backgroundBoxColor
            : ColorConstantsdarkTheme.backgroundBoxColor,
        appBar: AppBar(
          backgroundColor: isLight
              ? ColorConstantsThemeT2.backgroundBoxColor
              : ColorConstantsdarkThemeT4.backgroundColor,
          // elevation: 5,
          automaticallyImplyLeading: false, // Removes default back button
          title: Row(
            children: [
              GestureDetector(
                onTap: () => Get.back(),
                child: SvgPicture.asset(
                  height: 20.h,
                  width: 20.w,
                  'lib/assets/icons/gold/arrowback.svg',
                  color: isLight
                      ? ColorConstantsThemeT4.textPrimary
                      : ColorConstantsdarkThemeT4.textPrimary,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayCategoryName,
                      style: TextStyle(
                        color: isLight
                            ? ColorConstantsThemeT2.textColor
                            : ColorConstantsdarkThemeT2.textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 18.r,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    GetBuilder<ProductController>(
                        id: "category-products",
                        builder: (_) {
                          return Text(
                            '${controller.getCategoryProductList.length} items',
                            style: TextStyle(
                              color: isLight
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsdarkThemeT2.textColor
                                      .withOpacity(0.7),
                              fontSize: 11.r,
                            ),
                          );
                        }),
                  ],
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4.0),
            child: Container(
              height: 2.0,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    spreadRadius: 0,
                    blurRadius: 1,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.only(top: 16.r, left: 16.r, right: 16.r),
          // child: GetBuilder<ProductController>(
          //   id: "category-products",
          //   builder: (_) {
          //     final productList = controller.getCategoryProductList;
          //     return Column(
          //       children: [
          //         Expanded(
          //           child: GridView.builder(
          //             controller: scrollController,
          //             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          //               crossAxisCount: 2,
          //               crossAxisSpacing: 16.r,
          //               mainAxisSpacing: 20.r,
          //               mainAxisExtent: 285.r,
          //             ),
          //             itemCount: productList.length,
          //             itemBuilder: (context, index) {
          //               return ProductWidget(product: productList[index]);
          //             },
          //           ),
          //         ),
          //         if (controller.hasMoreCategoryProducts)
          //           Padding(
          //             padding: EdgeInsets.symmetric(vertical: 20.r),
          //             child: Center(child: customLoading()),
          //           ),
          //         // if (!controller.hasMoreCategoryProducts &&
          //         //     productList.isNotEmpty)
          //         //   Padding(
          //         //     padding: EdgeInsets.symmetric(vertical: 20.r),
          //         //     child: Center(
          //         //       child: Text(
          //         //         'No more products to load',
          //         //         style: TextStyle(
          //         //           color: isLight
          //         //               ? ColorConstantsThemeT2.subtextColor
          //         //               : ColorConstantsdarkThemeT2.textColor
          //         //                   .withOpacity(0.7),
          //         //           fontSize: 14.r,
          //         //         ),
          //         //       ),
          //         //     ),
          //         //   ),
          //       ],
          //     );
          //   },
          // ),

          child: GetBuilder<ProductController>(
            id: "category-products",
            builder: (_) {
              return ListView(
                controller: scrollController,
                children: [
                  ...buildRows(controller.getCategoryProductList),
                  if (controller.hasMoreCategoryProducts)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.r),
                      child: Center(child: customLoading()),
                    ),
                ],
              );
            },
          ),
        ));
  }

  double _getRequiredHeight(ProductPreviewModel product) {
    final bool hasDiscount = product.discountValue > 0;
    final bool hasAmount = product.price > 0;
    final bool hasDiscountAndAmount = hasDiscount && hasAmount;
    final bool isLongName = product.productName.length > 30;

    return (hasDiscountAndAmount || isLongName)
        ? tallDetailsHeight
        : shortDetailsHeight;
  }
}
