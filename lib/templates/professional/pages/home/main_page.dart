/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The MainPage widget displays product categories and items.
/// It uses custom widgets like ProductWidget and HomeBanners to show a responsive layout.
/// Modified to show only 2 products per category without horizontal scrolling.
/// Fixed: Hide "View all" button for categories with 2 or fewer products.

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/num_constants.dart';
import 'package:new_big_boss/controller/notification_controller.dart';
import 'package:new_big_boss/models/parent_category_model.dart';
import 'package:new_big_boss/templates/professional/pages/notifications/widgets/emty_notification_page.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/member_controller.dart';
import '../../../../controller/product_controller.dart';
import '../../../../models/category_model.dart';
import '../../../../models/featured_categories_model.dart';
import '../../../../models/product_preview_model.dart';
import '../../../../utils/mini_func.dart';
import '../../background_screen.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../notifications/notifications_page.dart';
import '../search/pages/search_category_page.dart';
import 'category_products.dart';
import 'widgets/home_banners.dart';
import 'widgets/product_widget.dart';

class MainPage extends GetView<ProductController> {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    ScrollController scrollController = ScrollController();

    Widget customVariant({required FeaturedCategoriesModel category}) {
      final catName = getCategoryName(category.categoryBreadCrumb!);
      final allProducts = controller.getProductList.where((pro) {
        return pro.categoryName == catName;
      }).toList();
      final isSingleCategory =
          controller.filteredFeaturedCategoriesList.length == 1;

      final products =
          isSingleCategory ? allProducts : allProducts.take(2).toList();

      if (products.isEmpty) return const SizedBox();

      final currentParentCategoryId =
          controller.selectedParentCategorysRx.value?.parentCatID ?? 0;

      int subcategoryCount = 0;
      if (currentParentCategoryId != 0) {
        subcategoryCount = controller.filteredFeaturedCategoriesList.length;
      } else {
        subcategoryCount = controller.featuredCategoriesList.length;
      }

      return Padding(
        padding: EdgeInsets.symmetric(vertical: 10.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.r),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Semantics(
                      enabled: true,
                      identifier: products.first.categoryName,
                      child: SizedBox(
                        width: 0.7.sw,
                        child: Text(
                          products.first.categoryName,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.primaryColor
                                    : ColorConstantsdarkThemeT2.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!isSingleCategory &&
                      allProducts.length > 2 &&
                      subcategoryCount > 1)
                    GestureDetector(
                      onTap: () {
                        Get.to(() => CategoryProductsPage(
                              // products: allProducts,
                              categoryName: getFeaturedCategoryName(
                                  products.first.breadCrumb),
                            ));
                      },
                      child: Semantics(
                        enabled: true,
                        identifier: "btn_view_all",
                        focusable: true,
                        button: true,
                        excludeSemantics: true,
                        child: Row(
                          children: [
                            Text(
                              "View all",
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT2.textColor
                                    : ColorConstantsdarkThemeT2.textColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            SvgPicture.asset(
                              'lib/assets/icons/professional/arrow_right.svg',
                              width: 12.w,
                              height: 12.h,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.textColor
                                  : ColorConstantsdarkThemeT2.textColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 12.r),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: isSingleCategory
                  ? ProductRow(products: products)
                  : ProductRow(products: products),
            ),
          ],
        ),
      );
    }

    Widget mainPageView() {
      return Backgroundscreen(
        page: Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: customAppBar(context),
          body: RefreshIndicator.adaptive(
            displacement: 50.r,
            edgeOffset: 0.r,
            color: ColorConstantsThemeT2.primaryColor,
            onRefresh: () async {
              controller.setSelectedParentCategory = 0;

              overlayLoading(
                controller.getProductsPreview(
                  isReftech: true,
                  onError: (msg) => overlaySnackBar(message: msg, error: true),
                ),
              );
            },
            child: Container(
              margin: EdgeInsets.only(
                top: 6.r,
              ),
              child: Obx(() {
                final catCount =
                    controller.filteredFeaturedCategoriesList.length;
                return ListView.builder(
                  controller: scrollController,
                  itemCount: catCount + 3,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return HomeBanners(scrollController: scrollController);
                    }
                    if (index == 1) {
                      return parentCategoryTabs();
                    }

                    if (index == catCount + 2) {
                      return SizedBox(height: 20.r);
                    }
                    return customVariant(
                      category:
                          controller.filteredFeaturedCategoriesList[index - 2],
                    );
                  },
                );
              }),
            ),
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
                return Scaffold(
                  body: Center(child: customLoading()),
                );
              } else if (snapshot.connectionState == ConnectionState.done) {
                return GetBuilder<ProductController>(builder: (_) {
                  return mainPageView();
                });
              } else {
                return const Center(child: Text("Something went wrong"));
              }
            },
          )
        : mainPageView();
  }
}

Widget homeAppBar(BuildContext context) {
  return Container(
    margin: EdgeInsets.only(bottom: 10.r, top: 1.r),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              'lib/assets/images/icon_tr.png',
              fit: BoxFit.cover,
              width: 60.r,
              height: 60.r,
            ),
            SizedBox(width: 10.r),
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  SlideFromTopRoute(
                    child: Scaffold(
                      backgroundColor: Colors.transparent,
                      body: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          color: Colors.black54,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: FractionallySizedBox(
                              heightFactor: 0.6,
                              widthFactor: 1.0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(16.r),
                                  ),
                                ),
                                child: const SearchCategoryPage(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
              child: Container(
                height: 42.r,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: ColorConstantsThemeT2.subtextColor.withOpacity(0.6),
                  ),
                  borderRadius: BorderRadius.circular(8.r),
                  color: Colors.transparent,
                ),
                padding: EdgeInsets.symmetric(horizontal: 12.r),
                alignment: Alignment.center,
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color:
                          ColorConstantsThemeT2.subtextColor.withOpacity(0.8),
                      size: 20.r,
                    ),
                    SizedBox(width: 8.r),
                    Text(
                      'Search for any product',
                      style: TextStyle(
                        color:
                            ColorConstantsThemeT2.subtextColor.withOpacity(0.8),
                        fontSize: 14.r,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        // FIXED VERSION - No flickering
        Obx(() {
          final NotificationController notificationController = Get.find();
          final count = notificationController.getUnReadNotifications;

          return GestureDetector(
            onTap: () => Get.to(() => const NotificationPage()),
            child: SizedBox(
              width: 24.r, // Fixed width to prevent layout shifts
              height: 24.r, // Fixed height to prevent layout shifts
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 2.r,
                    top: 2.r,
                    child: SvgPicture.asset(
                      'lib/assets/icons/notification.svg',
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.textColor
                          : ColorConstantsdarkThemeT2.textColor,
                      width: 20.r,
                      height: 20.r,
                    ),
                  ),
                  // Always render badge but with opacity animation
                  Positioned(
                    top: 0,
                    right: 0,
                    child: AnimatedOpacity(
                      opacity: count > 0 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: AnimatedScale(
                        scale: count > 0 ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          constraints: BoxConstraints(
                            minWidth: 16.r,
                            minHeight: 16.r,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.r,
                            vertical: 2.r,
                          ),
                          decoration: BoxDecoration(
                            color: ColorConstantsThemeT2.primaryColor,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Center(
                            child: Text(
                              count > 99 ? "99+" : count.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.r,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    ),
  );
}

Widget featuredCategoryTabs() {
  bool isLightTheme = Theme.of(Get.context!).brightness == Brightness.light;
  final ProductController controller = Get.find();

  List<CategoryModel> categories = [];

  for (var v in controller.getMainCategories) {
    final featCat = controller.featuredCategoriesList
        .firstWhereOrNull((cat) => cat.parentId == v.categoryID);
    if (featCat != null) {
      categories.add(v);
    }
  }

  categories.sort((a, b) {
    final featCatA = controller.featuredCategoriesList
        .firstWhereOrNull((fc) => fc.parentId == a.categoryID);
    final featCatB = controller.featuredCategoriesList
        .firstWhereOrNull((fc) => fc.parentId == b.categoryID);

    int seqA = featCatA?.seqNo ?? 999;
    int seqB = featCatB?.seqNo ?? 999;

    return seqA.compareTo(seqB);
  });

  if (categories.isEmpty) {
    return const SizedBox();
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Main category tabs
      Padding(
        padding: EdgeInsets.only(
          left: 20.r,
          right: 10.r,
        ),
        child: SizedBox(
          height: 34.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(right: 8.r),
                child: GestureDetector(
                  onTap: () {
                    final selectedId = categories[index].categoryID;
                    if (controller.selectedParentCategory == selectedId) {
                      controller.setSelectedParentCategory = 0; // unselect
                    } else {
                      controller.setSelectedParentCategory =
                          selectedId; // select
                    }
                    //  controller.setSelectedParentCategory =
                    //   categories[index].categoryID;
                  },
                  child: Obx(() {
                    final isSelected = controller.selectedParentCategory ==
                        categories[index].categoryID;
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.r),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? isLightTheme
                                ? ColorConstantsThemeT2.primaryColor
                                : ColorConstantsdarkThemeT2.primaryColor
                            : Colors.transparent,
                        border: Border.all(
                          color: isLightTheme
                              ? ColorConstantsThemeT2.primaryColor
                              : ColorConstantsdarkThemeT2.primaryColor,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          categories[index].category,
                          style: TextStyle(
                            fontSize: 14.r,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? isLightTheme
                                    ? ColorConstantsdarkThemeT2.textColor
                                    : ColorConstantsdarkThemeT2.textColor
                                : isLightTheme
                                    ? ColorConstantsThemeT2.primaryColor
                                    : ColorConstantsdarkThemeT2.primaryColor,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            },
          ),
        ),
      ),

      Obx(() => controller.selectedParentCategory != 0
          ? _buildSubcategoriesSection(controller, isLightTheme)
          : const SizedBox()),
    ],
  );
}

Widget _buildSubcategoriesSection(
    ProductController controller, bool isLightTheme) {
  // Get subcategories based on selected parent category
  List<FeaturedCategoriesModel> subcategories =
      controller.filteredFeaturedCategoriesList;

  if (subcategories.isEmpty) {
    return const SizedBox();
  }

  return Padding(
    padding: EdgeInsets.only(top: 16.r, left: 16.r, right: 16.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 93.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: subcategories.length,
            itemBuilder: (context, index) {
              String categoryName = getCategoryName(
                  subcategories[index].categoryBreadCrumb ?? "");

              List<ProductPreviewModel> categoryProducts =
                  controller.getProductList.where((product) {
                return product.categoryName == categoryName;
              }).toList();

              String? productImageUrl = categoryProducts.isNotEmpty
                  ? categoryProducts.first.imageName
                  : null;

              return GestureDetector(
                onTap: () {
                  if (categoryProducts.isNotEmpty) {
                    Get.to(() => CategoryProductsPage(
                          // products: categoryProducts,
                          categoryName: getFeaturedCategoryName(
                              categoryProducts.first.breadCrumb),
                        ));
                  }
                },
                child: Container(
                  width: 60.r,
                  margin: EdgeInsets.only(right: 16.r),
                  child: Column(
                    children: [
                      Container(
                        width: 50.r,
                        height: 50.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[200],
                          border: Border.all(
                            color: Colors.grey[300]!,
                            width: 1,
                          ),
                        ),
                        child: productImageUrl != null &&
                                productImageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(25.r),
                                child: Image.network(
                                  productImageUrl,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Icon(
                                Icons.category,
                                color: Colors.grey[400],
                                size: 30.r,
                              ),
                      ),
                      SizedBox(height: 8.r),
                      Text(
                        getCategoryNameLast(categoryName),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.r,
                          fontWeight: FontWeight.w400,
                          color: isLightTheme
                              ? ColorConstantsThemeT2.primaryColor
                              : ColorConstantsdarkThemeT2.primaryColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

String getCategoryNameLast(String breadcrumb) {
  final catNameList = breadcrumb.split(">");
  return catNameList.isNotEmpty ? catNameList.last.trim() : "";
}

// Custom app bar widget
PreferredSizeWidget customAppBar(BuildContext context) {
  final MemberController memberController = Get.find();
  bool isLightTheme = Theme.of(Get.context!).brightness == Brightness.light;
  return PreferredSize(
    preferredSize: Size.fromHeight(70.r),
    child: Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Logo aligned to the left
            Image.asset(
              'lib/assets/images/icon_tr.png',
              fit: BoxFit.cover,
              width: 70.r,
              height: 70.r,
            ),
            SizedBox(width: 10.r),

            // Expanded search box
            Expanded(
              child: GestureDetector(
                onTap: () {
                  showGeneralDialog(
                    context: context,
                    barrierDismissible: true,
                    barrierLabel: "Dismiss",
                    barrierColor: Colors.black54,
                    pageBuilder: (context, anim1, anim2) {
                      return Align(
                        alignment: Alignment.topCenter,
                        child: FractionallySizedBox(
                          heightFactor: 0.6,
                          widthFactor: 1.0,
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(16.r),
                            ),
                            child: const SearchCategoryPage(),
                          ),
                        ),
                      );
                    },
                  );
                },
                child: Container(
                  height: 46.r,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          ColorConstantsThemeT2.subtextColor.withOpacity(0.6),
                    ),
                    borderRadius: BorderRadius.circular(8.r),
                    color: Colors.transparent,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 12.r),
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Icon(
                        Icons.search,
                        color:
                            ColorConstantsThemeT2.subtextColor.withOpacity(0.8),
                        size: 20.r,
                      ),
                      SizedBox(width: 8.r),
                      Text(
                        'Search for any product',
                        style: TextStyle(
                          color: ColorConstantsThemeT2.subtextColor
                              .withOpacity(0.8),
                          fontSize: 14.r,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Container(
              padding: EdgeInsets.only(left: 20.r, right: 24.r),
              child: Obx(() {
                final NotificationController notificationController =
                    Get.find();
                final count = notificationController.getUnReadNotifications;

                Color badgeColor = Colors.redAccent;

                return GestureDetector(
                  onTap: () {
                    memberController.member == null
                        ? Get.to(() => const EmtyNotificationPage())
                        : Get.to(() => const NotificationPage());
                  },
                  child: Stack(
                    children: [
                      SvgPicture.asset(
                        'lib/assets/icons/professional/notification.svg',
                        width: 24.0.r,
                        height: 24.0.r,
                        color: isLightTheme
                            ? ColorConstantsThemeT2.primaryColor
                            : ColorConstantsdarkThemeT2.primaryColor,
                      ),
                      if (count > 0)
                        Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              height: 10.r,
                              width: 10.r,
                              decoration: BoxDecoration(
                                color: badgeColor,
                                shape: BoxShape.circle,
                              ),
                            ))
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget parentCategoryTabs() {
  bool isLightTheme = Theme.of(Get.context!).brightness == Brightness.light;
  final ProductController controller = Get.find();

  return Obx(() {
    if (controller.getActiveParentCategories.isEmpty) return const SizedBox();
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.r),
          child: SizedBox(
            height: 34.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: displayCategories.length,
              itemBuilder: (context, index) {
                final category = displayCategories[index];

                return Padding(
                  padding: EdgeInsets.only(right: 8.r),
                  child: GestureDetector(
                    onTap: () {
                      controller.setSelectedParentCategorys(category);
                    },
                    child: Obx(() {
                      final isSelected = controller
                              .selectedParentCategorysRx.value?.parentCatID ==
                          category.parentCatID;

                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.r),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? isLightTheme
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor
                              : Colors.transparent,
                          border: Border.all(
                            color: isLightTheme
                                ? ColorConstantsThemeT2.primaryColor
                                : ColorConstantsdarkThemeT2.primaryColor,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            category.categoryName,
                            style: TextStyle(
                              fontSize: 14.r,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? isLightTheme
                                      ? ColorConstantsdarkThemeT2.textColor
                                      : ColorConstantsdarkThemeT2.textColor
                                  : isLightTheme
                                      ? ColorConstantsThemeT2.primaryColor
                                      : ColorConstantsdarkThemeT2.primaryColor,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              },
            ),
          ),
        ),
        Obx(() => controller.selectedParentCategorysRx.value != null &&
                controller.selectedParentCategorysRx.value!.parentCatID != 0
            ? _buildSubcategoriesSection(controller, isLightTheme)
            : const SizedBox()),
      ],
    );
  });
}

class SlideFromTopRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;

  SlideFromTopRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 250),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, -1.0);
            const end = Offset.zero;
            const curve = Curves.easeOutCubic;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            var offsetAnimation = animation.drive(tween);
            var fadeAnimation = animation.drive(
              Tween(begin: 0.0, end: 1.0).chain(
                CurveTween(curve: curve),
              ),
            );

            return SlideTransition(
              position: offsetAnimation,
              child: FadeTransition(
                opacity: fadeAnimation,
                child: child,
              ),
            );
          },
        );
}
