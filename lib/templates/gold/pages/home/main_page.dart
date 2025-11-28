/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.5
/// Date: 2024-11-05
///
/// Description:
/// Enhanced Template 4 MainPage with comprehensive search functionality
/// Includes pagination, debouncing, and proper search results display
/// Maintains Template 4's design while adding Template 3's search capabilities

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/num_constants.dart';
import 'package:new_big_boss/controller/notification_controller.dart';
import 'package:new_big_boss/models/category_model.dart';
import 'package:new_big_boss/models/parent_category_model.dart';
import 'package:new_big_boss/models/product_preview_model.dart';
import 'package:new_big_boss/models/product_response_model.dart';
import 'package:new_big_boss/models/debouncer_class.dart';
import 'package:new_big_boss/templates/gold/pages/product_details/product_details_page.dart';

import 'package:new_big_boss/templates/gold/pages/home/parentcategory.dart';
import 'package:new_big_boss/templates/gold/pages/notifications/widgets/emty_notification_page.dart';
import 'package:new_big_boss/templates/gold/pages/profile/account_page.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/member_controller.dart';
import '../../../../controller/product_controller.dart';
import '../../../../models/featured_categories_model.dart';
import '../../../../utils/mini_func.dart';
import '../../background_screen.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../notifications/notifications_page.dart';
import '../search/pages/search_category_page.dart';
import 'category_products.dart';
import 'widgets/home_banners.dart';
import 'widgets/product_widget.dart';

class SearchCategoryPage extends StatefulWidget {
  const SearchCategoryPage({super.key});

  @override
  State<SearchCategoryPage> createState() => _SearchCategoryPageState();
}

