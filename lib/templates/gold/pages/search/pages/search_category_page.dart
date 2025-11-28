import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../controller/member_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../home/category_products.dart';
import '../../notifications/notifications_page.dart';
import '../../notifications/widgets/emty_notification_page.dart';
import '../../profile/account_page.dart';

class SearchCategoryPage extends StatelessWidget {
  const SearchCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find<ProductController>();
    final memberController = Get.find<MemberController>();
    final TextEditingController searchController = TextEditingController();
    final FocusNode searchFocusNode = FocusNode();
    
    // Add this reactive variable to track if search is active
    final RxBool isSearchActive = false.obs;

    final isLight = Theme.of(context).brightness == Brightness.light;

    Widget buildSearchBar() {
      return Expanded(
        child: Container(
          height: 48.h,
          padding: EdgeInsets.all(1.0), 
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
                colors: [
                Color(0xFFB78E22), // 20% opacity
                Color(0xFFECCB58),
                Color(0xFFFFDE6D),
                Color(0xFFECCB58),
                Color(0xFFB78E22),
              ],
              stops: [0.0, 0.2, 0.5, 0.8, 1.0],
            ),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Container(
            decoration: BoxDecoration(
             gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFB78E22), // 20% opacity
                Color(0xFFECCB58),
                Color(0xFFFFDE6D),
                Color(0xFFECCB58),
                Color(0xFFB78E22),
              ],
              stops: [0.0, 0.2, 0.5, 0.8, 1.0],
            ),
              borderRadius: BorderRadius.circular(20.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  color: const Color(0xFF7D6824), // match gradient theme
                  size: 20.r,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextField(
                    focusNode: searchFocusNode,
                    controller: searchController,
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
                      color: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.textPrimary:ColorConstantsdarkThemeT4.textPrimary,
                    ),
                    onTap: () {
                      // WHEN USER TAPS ON SEARCH - SHOW ALL PRODUCTS/CATEGORIES
                      isSearchActive.value = true;
                      // Load all products when search is tapped
                      controller.setSearchProductList = ''; // This should show all products
                    },
                    onChanged: (value) {
                      controller.setSearchProductList = value;
                    },
                  ),
                ),
                Obx(() => isSearchActive.value && searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: const Color(0xFF7D6824),
                          size: 18.w,
                        ),
                        onPressed: () {
                          searchController.clear();
                          controller.setSearchProductList = '';
                        },
                      )
                    : isSearchActive.value
                        ? IconButton(
                            icon: Icon(
                              Icons.close,
                              color: const Color(0xFF7D6824),
                              size: 18.w,
                            ),
                            onPressed: () {
                              searchController.clear();
                              searchFocusNode.unfocus();
                              isSearchActive.value = false;
                              controller.setSearchProductList = '';
                            },
                          )
                        : SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildTopRow() {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            // Search Bar - same as MainPage
            buildSearchBar(),
            SizedBox(width: 12.r),
            
            // Notification icon - same as MainPage
            GestureDetector(
              onTap: () {
                memberController.member == null
                    ? Get.to(() => const EmtyNotificationPage())
                    : Get.to(() => const NotificationPage());
              },
              child: Stack(
                children: [
                  Theme.of(context).brightness == Brightness.dark
                      ? ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return   ColorConstantsdarkThemeT4.primaryBox.createShader(bounds);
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
                        if (memberController.member != null)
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
              ),
            ),
            
            SizedBox(width: 8.r),
            
            // Profile icon - same as MainPage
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
      );
    }

    Widget buildCategoryCard(List<ProductPreviewModel> products) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
        child: GestureDetector(
          onTap: () {
            Get.to(() => CategoryProductsPage(categoryName:getFeaturedCategoryName( products.first.breadCrumb)));
          },
          child: Container(
            decoration: BoxDecoration(
              color: isLight
                  ? Colors.transparent
                  : ColorConstantsdarkThemeT2.backgroundBoxColor,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: isLight
                    ? ColorConstantsThemeT2.backgroundBoxColor
                    : ColorConstantsdarkThemeT2.textColor,
              ),
            ),
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(50.r),
                  child: Image.network(
                    products.first.imageName,
                    width: 35.w,
                    height: 35.h,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 35.w,
                        height: 35.h,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(50.r),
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
                      SizedBox(height: 4.h),
                      Text(
                        products.first.categoryName,
                        style: TextStyle(
                          fontFamily: "Lato",
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: isLight
                              ? ColorConstantsThemeT2.textColor
                              : ColorConstantsdarkThemeT2.textColor,
                        ),
                      ),
                      Text(
                        "${products.length} products",
                        style: TextStyle(
                          fontFamily: "Lato",
                          fontSize: 11.sp,
                          color: isLight
                              ? ColorConstantsThemeT2.subtextColor
                              : ColorConstantsdarkThemeT2.subtextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18.r,
                  color: isLight
                      ? ColorConstantsThemeT2.subtextColor
                      : ColorConstantsdarkThemeT2.subtextColor,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isLight
            ? Colors.white
            : Colors.black,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16.r),
          bottomRight: Radius.circular(16.r),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row with search bar and icons - same layout as MainPage
          buildTopRow(),
          
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 5.h),
            child: Text(
              "Discover from our wide range of categories",
              style: TextStyle(
                fontFamily: "Lato",
                fontSize: 16.r,
                fontWeight: FontWeight.w600,
                color: isLight
                    ? ColorConstantsThemeT2.textColor
                    : ColorConstantsdarkThemeT2.textColor,
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Obx(() {
            final Map<String, List<ProductPreviewModel>> catProducts = {};
            for (var product in controller.getSearchProductList) {
              catProducts.putIfAbsent(product.categoryName, () => []).add(product);
            }

            // Show placeholder when search is not active
            if (!isSearchActive.value) {
              return Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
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
                  ),
                ),
              );
            }

            // Show "no results" only when actively searching and no results found
            if (isSearchActive.value && controller.getSearchProductList.isEmpty) {
              return Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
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
                          fontFamily: "Lato",
                          fontSize: 18.r,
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
                  ),
                ),
              );
            }

           
            if (isSearchActive.value && controller.getSearchProductList.isNotEmpty) {
              return Expanded(
                child: ListView(
                  children: catProducts.values
                      .map((products) => buildCategoryCard(products))
                      .toList(),
                ),
              );
            }

            return SizedBox.shrink();
          }),
        ],
      ),
    );
  }
}