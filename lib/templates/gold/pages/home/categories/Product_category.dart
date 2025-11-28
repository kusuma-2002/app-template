import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/utils/mini_func.dart';

import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../../widgets/app_bar.dart';
import '../category_products.dart';

class ProductCategoryPage extends StatefulWidget {
  const ProductCategoryPage({super.key});

  @override
  _ProductCategoryPageState createState() => _ProductCategoryPageState();
}

class _ProductCategoryPageState extends State<ProductCategoryPage> {
  final ProductController productController = Get.put(ProductController());
  var categoryMap = <String, List<ProductPreviewModel>>{};

  @override
  void initState() {
    super.initState();
    for (var product in productController.getProductList) {
      categoryMap.putIfAbsent(product.categoryName, () => []).add(product);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? ColorConstantsdarkThemeT4.backgroundColor
          : ColorConstantsThemeT4.backgroundColor,
      appBar: customAppBar(
        showBackButton: false,
        backgroundColor: isDarkMode
            ? ColorConstantsdarkThemeT4.backgroundColor
            : ColorConstantsThemeT4.backgroundColor,
        context,
        centerTitle: true,
        title: 'Categories',
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar

            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                child: GridView.builder(
                  itemCount: categoryMap.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: 2.3,
                  ),
                  itemBuilder: (context, index) {
                    var categoryName = categoryMap.keys.elementAt(index);
                    var categoryProducts = categoryMap[categoryName]!;

                    return GestureDetector(
                      onTap: () => Get.to(() => CategoryProductsPage(
                            categoryName: getFeaturedCategoryName(
                                categoryProducts.first.breadCrumb),
                          )),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: isDarkMode
                              ?  LinearGradient(
                                  colors: [
                                    ColorConstantsdarkThemeT4.primaryColor,
                                    ColorConstantsdarkThemeT4.secondary,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                )
                              :  LinearGradient(
                                  colors: [
                                    ColorConstantsThemeT4.primaryColor,
                                    ColorConstantsThemeT4.secondary
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        padding: EdgeInsets.symmetric(
                            vertical: 10.h, horizontal: 16.w),
                        child: Center(
                          child: Text(
                            categoryName,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: "Montserrat",
                              overflow: TextOverflow.ellipsis,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}