class _SearchCategoryPageState extends State<SearchCategoryPage> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  final ProductController controller = Get.find<ProductController>();
  late ScrollController scrollController;

  ProductResponseModel searchedProducts =
      ProductResponseModel(products: [], totalCount: 0);
  final _debouncer = DebouncerService(delay: const Duration(milliseconds: 800));
  int pageNo = 1;
  bool hasMore = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_searchFocusNode);
    });
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent &&
          hasMore) {
        pageNo = pageNo + 1;
        overlayLoading(onSearchChanged(doClear: false));
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notificationController = Get.find<NotificationController>();
      if (notificationController.notificationList.isEmpty) {
        notificationController.getNotificationCount(module: "MainPage");
        notificationController.getPaginatedNotificationList(
          pageNo: 1,
          onError: (msg) => print("Error loading notifications: $msg"),
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void hideKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> onSearchChanged({required bool doClear}) async {
    if (_searchController.text.length < 3) {
      return;
    }

    _debouncer.run((currentText) async {
      final trimmed = currentText.trim();

      if (trimmed.isEmpty || trimmed.length < 3) {
        searchedProducts = ProductResponseModel(products: [], totalCount: 0);
        return;
      }
      if (doClear) {
        searchedProducts = ProductResponseModel(products: [], totalCount: 0);
        pageNo = 1;
      }

      setState(() {
        isLoading = true;
      });

      final result = await controller.getPaginatedSearchProduct(
          pageNo: pageNo, searchText: trimmed);

      if (result != null) {
        if (doClear) {
          searchedProducts = result;
        } else {
          // Create a new list and new model instance instead of mutating
          final updatedProducts = [
            ...searchedProducts.products,
            ...result.products
          ];
          searchedProducts = ProductResponseModel(
            products: updatedProducts,
            totalCount: result.totalCount,
          );
        }
        hasMore =
            searchedProducts.products.length < searchedProducts.totalCount;
      }

      setState(() {
        isLoading = false;
      });
    }, _searchController.text);
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.all(1.0),
      decoration: BoxDecoration(
        gradient:  LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            ColorConstantsThemeT4.outlineSecondary,
            ColorConstantsThemeT4.outlinePrimary,
          ],
          stops: [0.2224, 0.9977],
        ),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? ColorConstantsdarkThemeT4.backgroundColor
              : const Color(0xFFFDF9F1),
          borderRadius: BorderRadius.circular(24.r - 1.5),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color:  ColorConstantsThemeT4.outlinePrimary,
              size: 20.r,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: TextField(
                focusNode: _searchFocusNode,
                controller: _searchController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search products or categories',
                  hintStyle: TextStyle(
                    fontFamily: "Lato",
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                ),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: "Lato",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.textPrimary
                      : ColorConstantsdarkThemeT4.textPrimary,
                ),
                onChanged: (value) =>
                    overlayLoading(onSearchChanged(doClear: true)),
              ),
            ),
            if (_searchController.text.isNotEmpty)
              IconButton(
                icon: Icon(
                  Icons.clear,
                  color:  ColorConstantsThemeT4.outlinePrimary,
                  size: 18.w,
                ),
                onPressed: () {
                  _searchController.clear();
                  controller.setSearchProductList = '';
                  setState(() {
                    searchedProducts =
                        ProductResponseModel(products: [], totalCount: 0);
                    hasMore = false;
                    pageNo = 1;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ProductPreviewModel product) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
      child: GestureDetector(
        onTap: () {
          Get.to(() => ProductDetailsPage(proPreview: product));
        },
        child: Container(
          decoration: BoxDecoration(
            color: isLight
                ? Colors.white.withOpacity(0.8)
                : ColorConstantsdarkThemeT4.backgroundColor.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isLight
                  ?  ColorConstantsThemeT4.background.withOpacity(0.3)
                  : ColorConstantsdarkThemeT4.textPrimary.withOpacity(0.3),
            ),
          ),
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.network(
                  product.imageName,
                  width: 50.w,
                  height: 50.h,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 50.w,
                      height: 50.h,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(Icons.image_not_supported, size: 20.r),
                    );
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productName,
                      style: TextStyle(
                        fontFamily: "Montserrat",
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: isLight
                            ? ColorConstantsThemeT4.textPrimary
                            : ColorConstantsdarkThemeT4.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      product.brand,
                      style: TextStyle(
                        fontFamily: "Lato",
                        fontSize: 12.sp,
                        color: isLight
                            ? ColorConstantsThemeT4.greyColor
                            : ColorConstantsdarkThemeT4.textPrimary
                                .withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16.r,
                color: isLight
                    ? ColorConstantsThemeT4.greyColor
                    : ColorConstantsdarkThemeT4.textPrimary.withOpacity(0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }

 

  @override
  Widget build(BuildContext context) {
    final bool showNoResults = _searchController.text.trim().length >= 3 &&
        !isLoading &&
        searchedProducts.products.isEmpty;
    double containerHeight =
        searchedProducts.products.length * 50 + (isLoading ? 70 : 0) + 80;

    if (showNoResults) {
      containerHeight += 50;
    }

    return Container(
      height: containerHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.2254, 0.9869],
          colors: Theme.of(context).brightness == Brightness.light
              ? [
                  Color(0xFFFFFFFF),
                  ColorConstantsThemeT4.lightColor,
                ]
              : [
                  Color(0xFF000000),
                   ColorConstantsdarkThemeT4.lightColor,
                ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16.r),
          bottomRight: Radius.circular(16.r),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          // Search bar with icons on the right
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
            child: Row(
              children: [
                // 🔍 Search Bar (takes most width)
                Expanded(
                  child: Container(
                    height: 48.h,
                    padding: EdgeInsets.all(1.0),
                    decoration: BoxDecoration(
                      gradient:  LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          ColorConstantsThemeT4.outlineSecondary,
                          ColorConstantsThemeT4.outlinePrimary,
                        ],
                        stops: [0.2224, 0.9977],
                      ),
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? ColorConstantsdarkThemeT4.backgroundColor
                            : const Color(0xFFFDF9F1),
                        borderRadius: BorderRadius.circular(24.r - 1.5),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: ColorConstantsThemeT4.outlinePrimary,
                            size: 20.r,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              decoration: InputDecoration(
                                hintText: 'Search products or categories',
                                hintStyle: TextStyle(
                                  fontFamily: "Lato",
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade700,
                                ),
                                border: InputBorder.none,
                              ),
                              style: TextStyle(
                                fontFamily: "Lato",
                                fontSize: 14.sp,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT4.textPrimary
                                    : ColorConstantsdarkThemeT4.textPrimary,
                              ),
                              onChanged: (value) => overlayLoading(
                                onSearchChanged(doClear: true),
                              ),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: ColorConstantsThemeT4.outlinePrimary,
                                size: 18.w,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                controller.setSearchProductList = '';
                                setState(() {
                                  searchedProducts = ProductResponseModel(
                                      products: [], totalCount: 0);
                                  hasMore = false;
                                  pageNo = 1;
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 12.w),

                // 🔔 Notifications Icon
                GestureDetector(
                  onTap: () {
                    final memberController = Get.find<MemberController>();
                    if (memberController.member == null) {
                      Get.to(() => const EmtyNotificationPage());
                    } else {
                      Get.to(() => const NotificationPage());
                    }
                  },
                  child: Obx(() {
                    final hasUnread = Get.find<NotificationController>()
                        .notificationList
                        .where((n) => !n.isRead)
                        .isNotEmpty;

                    return Stack(
                      children: [
                        Theme.of(context).brightness == Brightness.dark
                            ? ShaderMask(
                                shaderCallback: (Rect bounds) {
                                  return ColorConstantsdarkThemeT4.primaryBox
                                
                                
                                .createShader(bounds);
                                },
                                child: Icon(Icons.notifications_outlined,
                                    size: 24.r, color: Colors.white),
                              )
                            : Icon(Icons.notifications_outlined,
                                size: 24.r,
                                color: ColorConstantsThemeT4.greyColor),
                        if (hasUnread)
                          Positioned(
                            top: 2.r,
                            right: 2.r,
                            child: Container(
                              width: 8.r,
                              height: 8.r,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                ),

                SizedBox(width: 12.w),

                // 👤 Account Icon
                GestureDetector(
                  onTap: () {
                    Get.to(() => const AccountPage());
                  },
                  child: Theme.of(context).brightness == Brightness.dark
                      ? ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return ColorConstantsdarkThemeT4.primaryBox
                                
                                
                                .createShader(bounds);
                          },
                          child: Icon(Icons.person_outline,
                              size: 24.r, color: Colors.white),
                        )
                      : Icon(Icons.person_outline,
                          size: 24.r, color: ColorConstantsThemeT4.greyColor),
                ),
              ],
            ),
          ),

          // Results content
          Expanded(
            child: showNoResults
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'No results found',
                          style: TextStyle(
                            fontSize: 14.r,
                            fontFamily: "Montserrat",
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT4.textPrimary
                                    : ColorConstantsdarkThemeT4.textPrimary,
                          ),
                        ),
                        SizedBox(height: 8.h),
                      ],
                    ),
                  )
                : searchedProducts.products.isNotEmpty
                    ? ListView.builder(
                        controller: scrollController,
                        itemCount: searchedProducts.products.length +
                            (isLoading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == searchedProducts.products.length) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              child: Center(child: customLoading()),
                            );
                          }
                          return _buildProductCard(
                              context, searchedProducts.products[index]);
                        },
                      )
                    : _searchController.text.trim().length < 3
                        ? const SizedBox()
                        : isLoading
                            ? Center(child: customLoading())
                            : SizedBox(),
          ),
        ],
      ),
    );
  }
}

class MainPage extends GetView<ProductController> {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    ScrollController scrollController = ScrollController();
    ScrollController searchScrollController = ScrollController();
    final Set<String> cartProductIds = <String>{}.obs;

    // Add search state variables with pagination
    final TextEditingController searchController = TextEditingController();
    final FocusNode searchFocusNode = FocusNode();
    final RxBool isSearchActive = false.obs;
    final RxBool isSearchLoading = false.obs;

    // Pagination variables
    final Rx<ProductResponseModel> searchedProducts =
        ProductResponseModel(products: [], totalCount: 0).obs;
    final RxInt searchPageNo = 1.obs;
    final RxBool hasMoreSearchResults = false.obs;

    // Debouncer for search
    final _searchDebouncer =
        DebouncerService(delay: Duration(milliseconds: 800));

    // Search pagination listener
    searchScrollController.addListener(() {
      if (searchScrollController.position.pixels >=
              searchScrollController.position.maxScrollExtent &&
          hasMoreSearchResults.value &&
          !isSearchLoading.value) {
        searchPageNo.value++;
        _performSearch(
            searchController.text,
            searchPageNo.value,
            searchedProducts,
            isSearchLoading,
            hasMoreSearchResults,
            _searchDebouncer,
            false);
      }
    });

    Widget customVariant({required FeaturedCategoriesModel category}) {
      final catName = getCategoryName(category.categoryBreadCrumb!);
      print('Featured Category Name: $catName');
      print(
          'Available Product Categories: ${controller.getProductList.map((p) => p.categoryName).toSet()}');

      final allProducts = controller.getProductList.where((pro) {
        print(
            'Comparing: "${pro.categoryName}" == "$catName" = ${pro.categoryName == catName}');
        return pro.categoryName == catName;
      }).toList();

      // FIXED: Add the same logic as Template 2
      final isSingleCategory =
          controller.filteredFeaturedCategoriesList.length == 1;
      final products =
          isSingleCategory ? allProducts : allProducts.take(2).toList();

      if (products.isEmpty) return const SizedBox();

      // FIXED: Add subcategory count logic like Template 2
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
                            fontFamily: "Montserrat",
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT4.textColor
                                    : ColorConstantsdarkThemeT4.textPrimary,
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
                              categoryName: getFeaturedCategoryName(
                                  products.first.breadCrumb),
                              // products: allProducts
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
                                fontFamily: "Montserrat",
                                decoration: TextDecoration.underline,
                                fontSize: 12.sp,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT4.greyColor
                                    : ColorConstantsdarkThemeT4.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 14.r),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: ProductRow(
                products: products,
              ),
            ),
          ],
        ),
      );
    }

    // Build search results widget with pagination
    Widget buildSearchResults() {
      final isLight = Theme.of(context).brightness == Brightness.light;

      Widget buildCategoryCard(List<ProductPreviewModel> products) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
          child: GestureDetector(
            onTap: () {
              Get.to(() => CategoryProductsPage(
                    categoryName:
                        getFeaturedCategoryName(products.first.breadCrumb),
                  ));
            },
            child: Container(
              decoration: BoxDecoration(
                color: isLight
                    ? Colors.white.withOpacity(0.8)
                    : ColorConstantsdarkThemeT4.backgroundColor
                        .withOpacity(0.8),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isLight
                      ?  ColorConstantsThemeT4.background.withOpacity(0.3)
                      : ColorConstantsdarkThemeT4.textPrimary.withOpacity(0.3),
                ),
              ),
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.network(
                      products.first.imageName,
                      width: 50.w,
                      height: 50.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 50.w,
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(Icons.image_not_supported, size: 20.r),
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          products.first.categoryName,
                          style: TextStyle(
                            fontFamily: "Montserrat",
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: isLight
                                ? ColorConstantsThemeT4.textPrimary
                                : ColorConstantsdarkThemeT4.textPrimary,
                          ),
                        ),
                        Text(
                          "${products.length} products",
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 12.sp,
                            color: isLight
                                ? ColorConstantsThemeT4.greyColor
                                : ColorConstantsdarkThemeT4.textPrimary
                                    .withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16.r,
                    color: isLight
                        ? ColorConstantsThemeT4.greyColor
                        : ColorConstantsdarkThemeT4.textPrimary
                            .withOpacity(0.7),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return Obx(() {
        if (!isSearchActive.value) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 50.h),
              Icon(
                Icons.search,
                size: 64.r,
                color: isLight
                    ? ColorConstantsThemeT4.textPrimary.withOpacity(0.5)
                    : ColorConstantsdarkThemeT4.textPrimary.withOpacity(0.5),
              ),
              SizedBox(height: 16.h),
              Text(
                "Tap on search bar to explore all categories",
                style: TextStyle(
                  fontFamily: "Lato",
                  fontSize: 16.r,
                  color: isLight
                      ? ColorConstantsThemeT4.textPrimary.withOpacity(0.7)
                      : ColorConstantsdarkThemeT4.textPrimary.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          );
        }

        if (isSearchLoading.value && searchedProducts.value.products.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 50.h),
            child: Center(child: customLoading()),
          );
        }

        if (isSearchActive.value &&
            !isSearchLoading.value &&
            searchedProducts.value.products.isEmpty &&
            searchController.text.trim().length >= 3) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 50.h),
              Icon(
                Icons.search_off,
                size: 64.r,
                color: isLight
                    ? ColorConstantsThemeT4.textPrimary.withOpacity(0.5)
                    : ColorConstantsdarkThemeT4.textPrimary.withOpacity(0.5),
              ),
              SizedBox(height: 16.h),
              Text(
                "No matching products or categories found.",
                style: TextStyle(
                  fontFamily: "Montserrat",
                  fontSize: 18.r,
                  fontWeight: FontWeight.w500,
                  color: isLight
                      ? ColorConstantsThemeT4.textPrimary
                      : ColorConstantsdarkThemeT4.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                "Try searching with different keywords",
                style: TextStyle(
                  fontFamily: "Lato",
                  fontSize: 14.r,
                  color: isLight
                      ? ColorConstantsThemeT4.textPrimary.withOpacity(0.7)
                      : ColorConstantsdarkThemeT4.textPrimary.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          );
        }

        if (isSearchActive.value &&
            searchedProducts.value.products.isNotEmpty) {
          // Group products by category
          final Map<String, List<ProductPreviewModel>> catProducts = {};
          for (var product in searchedProducts.value.products) {
            catProducts
                .putIfAbsent(product.categoryName, () => [])
                .add(product);
          }

          return Column(
            children: [
              ...catProducts.values
                  .map((products) => buildCategoryCard(products))
                  .toList(),
              // Show loading indicator at bottom during pagination
              if (isSearchLoading.value &&
                  searchedProducts.value.products.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: customLoading(),
                ),
            ],
          );
        }

        return SizedBox.shrink();
      });
    }

    Widget mainPageView() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final notificationController = Get.find<NotificationController>();
        if (notificationController.notificationList.isEmpty) {
          notificationController.getNotificationCount(module: "MainPage");
          notificationController.getPaginatedNotificationList(
            pageNo: 1,
            onError: (msg) {
              debugPrint("Error loading notifications: $msg");
            },
          );
        }
      });
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.2254, 0.9869],
            colors: Theme.of(context).brightness == Brightness.light
                ? [
                    Color(0xFFFFFFFF),
                    ColorConstantsThemeT4.lightColor,
                  ]
                : [
                    Color(0xFF000000),
                     ColorConstantsdarkThemeT4.lightColor,
                  ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                // Header Section
                _buildHeader(
                    context,
                    searchController,
                    searchFocusNode,
                    isSearchActive,
                    searchedProducts,
                    searchPageNo,
                    hasMoreSearchResults,
                    isSearchLoading,
                    _searchDebouncer),

                // Body content - show search results when active, otherwise show normal content
                Expanded(
                  child: Obx(() {
                    if (isSearchActive.value) {
                      return SingleChildScrollView(
                        controller: searchScrollController,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildSearchResults(),
                          ],
                        ),
                      );
                    } else {
                      return RefreshIndicator.adaptive(
                        onRefresh: () async {
                          controller.setSelectedParentCategory = 0;
                          overlayLoading(
                            controller.getProductsPreview(
                              isReftech: true,
                              onError: (msg) =>
                                  overlaySnackBar(message: msg, error: true),
                            ),
                          );
                        },
                        child: Obx(() {
                          final catCount =
                              controller.filteredFeaturedCategoriesList.length;
                          return ListView.builder(
                            padding: EdgeInsets.only(top: 0),
                            itemCount: catCount + 3,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return SizedBox.shrink();
                              }
                              if (index == 1) {
                                return HomeBanners(
                                    scrollController: scrollController);
                              }

                              if (index == catCount + 2) {
                                return SizedBox(height: 20.r);
                              }

                              return customVariant(
                                category: controller
                                    .filteredFeaturedCategoriesList[index - 2],
                              );
                            },
                          );
                        }),
                      );
                    }
                  }),
                ),
              ],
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
                return Container(
                  decoration:  BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.3277, 1.0],
                      colors: [
                        Color(0xFFFFFFFF),
                        ColorConstantsThemeT4.lightColor,
                      ],
                    ),
                  ),
                  child:  Scaffold(
                    resizeToAvoidBottomInset: false,
                    backgroundColor: Colors.transparent,
                    body: Center(
                        child: customLoading()),
                  ),
                );
              } else if (snapshot.connectionState == ConnectionState.done) {
                return GetBuilder<ProductController>(builder: (_) {
                  return mainPageView();
                });
              } else {
                return Container(
                  decoration:  BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.3277, 1.0],
                      colors: [
                        Color(0xFFFFFFFF),
                        ColorConstantsThemeT4.lightColor,
                      ],
                    ),
                  ),
                  child: const Scaffold(
                    resizeToAvoidBottomInset: false,
                    backgroundColor: Colors.transparent,
                    body: Center(child: Text("Something went wrong")),
                  ),
                );
              }
            },
          )
        : mainPageView();
  }

  // Search function with debounce and pagination
  Future<void> _performSearch(
      String query,
      int pageNo,
      Rx<ProductResponseModel> searchedProducts,
      RxBool isSearchLoading,
      RxBool hasMoreSearchResults,
      DebouncerService debouncer,
      bool doClear) async {
    // Require at least 3 characters to trigger search
    if (query.trim().length < 3) {
      if (doClear) {
        searchedProducts.value =
            ProductResponseModel(products: [], totalCount: 0);
        hasMoreSearchResults.value = false;
      }
      return;
    }

    debouncer.run((currentText) async {
      final String trimmed = currentText.trim();
      if (trimmed.isEmpty || trimmed.length < 3) {
        searchedProducts.value =
            ProductResponseModel(products: [], totalCount: 0);
        hasMoreSearchResults.value = false;
        return;
      }

      if (doClear) {
        searchedProducts.value =
            ProductResponseModel(products: [], totalCount: 0);
        // Reset pagination
        // searchPageNo.value = 1; // Don't reset here as it's passed as parameter
      }

      isSearchLoading.value = true;

      final ProductController productController = Get.find<ProductController>();
      final result = await productController.getPaginatedSearchProduct(
        pageNo: pageNo,
        searchText: trimmed,
      );

      if (result != null) {
        if (pageNo == 1) {
          searchedProducts.value = result;
        } else {
          // Add new results to existing ones for pagination
          final updatedProducts =
              List<ProductPreviewModel>.from(searchedProducts.value.products);
          updatedProducts.addAll(result.products);
          searchedProducts.value = ProductResponseModel(
            products: updatedProducts,
            totalCount: result.totalCount,
          );
        }
        hasMoreSearchResults.value = searchedProducts.value.products.length <
            searchedProducts.value.totalCount;
      }

      isSearchLoading.value = false;
    }, query);
  }



  Widget _buildHeader(
      BuildContext context,
      TextEditingController searchController,
      FocusNode searchFocusNode,
      RxBool isSearchActive,
      Rx<ProductResponseModel> searchedProducts,
      RxInt searchPageNo,
      RxBool hasMoreSearchResults,
      RxBool isSearchLoading,
      DebouncerService searchDebouncer) {
    final memberController = Get.find<MemberController>();
    final NotificationController notificationController = Get.find();

    return Container(
      padding: EdgeInsets.all(16.r),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                'lib/assets/images/icon_tr.png',
                width: 50.r,
                height: 50.r,
              ),
              SizedBox(width: 8.w),

              SvgPicture.asset(
                'lib/assets/icons/gold/vectorline.svg',
                width: 2.w,
                height: 40.h,
              ),
              SizedBox(width: 12.w),

              // Parent category tabs - ONLY show when search is not active
              Expanded(
                child: Obx(() => !isSearchActive.value
                    ? parentCategoryTabs()
                    : parentCategoryTabs()),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Subcategories row - ONLY show when search is not active
          Obx(() => !isSearchActive.value
              ? _buildSubcategoriesRow(context)
              : SizedBox()),

          // Add spacing only when subcategories are shown
          Obx(() =>
              !isSearchActive.value ? SizedBox(height: 16.h) : SizedBox()),

          // Search bar and icons row
          Row(
            children: [
              // Search bar with overlay functionality
              _buildIntegratedSearchBar(
                  context,
                  searchController,
                  searchFocusNode,
                  isSearchActive,
                  searchedProducts,
                  searchPageNo,
                  hasMoreSearchResults,
                  isSearchLoading,
                  searchDebouncer),
              SizedBox(width: 12.r),
              // Notification icon
              GestureDetector(
                onTap: () {
                  memberController.member == null
                      ? Get.to(() => const EmtyNotificationPage())
                      : Get.to(() => const NotificationPage());
                },
                child: Obx(() {
                  // Check for unread notifications
                  final hasUnread = notificationController.notificationList
                      .where((n) => !n.isRead)
                      .isNotEmpty;

                  return Stack(
                    children: [
                      Theme.of(context).brightness == Brightness.dark
                          ? ShaderMask(
                              shaderCallback: (Rect bounds) {
                                return 
                                ColorConstantsdarkThemeT4.primaryBox
                                
                                
                                .createShader(bounds);
                              },
                              child: Icon(
                                Icons.notifications_outlined,
                                size: 24.r,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              Icons.notifications_outlined,
                              size: 24.r,
                              color: ColorConstantsThemeT4.greyColor,
                            ),
                      // Show badge for unread notifications
                      if (memberController.member != null && hasUnread)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ),
              SizedBox(width: 16.r),
              // Profile icon
              GestureDetector(
                onTap: () {
                  Get.to(() => const AccountPage());
                },
                child: Theme.of(context).brightness == Brightness.dark
                    ? ShaderMask(
                        shaderCallback: (Rect bounds) {
                          return  ColorConstantsdarkThemeT4.primaryBox.createShader(bounds);
                        },
                        child: Icon(
                          Icons.person_outline,
                          size: 24.r,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        Icons.person_outline,
                        size: 24.r,
                        color: ColorConstantsThemeT4.greyColor,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIntegratedSearchBar(
      BuildContext context,
      TextEditingController searchController,
      FocusNode searchFocusNode,
      RxBool isSearchActive,
      Rx<ProductResponseModel> searchedProducts,
      RxInt searchPageNo,
      RxBool hasMoreSearchResults,
      RxBool isSearchLoading,
      DebouncerService searchDebouncer) {
    final ProductController controller = Get.find();

    return Flexible(
      flex: 1,
      child: GestureDetector(
        onTap: () {
          // Calculate dynamic header height
          double baseHeaderHeight = 90.h; // Base header height

          // Add subcategory height if subcategories are shown
          final bool showSubcategories =
              controller.selectedParentCategorysRx.value?.parentCatID != 0 &&
                  controller.filteredFeaturedCategoriesList.isNotEmpty;

          double dynamicTopPosition = baseHeaderHeight;
          if (showSubcategories) {
            dynamicTopPosition += 90 + 16; // subcategory height + spacing
          }

          // Show search overlay with dynamic positioning
          showGeneralDialog(
            context: context,
            barrierDismissible: true,
            barrierLabel: "Dismiss",
            barrierColor: Colors.transparent,
            transitionDuration: Duration.zero,
            pageBuilder: (context, anim1, anim2) {
              return SafeArea(
                child: Stack(
                  children: [
                    Positioned(
                      top:
                          dynamicTopPosition, // Dynamic position based on header content
                      left: 0,
                      right: 0,
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(16.r),
                        ),
                        elevation: 8,
                        child: Container(
                          constraints: BoxConstraints.loose(Size(
                            double.infinity,
                            0.7.sh -
                                dynamicTopPosition, // Adjust height accordingly
                          )),
                          width: double.infinity,
                          child: const SearchCategoryPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
        child: Container(
          height: 48.h,
          padding: EdgeInsets.all(1.0),
          decoration: BoxDecoration(
            gradient:  LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [
                ColorConstantsThemeT4.outlineSecondary,
                ColorConstantsThemeT4.outlinePrimary,
              ],
              stops: [0.2224, 0.9977],
            ),
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? ColorConstantsdarkThemeT4.backgroundColor
                  : const Color(0xFFFDF9F1),
              borderRadius: BorderRadius.circular(24.r - 1.5),
            ),
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  color: ColorConstantsThemeT4.outlinePrimary,
                  size: 20.r,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'Search products or categories',
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubcategoriesRow(BuildContext context) {
    final ProductController controller = Get.find();

    return Obx(() {
      if (controller.selectedParentCategorysRx.value?.parentCatID == 0) {
        return const SizedBox();
      }

      if (controller.filteredFeaturedCategoriesList.isEmpty) {
        return const SizedBox();
      }

      return SizedBox(
        height: 90.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          itemCount: controller.filteredFeaturedCategoriesList.length,
          itemBuilder: (context, index) {
            final category = controller.filteredFeaturedCategoriesList[index];
            final categoryBreadcrumb = category.categoryBreadCrumb ?? "";
            final categoryName = getCategoryName(categoryBreadcrumb);

            List<ProductPreviewModel> categoryProducts = [];

            final exactMatches = controller.getProductList.where((product) {
              return product.categoryName == categoryBreadcrumb;
            }).toList();

            final lastPartMatches = controller.getProductList.where((product) {
              final productLastPart = getCategoryName(product.categoryName);
              return productLastPart == categoryName;
            }).toList();

            final Set<String> addedIds = {};
            categoryProducts.addAll(exactMatches
                .where((p) => addedIds.add(p.productID.toString())));
            categoryProducts.addAll(lastPartMatches
                .where((p) => addedIds.add(p.productID.toString())));

            String? productImageUrl = categoryProducts.isNotEmpty
                ? categoryProducts.first.imageName
                : null;

            return GestureDetector(
              onTap: () {
                if (categoryProducts.isNotEmpty) {
                  Get.to(() => CategoryProductsPage(
                        categoryName: getFeaturedCategoryName(
                            categoryProducts.first.breadCrumb),
                      ));
                }
              },
              child: Container(
                width: 70.w,
                margin: EdgeInsets.symmetric(horizontal: 8.w),
                child: Column(
                  children: [
                    Container(
                      width: 50.r,
                      height: 50.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:  ColorConstantsThemeT4.background.withOpacity(0.3),
                        border: Border.all(
                          color: ColorConstantsThemeT4.background,
                          width: 2,
                        ),
                      ),
                      child:
                          productImageUrl != null && productImageUrl.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(25.r),
                                  child: Image.network(
                                    productImageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        Icons.category,
                                        color: const Color(0xFFB78E22),
                                        size: 25.r,
                                      );
                                    },
                                  ),
                                )
                              : Icon(
                                  Icons.category,
                                  color: const Color(0xFFB78E22),
                                  size: 25.r,
                                ),
                    ),
                    SizedBox(height: 8.r),
                    // Category name
                    Text(
                      getCategoryNameLast(categoryName),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).brightness == Brightness.light
                            ? Colors.black87
                            : Colors.white70,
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
      );
    });
  }

  String getCategoryNameLast(String breadcrumb) {
    final catNameList = breadcrumb.split(">");
    return catNameList.isNotEmpty ? catNameList.last.trim() : "";
  }

  Widget parentCategoryTabs() {
    final ProductController controller = Get.find();

    return Obx(() {
      if (controller.getActiveParentCategories.isEmpty) return const SizedBox();
      print(
          'Active categories count: ${controller.getActiveParentCategories.length}');
      print(
          'Active categories: ${controller.getActiveParentCategories.map((c) => c.categoryName).join(', ')}');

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
          SizedBox(
            height: 30.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: displayCategories.length,
              itemBuilder: (context, index) {
                final category = displayCategories[index];

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: GestureDetector(
                    onTap: () {
                      controller.setSelectedParentCategorys(category);
                    },
                    child: Obx(() {
                      final isSelected = controller
                              .selectedParentCategorysRx.value?.parentCatID ==
                          category.parentCatID;

                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              ColorConstantsThemeT4.outlineSecondary, // #FAD75B
                              ColorConstantsThemeT4.outlinePrimary, // #7D6824
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Container(
                          margin: EdgeInsets.all(0.5),
                          padding: EdgeInsets.symmetric(
                              horizontal: 16.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (Theme.of(context).brightness ==
                                        Brightness.light
                                    ? Colors.transparent
                                    : Colors.transparent)
                                : (Theme.of(context).brightness ==
                                        Brightness.light
                                    ? Colors.white
                                    : ColorConstantsdarkThemeT4
                                        .backgroundColor),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: Text(
                              category.categoryName,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT4.backgroundColor
                                        : ColorConstantsdarkTheme.textColor
                                    : (Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.subtextColor
                                        : ColorConstantsdarkTheme.textColor),
                              ),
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
        ],
      );
    });
  }
}
