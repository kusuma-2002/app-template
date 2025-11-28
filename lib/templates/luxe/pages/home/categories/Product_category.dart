import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/luxe/widgets/mini_widget.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../category_products.dart';

class ProductCategoryPage extends StatefulWidget {
  const ProductCategoryPage({super.key});

  @override
  _ProductCategoryPageState createState() => _ProductCategoryPageState();
}

class _ProductCategoryPageState extends State<ProductCategoryPage> {
  final ProductController productController = Get.put(ProductController());

  var categoryMap = <String, List<ProductPreviewModel>>{};
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxList<String> filteredCategories = <String>[].obs;
  Map<String, int> realCounts = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    for (var product in productController.getProductList) {
      categoryMap.putIfAbsent(product.categoryName, () => []).add(product);
    }
    filteredCategories.assignAll(categoryMap.keys);
    searchController.addListener(_onSearchChanged);
    _getRealCounts();
  }

Future<void> _getRealCounts() async {
  final futures = <Future>[];

  for (var entry in categoryMap.entries) {
    final breadcrumb = entry.value.first.breadCrumb;
    final temp = ProductController();
    temp.resetCategoryProductInfo();

    futures.add(
      temp.getFeaturedPaginatedProducts(breadcrumb: breadcrumb, productCount: 50)
          .then((_) {
        realCounts[entry.key] = temp.getCategoryProductList.length;
      }).catchError((e) {
       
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

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    searchQuery.value = query;

    if (query.isEmpty) {
      filteredCategories.assignAll(categoryMap.keys);
    } else {
      filteredCategories.assignAll(
        categoryMap.keys.where(
          (category) => category.toLowerCase().contains(query),
        ),
      );
    }
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT3.backgroundBoxColor
          : ColorConstantsdarkThemeT3.backgroundBoxColor,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Text(
              "Category",
              style: TextStyle(
                fontSize: 18.r,
                fontWeight: FontWeight.w700,
                fontFamily: "Lato",
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: SizedBox(
              height: 35.h,
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  hintText: 'Search by category',
                  hintStyle: TextStyle(
                    fontFamily: "Lato",
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.subtextColor.withOpacity(0.5.r)
                        : ColorConstantsdarkThemeT3.subtextColor,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 23.r,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.disabledColor
                        : ColorConstantsdarkThemeT3.subtextColor,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.disabledColor
                          : ColorConstantsdarkThemeT3.subtextColor
                              .withOpacity(0.5),
                      width: 1.0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.primaryColor
                          : ColorConstantsdarkThemeT3.primaryColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child:isLoading
      ?  Center(child: customLoading()):
            
             Obx(() {
              if (filteredCategories.isEmpty) {
                return Center(
                  child: Text(
                    "No matching categories found",
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontSize: 16.r,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.subtextColor
                          : ColorConstantsdarkThemeT3.subtextColor,
                    ),
                  ),
                );
              }

              return Padding(
                padding: EdgeInsets.only(bottom: 63.h),
                child: ListView.builder(
                  itemCount: filteredCategories.length,
                  itemBuilder: (context, index) {
                    var categoryName = filteredCategories[index];
                    var categoryProducts = categoryMap[categoryName]!;

                    return Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                      child: GestureDetector(
                        onTap: () => Get.to(() => CategoryProductsPage(
                              categoryName: getFeaturedCategoryName(
                                  categoryProducts.first.breadCrumb),
                            )),
                        child: Container(
                          height: 95.h,
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness ==
                                    Brightness.light
                                ? const Color(0xFF0079A6).withOpacity(0.05)
                                : ColorConstantsdarkThemeT3.backgroundBoxColor,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.backgroundBoxColor
                                  : ColorConstantsdarkThemeT3.subtextColor
                                      .withOpacity(0.3.r),
                            ),
                          ),
                          padding: EdgeInsets.symmetric(
                              horizontal: 14.w, vertical: 6.h),
                          child: Row(
                            children: [
                              Semantics(
                                enabled: true,
                                identifier: 'img_prod',
                                child: Container(
                                  height: 70.h,
                                  width: 90,
                                  margin: const EdgeInsets.only(right: 12),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      categoryProducts.first.imageName,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Semantics(
                                        enabled: true,
                                        child: Text(
                                          categoryName,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: "Lato",
                                            fontSize: 14.r,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        )),
                                    Semantics(
                                      enabled: true,
                                      child: Text(
                                         "${categoryProducts.length} ${categoryProducts.length == 1 ? 'item' : 'items'}",
                                      //  "${realCounts[categoryName] ?? categoryProducts.length} ${(realCounts[categoryName] ?? categoryProducts.length) == 1 ? 'item' : 'items'}",
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Semantics(
                                button: true,
                                identifier: 'btn_arrow_forward_ios',
                                enabled: true,
                                onTap: () => FocusScope.of(context)
                                    .requestFocus(FocusNode()),
                                child: Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.subtextColor
                                      : ColorConstantsdarkThemeT3.subtextColor,
                                  size: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
