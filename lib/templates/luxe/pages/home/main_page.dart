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

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/num_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/models/parent_category_model.dart';
import 'package:new_big_boss/templates/luxe/widgets/overlay_snackbar.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/address_controller.dart';
import '../../../../controller/notification_controller.dart';
import '../../../../controller/product_controller.dart';
import '../../../../models/featured_categories_model.dart';
import '../../../../models/product_preview_model.dart';
import '../../../../utils/mini_func.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../address/address_page.dart';
import '../auth/new_pages/login_page.dart';
import '../notifications/notifications_page.dart';
import '../profile/account_page.dart';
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
      final products = controller.getProductList.where((pro) {
        // print("${pro.categoryName} == $catName");
        return pro.categoryName == catName;
      }).toList();
      if (products.isEmpty) {
        return const SizedBox();
      }

      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: 10.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                ),
                child: Row(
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
                              fontFamily: "Lato",
                              fontWeight: FontWeight.w700,
                              fontSize: 14.sp,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (products.length > 2)
                      GestureDetector(
                        onTap: () {
                          Get.to(() => CategoryProductsPage(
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
                                Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "View all",
                                        style: TextStyle(
                                          fontFamily: "Lato",
                                          fontWeight: FontWeight.w900,
                                          fontSize: 11.r,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsThemeT3
                                                  .primaryColor
                                              : ColorConstantsdarkThemeT3
                                                  .textColor,
                                        ),
                                      ),
                                      Container(
                                        height: 0.8.h,
                                        width: 40.w,
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT3.primaryColor
                                            : ColorConstantsdarkThemeT3
                                                .textColor,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                            )),
                      )
                  ],
                )),
            SizedBox(height: 14.h),
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: products.length > 2 ? 2 : products.length,
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
              ),
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.all(4.0.r),
                  child: ProductWidget(product: products[index]),
                );
              },
            ),
          ],
        ),
      );
    }

    Widget singleCatProducts({required FeaturedCategoriesModel category}) {
      final catName = getCategoryName(category.categoryBreadCrumb!);
      final products = controller.getProductList.where((pro) {
        print("${pro.categoryName} == $catName");
        return pro.categoryName == catName;
      }).toList();

      if (products.isEmpty) {
        return const SizedBox();
      }

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(products.first.categoryName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.r,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                    )),
            SizedBox(height: 12.h),
            GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    mainAxisExtent: 130.r,
                    mainAxisSpacing: 7.h,
                    crossAxisSpacing: 20.r),
                itemBuilder: (context, index) {
                  return ProductWidget(product: products[index]);
                }),
          ],
        ),
      );
    }

    Widget mainPageView() {
      double appBarHeight = 127.h;

      return Padding(
        padding: EdgeInsets.only(bottom: 20.h),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backColor,
          // : const Color(0xFF00B26D),
          body: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SizedBox(
                  height: appBarHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20.r),
                      bottomRight: Radius.circular(20.r),
                    ),
                    child: Container(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.primaryColor
                          : ColorConstantsdarkThemeT3.backgroundBoxColor,
                      child: homeAppBar(context),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                top: appBarHeight,
                child: Container(
                  // ✅ No need for bottom padding manually
                  decoration: BoxDecoration(
                    gradient: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryGradient
                        : ColorConstantsdarkThemeT3.primaryGradient,
                  ),
                  child: RefreshIndicator.adaptive(
                    displacement: 50.r,
                    edgeOffset: 0.r,
                    color: ColorConstantsThemeT3.primaryColor,
                    onRefresh: () async {
                      overlayLoading(controller.getProductsPreview(
                        isReftech: true,
                        onError: (msg) =>
                            overlaySnackBar(message: msg, error: true),
                      ));
                    },
                    child: Obx(() {
                      final catCount =
                          controller.filteredFeaturedCategoriesList.length;
                      return ListView.builder(
                        controller: scrollController,
                        itemCount: catCount + 3,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(top: 15.h, bottom: 10.h),
                              child: HomeBanners(
                                  scrollController: scrollController),
                            );
                          } else if (index == 1) {
                            return parentCategoryTabs();
                          } else if (index == 2 && catCount == 1) {
                            return singleCatProducts(
                              category: controller
                                  .filteredFeaturedCategoriesList[index - 2],
                            );
                          } else if (index == catCount + 2) {
                            return SizedBox(height: 30.h);
                          }

                          return customVariant(
                            category: controller
                                .filteredFeaturedCategoriesList[index - 2],
                          );
                        },
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return controller.getProductList.isEmpty
        ? FutureBuilder(
            future: controller.getProductsPreview(
                isReftech: true,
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

Widget homeAppBar(BuildContext context) {
  final AddressController controller = Get.find<AddressController>();
  final MemberController memberController = Get.find();
  if (memberController.member != null && controller.getAddressList.isEmpty) {
    controller.getWarehouseList(
        onError: (v) =>
            OverlaySnackBarWidget(message: v, exitFm: () {}, isError: true));
  }
  return Column(
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            'lib/assets/images/icon_tr.png',
            fit: BoxFit.cover,
            width: 70.w,
            height: 70.h,
          ),
          Expanded(
            child: Obx(() {
              final defaultAddress = controller.getAddressList
                  .firstWhereOrNull((add) => add.isDefault == true);

              if (defaultAddress != null) {
                final addressType = controller.addressTypes
                        .firstWhereOrNull(
                            (add) => add.lookupID == defaultAddress.addressType)
                        ?.lookupCode ??
                    '';

                return GestureDetector(
                  onTap: () {
                    Get.to(() => const AddressPage(showtitle: true));
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "Delivering to ",
                                  style: TextStyle(
                                    fontFamily: "Lato",
                                    fontSize: 13.r,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3
                                            .backgroundBoxColor
                                        : ColorConstantsdarkThemeT3.textColor,
                                  ),
                                ),
                                TextSpan(
                                  text: addressType,
                                  style: TextStyle(
                                    fontFamily: "Lato",
                                    fontSize: 13.r,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3
                                            .backgroundBoxColor
                                        : ColorConstantsdarkThemeT3.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.backgroundBoxColor
                                    : ColorConstantsdarkThemeT3.textColor,
                            size: 20.r,
                          ),
                        ],
                      ),
                      Text(
                        '${defaultAddress.address1}, ${defaultAddress.city},${defaultAddress.zipCode}',
                        style: TextStyle(
                          fontFamily: "Lato",
                          fontSize: 10.r,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT3.backgroundBoxColor
                                  : ColorConstantsdarkThemeT3.textColor,
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return GestureDetector(
                  onTap: () {
                    final MemberController controller = Get.find();

                    if (controller.member == null) {
                      Get.to(() => const AccountPage());
                      return;
                    }
                    Get.to(() => const AddressPage());
                  },
                  child: Text(
                    'Add an address \nfor quick access',
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontSize: 16.sp,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.backgroundBoxColor
                              .withOpacity(0.4.r)
                          : ColorConstantsdarkThemeT3.textColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                );
              }
            }),
          ),
          SizedBox(
            width: 5.w,
          ),
          Stack(
            children: [
              Obx(() {
                final notificationController =
                    Get.find<NotificationController>();
                final unreadCount =
                    notificationController.getUnReadNotifications;
                final showBadge = unreadCount > 0;
                final badgeText = unreadCount > 99 ? '99+' : '$unreadCount';
                final badgeFontSize = unreadCount > 99 ? 8.sp : 10.sp;
                final isLightTheme =
                    Theme.of(context).brightness == Brightness.light;

                return GestureDetector(
                  onTap: () {
                    Get.to(() => const NotificationPage());
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(right: 10.w),
                        child: SvgPicture.asset(
                          'lib/assets/icons/luxe/notification.svg',
                          height: 20.h,
                          width: 20.w,
                        ),
                      ),
                      if (showBadge)
                        Positioned(
                          top: -5.h,
                          right: 3.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: unreadCount > 99 ? 3.w : 4.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: isLightTheme
                                  ? ColorConstantsThemeT3.deleteIconColor
                                  : ColorConstantsdarkThemeT3.deleteIconColor,
                              shape: BoxShape.circle,
                            ),
                            constraints: BoxConstraints(
                              minWidth: unreadCount > 99 ? 20.w : 16.w,
                              minHeight: 16.h,
                            ),
                            child: Center(
                              child: Text(
                                badgeText,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: "Lato",
                                  color: isLightTheme
                                      ? ColorConstantsThemeT3.backgroundBoxColor
                                      : ColorConstantsdarkThemeT3
                                          .backgroundBoxColor,
                                  fontSize: badgeFontSize,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(right: 7.w),
            child: GestureDetector(
              onTap: () {
                Get.to(() => const AccountPage());
              },
              child: GetBuilder<MemberController>(
                builder: (controller) {
                  if (controller.member != null &&
                      controller.member!.profilePhoto.isNotEmpty) {
                    return CircleAvatar(
                      radius: 24.r,
                      backgroundColor: Colors.transparent,
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: controller.member!.profilePhoto,
                          height: 23.h,
                          width: 26.w,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => customLoading(),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                    );
                  } else {
                    return CircleAvatar(
                      radius: 24.r,
                      backgroundColor: Colors.transparent,
                      child: ClipOval(
                        child: SvgPicture.asset(
                          'lib/assets/icons/luxe/account_circle.svg',
                          height: 20.h,
                          width: 20.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          )
        ],
      ),
      Padding(
        padding: EdgeInsets.only(left: 15.w, right: 15.w),
        child: GestureDetector(
          onTap: () {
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
                        top: 70.h,
                        left: 0,
                        right: 0,
                        child: Material(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(16.r),
                          ),
                          elevation: 8,
                          child: Container(
                            constraints: BoxConstraints.loose(Size(
                              double.infinity,
                              0.5.sh,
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
            height: 38.h,
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.subtextColor.withOpacity(0.8)
                    : ColorConstantsdarkThemeT3.textColor,
              ),
              borderRadius: BorderRadius.circular(12.r),
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.backgroundBoxColor
                  : ColorConstantsdarkThemeT3.backgroundBoxColor,
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            alignment: Alignment.center,
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.subtextColor.withOpacity(0.6)
                      : ColorConstantsdarkThemeT3.subtextColor,
                  size: 23.r,
                ),
                SizedBox(
                  width: 10.w,
                ),
                Text(
                  'Search by a product name or brand name',
                  style: TextStyle(
                    fontFamily: "Lato",
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.subtextColor.withOpacity(0.8)
                        : ColorConstantsdarkThemeT3.subtextColor,
                    fontSize: 12.r,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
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

    // If no category is selected yet, default to "All"
    controller.selectedParentCategorysRx.value ??= allCategory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 20.w, right: 10.w),
          child: SizedBox(
            height: 34.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: displayCategories.length,
              itemBuilder: (context, index) {
                final category = displayCategories[index];

                return Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: GestureDetector(
                    onTap: () {
                      final isSelected = controller
                              .selectedParentCategorysRx.value?.parentCatID ==
                          category.parentCatID;

                      if (isSelected && category.parentCatID != 0) {
                        controller.setSelectedParentCategorys(allCategory);
                      } else {
                        controller.setSelectedParentCategorys(category);
                      }
                    },
                    child: Obx(() {
                      final isSelected = controller
                              .selectedParentCategorysRx.value?.parentCatID ==
                          category.parentCatID;

                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? isLightTheme
                                  ? ColorConstantsThemeT3.primaryColor
                                      .withOpacity(0.1)
                                  : ColorConstantsdarkThemeT3.backgroundBoxColor
                              : isLightTheme
                                  ? ColorConstantsThemeT3.backgroundBoxColor
                                  : ColorConstantsdarkThemeT3
                                      .backgroundBoxColor,
                          borderRadius: BorderRadius.circular(40.r),
                          border: isSelected
                              ? Border.all(
                                  color: isLightTheme
                                      ? ColorConstantsThemeT3.primaryColor
                                      : ColorConstantsdarkThemeT3.primaryColor,
                                  width: 1,
                                )
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            category.categoryName,
                            style: TextStyle(
                              fontFamily: "Lato",
                              fontSize: 12.r,
                              fontWeight: FontWeight.w400,
                              color: isSelected
                                  ? isLightTheme
                                      ? ColorConstantsThemeT3.primaryColor
                                      : ColorConstantsdarkThemeT3.primaryColor
                                  : isLightTheme
                                      ? ColorConstantsThemeT3.textColor
                                      : ColorConstantsdarkThemeT3.textColor,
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

Widget _buildSubcategoriesSection(
    ProductController controller, bool isLightTheme) {
  List<FeaturedCategoriesModel> subcategories =
      controller.filteredFeaturedCategoriesList;

  if (subcategories.isEmpty) {
    return const SizedBox();
  }

  return Padding(
    padding: EdgeInsets.only(top: 10.h, left: 16.w, right: 16.w),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 30.h,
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
                        categoryName: getFeaturedCategoryName(
                            categoryProducts.first.breadCrumb)));
                  }
                },
                child: Container(
                  padding:
                      EdgeInsets.symmetric(vertical: 6.h, horizontal: 13.w),
                  margin: EdgeInsets.symmetric(horizontal: 5.w),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40.r),
                      border: Border.all(
                        color: isLightTheme
                            ? ColorConstantsThemeT3.textColor
                            : ColorConstantsdarkThemeT3.textColor,
                      )),
                  child: Text(
                    getCategoryNameLast(categoryName),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontSize: 12.r,
                      fontWeight: FontWeight.w400,
                      color: isLightTheme
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
// Widget featuredCategoryTabs() {
//   bool isLightTheme = Theme.of(Get.context!).brightness == Brightness.light;

//   final ProductController controller = Get.find();

//   List<CategoryModel> categories = [];
//   categories.add(CategoryModel(
//       category: "  All  ", categoryID: 0, fullCategory: "  All  "));

//   for (var v in controller.getMainCategories) {
//     final featCat = controller.featuredCategoriesList
//         .firstWhereOrNull((cat) => cat.parentId == v.categoryID);
//     if (featCat != null) {
//       categories.add(v);
//     }
//   }

//   if (categories.length == 2) {
//     return const SizedBox();
//   }

//   return Padding(
//     padding: EdgeInsets.only(
//       left: 20.r,
//       right: 10.r,
//     ),
//     child: SizedBox(
//       // color: isLightTheme
//       //     ? ColorConstantsThemeT2.primaryColor
//       //     : ColorConstantsdarkThemeT2.primaryColor,
//       height: 34.r,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: categories.length,
//         itemBuilder: (context, index) {
//           return Padding(
//             padding: EdgeInsets.only(right: 8.r),
//             child: GestureDetector(
//                 onTap: () => controller.setSelectedParentCategory =
//                     categories[index].categoryID,
//                 child: Obx(() {
//                   final isSelected = controller.selectedParentCategory ==
//                       categories[index].categoryID;
//                   return Container(
//                     padding: EdgeInsets.only(left: 10.r, right: 10.r),
//                     decoration: BoxDecoration(
//                       color: isSelected
//                           ? isLightTheme
//                               ? ColorConstantsThemeT3.primaryColor
//                                   .withOpacity(0.1.r)
//                               : ColorConstantsdarkThemeT3.backgroundBoxColor
//                           : isLightTheme
//                               ? ColorConstantsThemeT3.backgroundBoxColor
//                               : ColorConstantsdarkThemeT3.backgroundBoxColor,
//                       borderRadius: BorderRadius.circular(48),
//                       border: isSelected
//                           ? Border.all(
//                               color: isLightTheme
//                                   ? ColorConstantsThemeT3.primaryColor
//                                   : ColorConstantsdarkThemeT3.primaryColor,
//                               width: 1)
//                           : null,
//                     ),
//                     child: Center(
//                       child: Text(
//                         categories[index].category,
//                         style: TextStyle(
//                           fontSize: 12.r,
//                           fontWeight: FontWeight.w400,
//                           color: isSelected
//                               ? isLightTheme
//                                   ? ColorConstantsThemeT3.primaryColor
//                                   : ColorConstantsdarkThemeT3.primaryColor
//                               : isLightTheme
//                                   ? ColorConstantsThemeT3.textColor
//                                   : ColorConstantsdarkThemeT3.textColor,
//                         ),
//                       ),
//                     ),
//                   );
//                 })),
//           );
//         },
//       ),
//     ),
//   );
// }
