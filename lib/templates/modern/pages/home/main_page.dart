/// Company: ThreadNest Fashions.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The MainPage widget displays product categories and items.
/// It uses custom widgets like ProductWidget and HomeBanners to show a responsive layout, adapting between grid and single product views.

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/num_constants.dart';
import 'package:new_big_boss/controller/notification_controller.dart';
import 'package:new_big_boss/models/category_model.dart';
import 'package:new_big_boss/models/featured_categories_model.dart';
import 'package:new_big_boss/models/parent_category_model.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/product_controller.dart';
import '../../widgets/cutom_snackbar.dart';
import '../notifications/notifications_page.dart';
import '../search/pages/search_category_page.dart';
import 'category_products.dart';
import 'widgets/home_banners.dart';
import 'widgets/product_widget.dart';

class MainPage extends GetView<ProductController> {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();

    Widget customVariant({required FeaturedCategoriesModel category}) {
      final catName = getCategoryName(category.categoryBreadCrumb!);
      final products = controller.getProductList
          .where((pro) => pro.categoryName == catName)
          .toList();

      if (products.isEmpty) return const SizedBox();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.5.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    products.first.categoryName,
                    softWrap: true,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.textColor,
                        ),
                  ),
                ),
                if (products.length > 2)
                  GestureDetector(
                    onTap: () {
                      Get.to(() => CategoryProductsPage(
                            // products: products,
                            categoryName: getFeaturedCategoryName(
                                products.first.breadCrumb),
                          ));
                    },
                    child: Padding(
                      padding: EdgeInsets.only(top: 2.h),
                      child: Text(
                        "See all",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.primaryColor
                                  : ColorConstantsdarkTheme.primaryColor,
                            ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          products.length == 2
              ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: SizedBox(
                    height: 290.h,
                    child: Row(
                      children: products.asMap().entries.map((entry) {
                        int index = entry.key;
                        var product = entry.value;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: index < products.length - 1 ? 8.w : 0,
                            ),
                            child: ProductWidget(product: product),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                )
              : SizedBox(
                  height: 290.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(
                          left: index == 0 ? 12.w : 4.w,
                          right: index == products.length - 1 ? 12.w : 4.w,
                        ),
                        child: ProductWidget(product: products[index]),
                      );
                    },
                  ),
                ),
        ],
      );
    }

    Widget singleCatProducts({required FeaturedCategoriesModel category}) {
      final catName = getCategoryName(category.categoryBreadCrumb!);
      final products = controller.getProductList
          .where((pro) => pro.categoryName == catName)
          .toList();

      if (products.isEmpty) return const SizedBox();

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              products.first.categoryName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
            ),
            SizedBox(height: 12.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 290.h,
                crossAxisSpacing: 12.w,
              ),
              itemBuilder: (context, index) {
                return ProductWidget(product: products[index]);
              },
            ),
          ],
        ),
      );
    }

    Widget mainPageView() {
      return SafeArea(
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: 80.h,
            flexibleSpace: SafeArea(
              child: Container(
                height: 80.h,
                padding: EdgeInsets.only(right: 12.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      'lib/assets/images/icon_tr.png',
                      width: 80.w,
                      height: 80.h,
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Get.to(() => const SearchCategoryPage()),
                          child: SvgPicture.asset(
                            Theme.of(context).brightness == Brightness.light
                                ? 'lib/assets/icons/modern/search.svg'
                                : 'lib/assets/icons/modern/search_dark.svg',
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                            width: 22.r,
                            height: 22.r,
                          ),
                        ),
                        SizedBox(width: 20.w),
                        Obx(() {
                          final NotificationController notificationController =
                              Get.find();
                          final count =
                              notificationController.getUnReadNotifications;

                          return GestureDetector(
                            onTap: () => Get.to(() => const NotificationPage()),
                            child: Stack(
                              children: [
                                SvgPicture.asset(
                                  Theme.of(context).brightness ==
                                          Brightness.light
                                      ? 'lib/assets/icons/modern/notifications.svg'
                                      : 'lib/assets/icons/modern/notification_dark.svg',
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsTheme.textColor
                                      : ColorConstantsdarkTheme.textColor,
                                  width: 22.r,
                                  height: 22.r,
                                ),
                                if (count > 0)
                                  Positioned(
                                      top: 0,
                                      right: 0,
                                      child: Container(
                                        padding: EdgeInsets.all(2.r),
                                        constraints: BoxConstraints(
                                            maxWidth: 14.r, maxHeight: 14.r),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsTheme.primaryColor
                                              : ColorConstantsdarkTheme
                                                  .primaryColor,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                            child: FittedBox(
                                                child: Text(
                                          count > 99 ? "99+" : count.toString(),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900),
                                        ))),
                                      ))
                              ],
                            ),
                          );
                        })
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: RefreshIndicator.adaptive(
            displacement: 50.r,
            edgeOffset: 0,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.primaryColor
                : ColorConstantsdarkTheme.primaryColor,
            onRefresh: () async {
              await controller.getProductsPreview(
                isReftech: true,
                onError: (msg) => overlaySnackBar(message: msg, error: true),
              );
            },
            child: Obx(() {
              final catCount = controller.filteredFeaturedCategoriesList.length;
              return ListView.builder(
                shrinkWrap: true,
                controller: scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: catCount + 3,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return HomeBanners(scrollController: scrollController);
                  }
                  if (index == 1) return parentCategoryTabs();
                  if (index == 2 && catCount == 1) {
                    return singleCatProducts(
                        category: controller.filteredFeaturedCategoriesList[0]);
                  }
                  if (index == catCount + 2) return SizedBox(height: 20.h);
                  return customVariant(
                      category:
                          controller.filteredFeaturedCategoriesList[index - 2]);
                },
              );
            }),
          ),
        ),
      );
    }

    return controller.getProductList.isEmpty
        ? FutureBuilder(
            future: controller.getProductsPreview(
              isReftech: true,
              onError: (msg) => overlaySnackBar(message: msg, error: true),
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(body: Center(child: customLoading()));
              } else if (snapshot.connectionState == ConnectionState.done) {
                return mainPageView();
              } else {
                return const Scaffold(
                    body: Center(child: Text("Something went wrong")));
              }
            },
          )
        : mainPageView();
  }
}

