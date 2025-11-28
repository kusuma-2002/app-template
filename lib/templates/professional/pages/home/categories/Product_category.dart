import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/professional/widgets/mini_widget.dart';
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
  Map<String, int> realCounts = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    for (var product in productController.getProductList) {
      categoryMap.putIfAbsent(product.categoryName, () => []).add(product);
    }
    _getRealCounts();
  }

  Future<void> _getRealCounts() async {
    final futures = <Future>[];

    for (var entry in categoryMap.entries) {
      final breadcrumb = entry.value.first.breadCrumb;
      final temp = ProductController();
      temp.resetCategoryProductInfo();

      futures.add(
        temp
            .getFeaturedPaginatedProducts(
                breadcrumb: breadcrumb, productCount: 50)
            .then((_) {
          realCounts[entry.key] = temp.getCategoryProductList.length;
        }).catchError((e) {
          // Fallback to local count if error
          realCounts[entry.key] = entry.value.length;
        }),
      );
    }

    await Future.wait(futures);

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: customAppBar(
        context,
        title: ' Categories',
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 22.r, vertical: 18.r),
              child: Text(
                'Discover from our wide range of categories',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor,
                ),
              ),
            ),
            Expanded(
              child: isLoading
                  ? Center(child: customLoading())
                  : ListView.builder(
                      itemCount: categoryMap.length + 1,
                      itemBuilder: (context, index) {
                        if (index == categoryMap.length) {
                          return const SizedBox(
                            height: 30,
                          );
                        }
                        var categoryName = categoryMap.keys.elementAt(index);
                        var categoryProducts = categoryMap[categoryName]!;

                        return Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 20.w, vertical: 4.h),
                          child: GestureDetector(
                            onTap: () => Get.to(() => CategoryProductsPage(
                                  // products: categoryProducts,
                                  categoryName: getFeaturedCategoryName(
                                      categoryProducts.first.breadCrumb),
                                )),
                            child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? const Color(0xFFF6F5F9)
                                      : ColorConstantsdarkThemeT2.cardColor,
                                  borderRadius: BorderRadius.circular(
                                      8), // Rounded corners
                                ),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14.w, vertical: 6.h),
                                child: Row(
                                  children: [
                                    Semantics(
                                      enabled: true,
                                      identifier: 'img_prod',
                                      child: Container(
                                        height: 73,
                                        width: 60,
                                        margin:
                                            const EdgeInsets.only(right: 12),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child: Image.network(
                                            categoryProducts.first.imageName,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment
                                            .center, // Center text vertically

                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Semantics(
                                            enabled: true,
                                            child: Text(
                                              categoryName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Semantics(
                                            enabled: true,
                                            child: Text(
                                              // "${categoryProducts.length} ${categoryProducts.length == 1 ? 'item' : 'items'}",
                                              "${realCounts[categoryName] ?? categoryProducts.length} ${(realCounts[categoryName] ?? categoryProducts.length) == 1 ? 'item' : 'items'}",
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Semantics(
                                      button: true,
                                      identifier: 'btn_arrow_forward_ios',
                                      enabled: true,
                                      onTap: () => FocusScope.of(context)
                                          .requestFocus(
                                              FocusNode()), // optional action
                                      child: SvgPicture.asset(
                                        "lib/assets/icons/professional/arrow_right.svg",
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.subtextColor
                                            : ColorConstantsdarkThemeT2
                                                .subtextColor,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 10,
                                    )
                                  ],
                                )),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
