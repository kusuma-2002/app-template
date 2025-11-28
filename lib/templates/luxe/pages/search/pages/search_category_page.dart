import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/debouncer_class.dart';
import 'package:new_big_boss/models/product_response_model.dart';
import 'package:new_big_boss/templates/luxe/pages/product_details/product_details_page.dart';
import 'package:new_big_boss/templates/luxe/widgets/mini_widget.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';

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
          hasMore &&
          !isLoading) {
        pageNo = pageNo + 1;
        onSearchChanged(doClear: false);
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
      if (mounted) {
        setState(() {
          searchedProducts = ProductResponseModel(products: [], totalCount: 0);
          hasMore = false;
          pageNo = 1;
        });
      }
      return;
    }

    _debouncer.run((currentText) async {
      final trimmed = currentText.trim();
      

      if (trimmed.isEmpty || trimmed.length < 3) {
        if (mounted) {
          setState(() {
            searchedProducts =
                ProductResponseModel(products: [], totalCount: 0);
            hasMore = false;
            pageNo = 1;
          });
        }
        return;
      }
      if (doClear) {
        pageNo = 1;
        searchedProducts = ProductResponseModel(products: [], totalCount: 0);
      }

      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      try {
        final result = await controller.getPaginatedSearchProduct(
          pageNo: pageNo,
          searchText: trimmed,
        );

        if (result != null && mounted) {
          setState(() {
            if (doClear || pageNo == 1) {
              searchedProducts = result;
            } else {
              final updatedProducts =
                  List<ProductPreviewModel>.from(searchedProducts.products);
              updatedProducts.addAll(result.products);
              searchedProducts = ProductResponseModel(
                products: updatedProducts,
                totalCount: result.totalCount,
              );
            }

            hasMore =
                searchedProducts.products.length < searchedProducts.totalCount;
          });
        }
      } catch (e) {
        print('Search error: $e');
        // Handle error gracefully
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }, _searchController.text);
  }

  Widget _buildSearchBar(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Padding(
      padding: EdgeInsets.only(left: 2.w, right: 2.w),
      child: Container(
        height: 37.h,
        decoration: BoxDecoration(
            color: isLight
                ? ColorConstantsThemeT3.backgroundBoxColor
                : ColorConstantsdarkThemeT3.backgroundBoxColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isLight
                  ? ColorConstantsThemeT3.backgroundBoxColor
                  : ColorConstantsdarkThemeT3.textColor,
            )),
        padding: EdgeInsets.symmetric(horizontal: 2.w),
        alignment: Alignment.center,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Icon(
                Icons.search,
                color: ColorConstantsThemeT3.subtextColor.withOpacity(0.5),
                size: 23.r,
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: TextField(
                    focusNode: _searchFocusNode,
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by a product name or brand name',
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                          fontFamily: "Lato",
                          color: isLight
                              ? ColorConstantsThemeT2.subtextColor
                                  .withOpacity(0.8)
                              : ColorConstantsdarkThemeT3.subtextColor,
                          fontSize: 12.r,
                          fontWeight: FontWeight.w400),
                    ),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: "Lato",
                      color: isLight
                          ? ColorConstantsThemeT3.subtextColor
                          : ColorConstantsdarkThemeT3.subtextColor,
                    ),
                    onChanged: (value) => onSearchChanged(doClear: true)),
              ),
            ),
            if (_searchController.text.isNotEmpty)
              IconButton(
                icon: Icon(Icons.clear,
                    color: isLight
                        ? ColorConstantsThemeT3.subtextColor
                        : ColorConstantsdarkThemeT3.subtextColor,
                    size: 20.w),
                onPressed: () {
                  _searchController.clear();
                  controller.setSearchProductList = '';
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ProductPreviewModel product) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
      child: GestureDetector(
        onTap: () {
          Get.to(() => ProductDetailsPage(proPreview: product));
        },
        child: Container(
          decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.backgroundBoxColor
                  : ColorConstantsdarkThemeT3.backgroundBoxColor,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.backgroundBoxColor
                    : ColorConstantsdarkThemeT3.textColor,
              )),
          padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(50.r),
                child: Image.network(
                  product.imageName,
                  width: 40.w,
                  height: 35.h,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 4.h),
                    Text(
                      product.productName,
                      style: TextStyle(
                        fontFamily: "Lato",
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.textColor
                            : ColorConstantsdarkThemeT3.textColor,
                      ),
                    ),
                    Text(
                      product.brand,
                      style: TextStyle(
                        fontFamily: "Lato",
                        fontSize: 11.sp,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.subtextColor
                            : ColorConstantsdarkThemeT3.subtextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18.r,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.subtextColor
                    : ColorConstantsdarkThemeT3.subtextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
Widget build(BuildContext context) {
  final String query = _searchController.text.trim();
  final bool isSearching = query.length >= 3;
  final bool showNoResults = _searchController.text.trim().length >= 3 &&
      !isLoading &&
      searchedProducts.products.isEmpty;

  double containerHeight = 75;

  if (isSearching) {
    containerHeight =
        searchedProducts.products.length * 80 + (isLoading ? 70 : 0) + 80;
    if (showNoResults) containerHeight += 50;
  }

  return Stack(
    children: [
      Container(
        height: containerHeight,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.primaryColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(16.r),
            bottomRight: Radius.circular(16.r),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: _buildSearchBar(context),
            ),
            // Show loading indicator when loading and no products yet
            if (isLoading && isSearching && searchedProducts.products.isEmpty)
              Flexible(
                child: Center(child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.textColor // visible in light
                          : ColorConstantsdarkThemeT3
                              .primaryColor, // visible in dark
                    ),
                  )),

              ),
              
        
            if (showNoResults)
              Flexible(
                child: Center(
                  child: Text(
                    'No results found',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                    ),
                  ),
                ),
              ),
            // Show search results
            if (isSearching && searchedProducts.products.isNotEmpty)
              Flexible(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        shrinkWrap: true,
                        itemCount: searchedProducts.products.length,
                        itemBuilder: (context, index) => _buildProductCard(
                            context, searchedProducts.products[index]),
                      ),
                    ),
                    
                    // if (!hasMore &&
                    //     searchedProducts.products.isNotEmpty &&
                    //     !isLoading)
                    //   Padding(
                    //     padding: EdgeInsets.symmetric(vertical: 8.h),
                    //     child: Text(
                    //       "No more results",
                    //       style: TextStyle(
                    //         fontSize: 12.sp,
                    //         color: Theme.of(context).hintColor,
                    //       ),
                    //     ),
                    //   ),

                  ],
                ),
              )
          ],
        ),
      ),
      // Loading overlay for pagination
      if (isLoading && searchedProducts.products.isNotEmpty)
        Positioned(
          bottom:10,
          left: 0,
          right: 0,
          child: Container(
            height: 50,
          //  color: Colors.black.withOpacity(0.2),
            child: Center(child: customLoading()),
          ),
        ),
    ],
  );
}
}
