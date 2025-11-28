/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The CategoryProductsPage widget displays a list of products in a grid layout.
/// It has a search bar, notification button, and cart icon in the app bar.
/// Each product is displayed using the ProductWidget.
///
/// Modifications:
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/luxe/widgets/mini_widget.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../controller/product_controller.dart';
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
    controller.getFeaturedPaginatedProducts(breadcrumb: widget.categoryName);
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
              scrollController.offset &&
          controller.hasMoreCategoryProducts) {
        controller.categoryPageNo.value = controller.categoryPageNo.value + 1;
        controller.getFeaturedPaginatedProducts(
            breadcrumb: widget.categoryName);
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT3.backgroundBoxColor
            : ColorConstantsdarkThemeT3.backgroundBoxColor,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: SvgPicture.asset(
                'lib/assets/icons/luxe/arrow_back.svg',
                height: 15.h,
                width: 15.w,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.subtextColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Text(
                getCategoryName(widget.categoryName),
                style: TextStyle(
                  fontFamily: "Lato",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.textColor
                      : ColorConstantsdarkThemeT3.textColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 18.r,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        height: 1.sh,
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.primaryGradient
              : ColorConstantsdarkThemeT3.primaryGradient,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: 16.h,
            left: 20.w,
            right: 20.w,
          ),
          child: GetBuilder<ProductController>(
              id: "category-products",
              builder: (_) {
                return GridView.builder(
                  shrinkWrap: true,
                  controller: scrollController,
                  itemCount: controller.hasMoreCategoryProducts
                      ? controller.getCategoryProductList.length + 1
                      : controller.getCategoryProductList.length,
                  // padding: EdgeInsets.only(bottom: 16.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    mainAxisExtent: 140.r,
                  ),
                  itemBuilder: (context, index) {
                    if (index == controller.getCategoryProductList.length) {
                      if (controller.hasMoreCategoryProducts) {
                        return Center(child: customLoading());
                      }
                      return controller.hasMoreCategoryProducts
                          ? SizedBox(
                              height: 5.h,
                            )
                          : SizedBox(
                              height: 0.h,
                            );
                    }

                    if (controller.getCategoryProductList.isEmpty) {
                      return const Center(child: Text("No Products Found"));
                    }

                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: ProductWidget(
                          product: controller.getCategoryProductList[index]),
                    );
                  },
                );
              }),
        ),
      ),
    );
  }
}
