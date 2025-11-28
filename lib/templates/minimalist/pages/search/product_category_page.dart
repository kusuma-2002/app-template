import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/minimalist/pages/search/search_page.dart';
import 'package:new_big_boss/utils/mini_func.dart';

import '../../../../controller/product_controller.dart';
import '../../../../models/product_preview_model.dart';
import '../home/category_products.dart';
import '../product_details/product_details_page.dart';

class ProductCategoriesAndSearchScreen extends StatefulWidget {
  const ProductCategoriesAndSearchScreen({super.key});

  @override
  _ProductCategoriesAndSearchScreenState createState() =>
      _ProductCategoriesAndSearchScreenState();
}

class _ProductCategoriesAndSearchScreenState
    extends State<ProductCategoriesAndSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ProductController productController = Get.put(ProductController());
  List<ProductPreviewModel> filteredSuggestions = [];
  bool isSearchActive = false;
  var categoryMap = <String, List<ProductPreviewModel>>{};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    for (var product in productController.getProductList) {
      categoryMap.putIfAbsent(product.categoryName, () => []).add(product);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final searchText = _searchController.text.toLowerCase();
    setState(() {
      isSearchActive = searchText.isNotEmpty;
      filteredSuggestions = productController.getProductList
          .where((product) =>
              product.productName.toLowerCase().contains(searchText) ||
              product.breadCrumb.toLowerCase().contains(searchText) ||
              product.brand.toLowerCase().contains(searchText))
          .toList();
    });
  }

  Widget _buildSearchBar() {
    return Container(
      height: 36.h,
      width: 266.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color.fromRGBO(212, 212, 212, 1)),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Icon(Icons.search, size: 20, color: Colors.grey[600]),
          ),
          Expanded(
            child: Semantics(
              identifier: 'input_search_for_your_products',
              child: TextField(
                controller: _searchController,
                onTap: () {
                  setState(() {
                    isSearchActive = true;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search by Product,Brand or Category Name',
                  border: InputBorder.none,
                  hintStyle:
                      TextStyle(color: Colors.grey[400], fontSize: 14.sp),
                  contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                ),
                style: TextStyle(fontSize: 14.sp, color: Colors.black87),
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear, color: Colors.grey[400], size: 20.w),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  isSearchActive = false;
                  filteredSuggestions = [];
                });
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestionTile(ProductPreviewModel product) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      child: Semantics(
        button: true,
        child: ListTile(
          leading: Semantics(
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: Image.network(
                product.imageName,
                width: 40.w,
                height: 50.h,
                fit: BoxFit.cover,
              ),
            ),
          ),
          title: Text(product.productName,
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400)),
          onTap: () {
            Get.to(() => ProductDetailsPage(proPreview: product));
            setState(() {
              // _searchController.text = product.productName.trim();
              isSearchActive = false;
            });
          },
        ),
      ),
    );
  }

  Widget _buildSearchOverlay() {
    if (!isSearchActive) return const SizedBox.shrink();
    return Positioned(
      top: 0.h,
      left: 0.w,
      right: 0.w,
      bottom: 0.w,
      child: Material(
        color: const Color.fromRGBO(0, 0, 0, 0.5),
        elevation: 4,
        child: Column(
          children: [
            Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                      bottomRight: Radius.circular(8)),
                  color: Color.fromRGBO(244, 247, 249, 1),
                ),
                constraints: BoxConstraints(maxHeight: 0.5.sh),
                child: ProductSeachWithPaginationWidget(onPressBack: () {
                  if (isSearchActive) {
                    setState(() {
                      isSearchActive = false;
                      _searchController.clear();
                    });
                  } else {
                    Navigator.pop(context);
                  }
                })

                //  filteredSuggestions.isEmpty
                //     ? Wrap(
                //         children: [
                //           Container(
                //             margin: EdgeInsets.all(24.r),
                //             width: double.infinity,
                //             child: Text.rich(
                //               TextSpan(
                //                 text: 'No result found for " ',
                //                 children: [
                //                   TextSpan(
                //                     text: _searchController.text,
                //                     style: TextStyle(
                //                         color:
                //                             const Color.fromRGBO(29, 27, 32, 1),
                //                         fontWeight: FontWeight.bold,
                //                         fontSize: 14.r),
                //                   ),
                //                   const TextSpan(
                //                     text: ' " Please try a different search term',
                //                   ),
                //                 ],
                //               ),
                //             ),
                //           )
                //         ],
                //       )
                //     :

                //      ListView.separated(
                //         shrinkWrap: true,
                //         itemCount: filteredSuggestions.length,
                //         separatorBuilder: (_, __) => const Divider(
                //             height: 1, color: Color.fromRGBO(177, 177, 177, 0.4)),
                //         itemBuilder: (_, index) =>
                //             _buildSuggestionTile(filteredSuggestions[index]),
                //       ),
                ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      // backgroundColor: const Color.fromRGBO(244, 247, 249, 1),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                isSearchActive
                    ? const SizedBox()
                    : Padding(
                        padding: EdgeInsets.all(10.r),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.arrow_back, size: 24.w),
                              onPressed: () {
                                if (isSearchActive) {
                                  setState(() {
                                    isSearchActive = false;
                                    _searchController.clear();
                                  });
                                } else {
                                  Navigator.pop(context);
                                }
                              },
                            ),
                            Expanded(child: _buildSearchBar()),
                          ],
                        ),
                      ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.r),
                  child: Text('Discover from our wide range of categories',
                      style: TextStyle(
                          fontSize: 22.sp, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(
                  height: 10,
                ),
                Expanded(
                    child: ListView.builder(
                  itemCount: categoryMap.length,
                  itemBuilder: (context, index) {
                    var categoryName = categoryMap.keys.elementAt(index);
                    var categoryProducts = categoryMap[categoryName]!;
                    return Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 6.h),
                        child: ListTile(
                          leading: Semantics(
                            enabled: true,
                            identifier: 'img_prod',
                            child: CircleAvatar(
                              radius: 25.r,
                              backgroundImage: NetworkImage(
                                  categoryProducts.first.imageName),
                            ),
                          ),
                          title: Semantics(
                            enabled: true,
                            child: Text(
                              categoryName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          subtitle: Semantics(
                            enabled: true,
                            child: Text(
                              "${categoryProducts.length} ${categoryProducts.length == 1 ? 'product' : 'products'}",
                            ),
                          ),
                          trailing: Semantics(
                            button: true,
                            identifier: 'btn_arrow_forward_ios',
                            enabled: true,
                            onTap: () => FocusScope.of(context)
                                .requestFocus(FocusNode()),
                            child: const SizedBox(
                              height: 24,
                              width: 24,
                              child: Icon(
                                Icons.arrow_forward_ios,
                                color: Color.fromRGBO(16, 98, 151, 1),
                                size: 20,
                              ),
                            ),
                          ),
                          onTap: () => Get.to(() => CategoryProductsPage(
                                // products: categoryProducts,
                                categoryName: getFeaturedCategoryName(
                                    categoryProducts.first.breadCrumb),
                              )),
                        ));
                  },
                )),
              ],
            ),
            _buildSearchOverlay(),
          ],
        ),
      ),
    );
  }
}
