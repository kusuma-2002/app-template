/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The MainPage widget displays product categories and items.
/// It uses custom widgets like ProductWidget and HomeBanners to show a responsive layout, adapting between grid and single product views.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/minimalist/pages/background_screen.dart';
// import 'package:new_big_boss/models/featured_categories_model.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
// import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/product_controller.dart';
import '../../../../models/featured_categories_model.dart';
import '../../../../models/product_preview_model.dart';
import '../../../../utils/mini_func.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import 'category_products.dart';
import 'widgets/home_banners.dart';
import 'widgets/home_search_widget.dart';
import 'widgets/product_widget.dart';

class MainPage extends GetView<ProductController> {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    ScrollController scrollController = ScrollController();

    Widget customVariant({required FeaturedCategoriesModel category}) {
      final catName = getCategoryName(category.categoryBreadCrumb!);
      final products = controller.getProductList.where((pro) {
        // print("${pro.categoryName} == $catName");
        return pro.categoryName == catName;
      }).toList();
      if (products.isEmpty) {
        return const SizedBox();
      }

      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: 10.r,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20.r,
              ),
              child: Row(
                children: [
                  Semantics(
                    enabled: true,
                    identifier: products.first.categoryName,
                    child: SizedBox(
                      width: 0.7.sw,
                      child: Text(products.first.categoryName,
                          softWrap: true,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.r,
                                  color: ColorConstants.bigTextColor
                                  // color: Colors.black {kusuma}
                                  )),
                    ),
                  ),
                  const Spacer(),
                  if (products.length > 2)
                    GestureDetector(
                      onTap: () {
                        Get.to(() => CategoryProductsPage(
                            // products: products,
                            categoryName: getFeaturedCategoryName(
                                products.first.breadCrumb)));
                      },
                      child: Semantics(
                        enabled: true,
                        identifier: "btn_view_all",
                        focusable: true,
                        button: true,
                        excludeSemantics: true,
                        child: Row(
                          children: [
                            Text("View All",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: ColorConstants.primaryColor)),
                            SizedBox(width: 5.r),
                            SvgPicture.asset(
                                "lib/assets/icons/minimalist/ArrowRight.svg",
                                width: 15.r,
                                color: ColorConstants.primaryColor)
                          ],
                        ),
                      ),
                    )
                ],
              ),
            ),
            SizedBox(height: 14.r),
            SizedBox(
              height: 314.r,
              child: ListView.builder(
                  // padding: EdgeInsets.symmetric(vertical: 10.r),
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(
                          left: index == 0 ? 16.r : 8.r,
                          right: index == products.length - 1 ? 18.r : 8.r),
                      child: ProductWidget(product: products[index]),
                    );
                  }),
            )
          ],
        ),
      );
    }

    Widget singleCatProducts(List<ProductPreviewModel> products) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(products.first.categoryName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18.r,
                    // color: Colors.black {kusuma}
                    color: ColorConstants.bigTextColor)),
            SizedBox(height: 12.r),
            GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: 320.r,
                    mainAxisSpacing: 20.r,
                    crossAxisSpacing: 20.r),
                itemBuilder: (context, index) {
                  return ProductWidget(product: products[index]);
                }),
          ],
        ),
      );
    }

    Widget mainPageView() {
      return Backgroundscreen(
        page: Scaffold(
          appBar: AppBar(
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            leading: Padding(
                padding: EdgeInsets.only(left: 1.r),
                child: const CustomDrawer()),
            titleSpacing: 0,
            title: const Padding(
              padding: EdgeInsets.only(top: 10),
              child: HomeSearchWidget(),
            ),
            toolbarHeight: 60.r,
            elevation: 0,
          ),
          body: SafeArea(
              child: RefreshIndicator.adaptive(
            displacement: 50.r,
            edgeOffset: 0.r,
            color: ColorConstants.primaryColor,
            onRefresh: () async {
              overlayLoading(controller.getProductsPreview(
                  isReftech: true,
                  onError: (msg) =>
                      overlaySnackBar(message: msg, error: true)));
            },
            child: Obx(
              () => ListView.builder(
                  // cacheExtent: 1000,
                  physics: const AlwaysScrollableScrollPhysics(),
                  shrinkWrap: true,
                  controller: scrollController,
                  itemCount: controller.featuredCategoriesList.length + 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return HomeBanners(scrollController: scrollController);
                    } else if (index == 1 &&
                        controller.featuredCategoriesList.length == 1) {
                      return singleCatProducts(controller.getProductList);
                    } else if (index ==
                        controller.featuredCategoriesList.length + 1) {
                      return SizedBox(height: 50.r);
                    }
                    return customVariant(
                        category: controller.featuredCategoriesList[index - 1]);
                    // return Obx(() => customVariant(
                    //     category: controller.featuredCategoriesList[index - 1]));
                  }),
            ),
          )),
        ),
      );
    }

    return controller.getProductList.isEmpty
        ? FutureBuilder(
            future: controller.getProductsPreview(
                onError: (msg) => overlaySnackBar(message: msg, error: true)),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(body: Center(child: customLoading()));
              } else if (snapshot.connectionState == ConnectionState.done) {
                return GetBuilder<ProductController>(builder: (_) {
                  return mainPageView();
                });
              } else {
                return const Text("some thing wrong");
              }
            })
        : mainPageView();
  }
}
