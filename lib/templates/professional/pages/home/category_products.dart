import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/product_controller.dart';
import 'package:new_big_boss/templates/professional/widgets/mini_widget.dart';
import 'package:new_big_boss/utils/mini_func.dart';

import '../../../../models/product_preview_model.dart';
import 'widgets/product_widget.dart';

class CategoryProductsPage extends StatefulWidget {
  final String categoryName;
  // final List<ProductPreviewModel> products;

  const CategoryProductsPage({
    super.key,
    // required this.products,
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
    List<Widget> buildRows(List<ProductPreviewModel> products) {
      List<Widget> rows = [];

      for (int i = 0; i < products.length; i += 2) {
        final first = ProductWidget(product: products[i]);
        final second = (i + 1 < products.length)
            ? ProductWidget(product: products[i + 1])
            : const SizedBox();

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

    return Scaffold(
        backgroundColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        appBar: AppBar(
          backgroundColor: isLight
              ? ColorConstantsThemeT2.backgroundBoxColor
              : ColorConstantsdarkThemeT2.inputTextcolor,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              GestureDetector(
                onTap: () => Get.back(),
                child: Padding(
                  padding: EdgeInsets.only(left: 8.r),
                  child: SvgPicture.asset(
                    'lib/assets/icons/professional/arrow_back.svg',
                    color: isLight
                        ? ColorConstantsThemeT2.textColor
                        : ColorConstantsdarkThemeT2.textColor,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      getCategoryName(widget.categoryName),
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
                  // if (!controller.hasMoreCategoryProducts &&
                  //     controller.getCategoryProductList.isNotEmpty)
                  //   Padding(
                  //     padding: EdgeInsets.symmetric(vertical: 20.r),
                  //     child: Center(
                  //       child: Text(
                  //         'No more products to load',
                  //         style: TextStyle(
                  //           color: isLight
                  //               ? ColorConstantsThemeT2.subtextColor
                  //               : ColorConstantsdarkThemeT2.textColor
                  //                   .withOpacity(0.7),
                  //           fontSize: 14.r,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                ],
              );
            },
          ),
        ));
  }
}
