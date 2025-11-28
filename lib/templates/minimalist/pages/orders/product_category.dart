import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/minimalist/pages/background_screen.dart';
import 'package:new_big_boss/templates/minimalist/widgets/mini_widgets.dart';
import 'package:new_big_boss/utils/mini_func.dart';

import '../../../../controller/product_controller.dart';
import '../../../../models/product_preview_model.dart';
import '../../../../models/debouncer_class.dart';
import '../../../../models/product_response_model.dart';
import '../home/category_products.dart';
import '../product_details/product_details_page.dart';

class ProductCategoriesScreen extends StatefulWidget {
  const ProductCategoriesScreen({super.key});

  @override
  _ProductCategoriesScreenState createState() =>
      _ProductCategoriesScreenState();
}

class _ProductCategoriesScreenState extends State<ProductCategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ProductController productController = Get.put(ProductController());
  final ScrollController _scrollController = ScrollController();

  ProductResponseModel searchedProducts =
      ProductResponseModel(products: [], totalCount: 0);
  final _debouncer = DebouncerService(delay: const Duration(milliseconds: 800));
  int pageNo = 1;
  bool hasMore = false;
  bool isLoading = true;
  bool isSearchActive = false;

  var categoryMap = <String, List<ProductPreviewModel>>{};
  Map<String, int> realCounts = {};

  @override
  void initState() {
    super.initState();
    _initializeCategories();
    _setupScrollListener();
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

  void _initializeCategories() {
    for (var product in productController.getProductList) {
      categoryMap.putIfAbsent(product.categoryName, () => []).add(product);
    }
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent &&
          hasMore &&
          isSearchActive) {
        pageNo = pageNo + 1;
        _performSearch(clearResults: false);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _performSearch({required bool clearResults}) async {
    final searchText = _searchController.text.trim();

    if (searchText.length < 3) {
      setState(() {
        isSearchActive = false;
        searchedProducts = ProductResponseModel(products: [], totalCount: 0);
      });
      return;
    }

    _debouncer.run((currentText) async {
      final trimmed = currentText.trim();

      if (trimmed.isEmpty || trimmed.length < 3) {
        setState(() {
          isSearchActive = false;
          searchedProducts = ProductResponseModel(products: [], totalCount: 0);
        });
        return;
      }

      if (clearResults) {
        pageNo = 1;
        searchedProducts = ProductResponseModel(products: [], totalCount: 0);
      }

      setState(() {
        isLoading = true;
        isSearchActive = true;
      });

      try {
        final result = await productController.getPaginatedSearchProduct(
            pageNo: pageNo, searchText: trimmed);

        if (result != null) {
          setState(() {
            if (clearResults) {
              searchedProducts = result;
            } else {
              searchedProducts.products.addAll(result.products);
              searchedProducts.totalCount = result.totalCount;
            }
            hasMore =
                searchedProducts.products.length < searchedProducts.totalCount;
          });
        }
      } catch (e) {
        // Handle error appropriately
        print('Search error: $e');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }, searchText);
  }

  void _onSearchChanged() {
    _performSearch(clearResults: true);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      isSearchActive = false;
      searchedProducts = ProductResponseModel(products: [], totalCount: 0);
      pageNo = 1;
      hasMore = false;
      isLoading = false;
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
                onChanged: (_) => _onSearchChanged(),
                onTap: () {
                  if (_searchController.text.isNotEmpty) {
                    setState(() {
                      isSearchActive = true;
                    });
                  }
                },
                cursorColor: ColorConstants.primaryTextColor,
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
              onPressed: _clearSearch,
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
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 40.w,
                  height: 50.h,
                  color: Colors.grey[300],
                  child:
                      Icon(Icons.image_not_supported, color: Colors.grey[600]),
                ),
              ),
            ),
          ),
          title: Text(product.productName,
              style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: ColorConstants.bigTextColor)),
          subtitle: Text(product.brand,
              style: TextStyle(
                  fontSize: 12.sp,
                  color: ColorConstants.bigTextColor.withOpacity(0.56))),
          onTap: () {
            Get.to(() => ProductDetailsPage(proPreview: product));
            _clearSearch();
          },
        ),
      ),
    );
  }

  // Widget _buildSearchResults() {
  //   final searchText = _searchController.text.trim();
  //   if (!isSearchActive || searchText.length < 3) {
  //     return const SizedBox.shrink();
  //   }

  //   return Positioned(
  //     top: 60.h,
  //     left: 0.w,
  //     right: 0.w,
  //     bottom: 0.w,
  //     child: Material(
  //       color: const Color.fromRGBO(0, 0, 0, 0.5),
  //       elevation: 4,
  //       child: Column(
  //         children: [
  //           Expanded(
  //             child: Container(
  //               decoration: BoxDecoration(
  //                   borderRadius: const BorderRadius.only(
  //                       bottomLeft: Radius.circular(8),
  //                       bottomRight: Radius.circular(8)),
  //                   color: ColorConstants.scaffoldBgColor
  //                   // color: Color.fromRGBO(244, 247, 249, 1),
  //                   ),
  //               child: Column(
  //                 children: [
  //                   if (isLoading && searchedProducts.products.isEmpty)
  //                     customLoading(),
  //                   if (!isLoading &&
  //                       _searchController.text.trim().length >= 3 &&
  //                       searchedProducts.products.isEmpty)
  //                     Container(
  //                       margin: EdgeInsets.all(24.r),
  //                       width: double.infinity,
  //                       child: Text.rich(
  //                         TextSpan(
  //                           text: 'No result found for " ',
  //                           children: [
  //                             TextSpan(
  //                               text: _searchController.text,
  //                               style: TextStyle(
  //                                   color: ColorConstants.bigTextColor,
  //                                   // color: const Color.fromRGBO(29, 27, 32, 1),
  //                                   fontWeight: FontWeight.bold,
  //                                   fontSize: 14.r),
  //                             ),
  //                             const TextSpan(
  //                               text: ' " Please try a different search term',
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ),
  //                   if (searchedProducts.products.isNotEmpty)
  //                     Expanded(
  //                       child: ListView.separated(
  //                         controller: _scrollController,
  //                         itemCount: searchedProducts.products.length +
  //                             (hasMore ? 1 : 0),
  //                         separatorBuilder: (_, __) => Divider(
  //                           height: 1,
  //                           color: ColorConstants.bigTextColor,
  //                           // color: Color.fromRGBO(177, 177, 177, 0.4)
  //                         ),
  //                         itemBuilder: (_, index) {
  //                           if (index == searchedProducts.products.length) {
  //                             return customLoading();
  //                           }
  //                           return _buildSuggestionTile(
  //                               searchedProducts.products[index]);
  //                         },
  //                       ),
  //                     ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSearchResults() {
    final searchText = _searchController.text.trim();
    // Don't show search results if search is not active OR search text is empty
    if (!isSearchActive || searchText.length < 3) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 60.h,
      left: 0.w,
      right: 0.w,
      bottom: 0.w,
      child: Material(
        color: const Color.fromRGBO(0, 0, 0, 0.5),
        elevation: 4,
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(8),
                        bottomRight: Radius.circular(8)),
                    color: ColorConstants.scaffoldBgColor
                    // color: Color.fromRGBO(244, 247, 249, 1),
                    ),
                child: Column(
                  children: [
                    if (isLoading && searchedProducts.products.isEmpty)
                      customLoading(),
                    // _buildLoadingIndicator(),
                    if (!isLoading &&
                        _searchController.text.trim().length >= 3 &&
                        searchedProducts.products.isEmpty)
                      Container(
                          margin: EdgeInsets.all(24.r),
                          width: double.infinity,
                          child: Text.rich(
                            TextSpan(
                              text: 'No result found for " ',
                              style:
                                  TextStyle(color: ColorConstants.bigTextColor),
                              children: [
                                TextSpan(
                                  text: _searchController.text,
                                  style: TextStyle(
                                      color: ColorConstants.primaryColor,
                                      // color: const Color.fromRGBO(29, 27, 32, 1),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.r),
                                ),
                                TextSpan(
                                    text:
                                        ' " Please try a different search term',
                                    style: TextStyle(
                                        color: ColorConstants.bigTextColor)),
                              ],
                            ),
                          )),
                    if (searchedProducts.products.isNotEmpty)
                      Expanded(
                        child: ListView.separated(
                          controller: _scrollController,
                          itemCount: searchedProducts.products.length +
                              (hasMore ? 1 : 0),
                          separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              color: Color.fromRGBO(177, 177, 177, 0.4)),
                          itemBuilder: (_, index) {
                            if (index == searchedProducts.products.length) {
                              return customLoading();
                              // _buildLoadingIndicator();
                            }
                            return _buildSuggestionTile(
                                searchedProducts.products[index]);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList() {
    return isLoading
        ? Center(child: customLoading())
        : ListView.builder(
            itemCount: categoryMap.length,
            itemBuilder: (context, index) {
              var categoryName = categoryMap.keys.elementAt(index);
              var categoryProducts = categoryMap[categoryName]!;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                child: ListTile(
                  leading: Semantics(
                    enabled: true,
                    identifier: 'img_prod',
                    child: CircleAvatar(
                      radius: 25.r,
                      backgroundImage:
                          NetworkImage(categoryProducts.first.imageName),
                      onBackgroundImageError: (exception, stackTrace) {},
                      backgroundColor: Colors.grey[300],
                    ),
                  ),
                  title: Semantics(
                    enabled: true,
                    child: Text(
                      categoryName,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ColorConstants.bigTextColor),
                    ),
                  ),
                  subtitle: Semantics(
                    enabled: true,
                    child: Text(
                      // "${categoryProducts.length} ${categoryProducts.length == 1 ? 'product' : 'products'}",
                      "${realCounts[categoryName] ?? categoryProducts.length} ${(realCounts[categoryName] ?? categoryProducts.length) == 1 ? 'product' : 'products'}",
                      style: TextStyle(color: ColorConstants.bigTextColor),
                    ),
                  ),
                  trailing: Semantics(
                    button: true,
                    identifier: 'btn_arrow_forward_ios',
                    enabled: true,
                    onTap: () =>
                        FocusScope.of(context).requestFocus(FocusNode()),
                    child: SizedBox(
                      height: 24,
                      width: 24,
                      child: Icon(
                        Icons.arrow_forward_ios,
                        color: ColorConstants.primaryColor,
                        size: 20,
                      ),
                    ),
                  ),
                  onTap: () => Get.to(() => CategoryProductsPage(
                      // products: categoryProducts,
                      categoryName: getFeaturedCategoryName(
                          categoryProducts.first.breadCrumb))),
                ),
              );
            },
          );
  }

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(10.r),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back,
                              color: ColorConstants.bigTextColor, size: 24.w),
                          onPressed: () {
                            if (isSearchActive) {
                              _clearSearch();
                            } else {
                              Navigator.pop(context);
                            }
                          },
                        ),
                        Expanded(child: _buildSearchBar()),
                      ],
                    ),
                  ),
                  if (!isSearchActive) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.r),
                      child: Text('Discover from our wide range of categories',
                          style: TextStyle(
                              color: ColorConstants.bigTextColor,
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 10),
                    Expanded(child: _buildCategoryList()),
                  ],
                ],
              ),
              _buildSearchResults(),
            ],
          ),
        ),
      ),
    );
  }
}