Widget parentCategoryTabs() {
  final ProductController controller = Get.find();

  return Obx(() {
    // If no categories are available, return empty widget
    if (controller.getActiveParentCategories.isEmpty) return const SizedBox();

    // "All" category manually created
    final allCategory = ParentCategoryModel(
      userID: NumConstants.vendorID,
      parentCatID: 0,
      categoryName: "All",
      isActive: true,
      isDefault: false,
    );

    final defaultCategory = controller.getActiveParentCategories
        .firstWhereOrNull((cat) => cat.isDefault);

    final otherCategories = controller.getActiveParentCategories
        .where((cat) => !cat.isDefault)
        .toList();

    final displayCategories = [
      allCategory,
      if (defaultCategory != null) defaultCategory,
      ...otherCategories,
    ];

    return SizedBox(
      height: 38.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayCategories.length,
        itemBuilder: (context, index) {
          final category = displayCategories[index];

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            child: GestureDetector(
              onTap: () {
                controller.setSelectedParentCategorys(category);
              },
              child: Obx(() {
                final isSelected =
                    controller.selectedParentCategorysRx.value?.parentCatID ==
                        category.parentCatID;

                return Padding(
                  padding: EdgeInsets.only(left: 8.w),
                  child: Text(
                    category.categoryName,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      decoration: isSelected
                          ? TextDecoration.underline
                          : TextDecoration.none,
                      decorationColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsTheme.primaryColor
                              : ColorConstantsdarkTheme.primaryColor,
                      color: isSelected
                          ? Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsTheme.primaryColor
                              : ColorConstantsdarkTheme.primaryColor
                          : Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsTheme.subtextColor
                              : ColorConstantsdarkTheme.textColor,
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  });
}

Widget featuredCategoryTabs() {
  final ProductController controller = Get.find();

  List<CategoryModel> categories = [];
  categories
      .add(CategoryModel(category: "All", categoryID: 0, fullCategory: "All"));

  List<CategoryModel> featuredCategories = [];
  for (var v in controller.getMainCategories) {
    final featCat = controller.featuredCategoriesList
        .firstWhereOrNull((cat) => cat.parentId == v.categoryID);
    if (featCat != null) {
      featuredCategories.add(v);
    }
  }

  // featuredCategories.sort((a, b) {
  //   final featCatA = controller.featuredCategoriesList
  //       .firstWhereOrNull((fc) => fc.parentId == a.categoryID);
  //   final featCatB = controller.featuredCategoriesList
  //       .firstWhereOrNull((fc) => fc.parentId == b.categoryID);

  //   int seqA = featCatA?.seqNo ?? 999;
  //   int seqB = featCatB?.seqNo ?? 999;

  //   return seqA.compareTo(seqB);
  // });

  categories.addAll(featuredCategories);

  if (categories.length == 2) {
    return const SizedBox();
  }

  return SizedBox(
    height: 38.h,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          child: GestureDetector(
            onTap: () => controller.setSelectedParentCategory =
                categories[index].categoryID,
            child: Obx(() {
              final isSelected = controller.selectedParentCategory ==
                  categories[index].categoryID;
              return Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: Text(
                  categories[index].category,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    decoration: isSelected
                        ? TextDecoration.underline
                        : TextDecoration.none,
                    decorationColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.primaryColor
                            : ColorConstantsdarkTheme.primaryColor,
                    color: isSelected
                        ? Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.primaryColor
                            : ColorConstantsdarkTheme.primaryColor
                        : Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.subtextColor
                            : ColorConstantsdarkTheme.textColor,
                  ),
                ),
              );
            }),
          ),
        );
      },
    ),
  );
}
