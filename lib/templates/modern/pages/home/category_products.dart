/// Company: ThreadNest Fashions.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The CategoryProductsPage widget displays a list of products in a grid layout.
/// It has a search bar, notification button, and cart icon in the app bar.
///  Each product is displayed using the ProductWidget.

/// Modifications:
/// - Added pagination functionality similar to Template 3
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:marquee/marquee.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/cart_controller.dart';
import 'package:new_big_boss/controller/product_controller.dart';
import 'package:new_big_boss/templates/modern/pages/cart/cart_page.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import 'widgets/product_widget.dart';

class CategoryProductsPage extends StatefulWidget {
  final String categoryName;
  // final List<ProductPreviewModel> products;
  const CategoryProductsPage(
      {super.key,
      //  required this.products,
      required this.categoryName});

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
    final CartController cartController = Get.find();
    final style = TextStyle(
      color: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsTheme.textColor
          : ColorConstantsdarkTheme.textColor,
      fontWeight: FontWeight.w500,
      fontSize: 20.r,
    );

    final catName = getCategoryName(widget.categoryName);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 40.h,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: Padding(
          padding: EdgeInsets.all(8.0.r),
          child: customBackButton(context),
        ),
        title: catName.length < 25
            ? Text(
                catName,
                style: style,
                textAlign: TextAlign.center,
              )
            : SizedBox(
                height: 25.r,
                child: Marquee(
                  text: catName,
                  scrollAxis: Axis.horizontal,
                  fadingEdgeEndFraction: 0.1.r,
                  fadingEdgeStartFraction: 0.1.r,
                  blankSpace: 50.0,
                  velocity: 30,
                  pauseAfterRound: const Duration(seconds: 1),
                  startPadding: 10.0,
                  accelerationDuration: const Duration(seconds: 1),
                  decelerationDuration: const Duration(seconds: 1),
                  style: style,
                ),
              ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: GestureDetector(
              onTap: () => Get.to((const CartPage())),
              child: Obx(
                () => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SvgPicture.asset(
                      "lib/assets/images/modern/shoppingcart.svg",
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.textColor
                            : ColorConstantsdarkTheme.textColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    if (cartController.totalItems() > 0)
                      Positioned(
                        right: -4,
                        top: 0,
                        child: Container(
                          height: 8.r,
                          width: 8.r,
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.only(top: 24.r, left: 12.w, right: 12.w),
        child: GetBuilder<ProductController>(
            id: "category-products",
            builder: (_) {
              if (controller.getCategoryProductList.isEmpty) {
                if (controller.hasMoreBannerProducts) {
                  return Center(child: customLoading());
                }
                // else {
                //   return const Center(child: Text("No Products Found"));
                // }
              }

              return CustomScrollView(
                controller: scrollController,
                slivers: [
                  SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return ProductWidget(
                          product: controller.getCategoryProductList[index],
                        );
                      },
                      childCount: controller.getCategoryProductList.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 320.r,
                        crossAxisSpacing: 12.r,
                        mainAxisSpacing: 12.r),
                  ),
                  if (controller.hasMoreCategoryProducts)
                    SliverToBoxAdapter(
                        child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      child: customLoading(),
                    ))
                  else
                    SliverToBoxAdapter(
                      child: SizedBox(height: 5.h),
                    ),
                ],
              );
            }),
      ),
    );
  }
}
