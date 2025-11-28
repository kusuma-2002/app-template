import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/product_response_model.dart';
import 'package:new_big_boss/templates/professional/pages/product_details/product_details_page.dart';
import 'package:new_big_boss/templates/professional/widgets/mini_widget.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/debouncer_class.dart';
import '../../../../../models/product_preview_model.dart';

class SearchCategoryPage extends StatefulWidget {
  const SearchCategoryPage({super.key});

  @override
  _SearchCategoryPageState createState() => _SearchCategoryPageState();
}

class _SearchCategoryPageState extends State<SearchCategoryPage> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  bool isSearchFocused = false;

  final ProductController productController = Get.find<ProductController>();
  late ScrollController scrollController;

  ProductResponseModel searchedProducts =
      ProductResponseModel(products: [], totalCount: 0);
  final _debouncer = DebouncerService(delay: Duration(milliseconds: 800));

  int pageNo = 1;
  bool hasMore = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    // Focus the search field after first layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_searchFocusNode);
    });

    // Pagination: Load more when reaching end of list
   scrollController.addListener(() {
  if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent &&
      hasMore &&
      !isLoading) {
    pageNo++;
    overlayLoading(onSearchChanged(doClear: false));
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
      }

      setState(() {
        isLoading = true;
      });

      final result = await productController.getPaginatedSearchProduct(
        pageNo: pageNo,
        searchText: trimmed,
      );

      if (result != null) {
        searchedProducts.products.addAll(result.products);
        hasMore = result.products.isNotEmpty &&
            searchedProducts.products.length < result.totalCount;
      }

      setState(() {
        isLoading = false;
      });
    }, _searchController.text);
  }

  Widget _buildSearchBar(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    return Container(
      decoration: BoxDecoration(
        color: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      height: 150.r,
      child: Padding(
        padding: EdgeInsets.only(top: 80.r),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Back Button
            IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: ColorConstantsThemeT2.subtextColor,
                size: 24.w,
              ),
              onPressed: () {
                Get.back();
              },
            ),

            // Expanded Search Input
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(
                  // left: 20,
                  right: 20,
                ),
                height: 35.h,
                decoration: BoxDecoration(
                  color: isLight
                      ? ColorConstantsThemeT2.backgroundBoxColor
                      : ColorConstantsdarkThemeT2.backgroundBoxColor,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isSearchFocused
                        ? (isLight
                            ? ColorConstantsThemeT2.primaryColor
                            : ColorConstantsdarkThemeT2.primaryColor)
                        : (isLight
                            ? ColorConstantsThemeT2.subtextColor
                            : ColorConstantsdarkThemeT2.subtextColor),
                  ),
                ),
                child: Row(
                  children: [
                    // Search Icon (SVG)
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: SvgPicture.asset(
                        "lib/assets/icons/modern/search1.svg",
                        color: ColorConstantsThemeT2.subtextColor,
                      ),
                    ),

                    // Text Field
                    Expanded(
                      child: Semantics(
                        identifier: 'input_search_for_your_products',
                        child: TextField(
                          focusNode: _searchFocusNode,
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search',
                            border: InputBorder.none,
                            hintStyle: TextStyle(
                              color: isLight
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsdarkThemeT2.subtextColor,
                              fontSize: 14.sp,
                            ),
                            contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                          ),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: isLight
                                ? ColorConstantsThemeT2.textColor
                                : ColorConstantsdarkThemeT2.textColor,
                          ),
                          onChanged: (value) {
                            // Trigger debounced search only if valid
                            overlayLoading(onSearchChanged(doClear: true));
                          },
                          onTap: () {
                            setState(() {
                              isSearchFocused = true;
                            });
                          },
                          onEditingComplete: () {
                            setState(() {
                              isSearchFocused = false;
                            });
                          },
                        ),
                      ),
                    ),

                    // Clear Button
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: ColorConstantsThemeT2.subtextColor,
                          size: 20.w,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          productController.setSearchProductList = '';
                          setState(() {
                            searchedProducts = ProductResponseModel(
                                products: [], totalCount: 0);
                            pageNo = 1;
                            hasMore = false;
                          });
                        },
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

  Widget _buildProductCard(BuildContext context, ProductPreviewModel product) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0),
      child: GestureDetector(
        onTap: () {
          Get.to(() => ProductDetailsPage(proPreview: product));
        },
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.backgroundBoxColor
                : ColorConstantsdarkThemeT2.backgroundBoxColor,
            borderRadius: BorderRadius.circular(10.r),
          ),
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
    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          // margin: EdgeInsets.only(top: 50.h),
          padding: EdgeInsets.only(bottom: 8.h),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.backgroundBoxColor
                : ColorConstantsdarkThemeT2.backgroundBoxColor,
            borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16.r), top: Radius.circular(16.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBar(context),
              if (showNoResults)
                Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
                  child: Center(
                    child: Text(
                      'No results found',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ),
                ),
              if (isSearching && searchedProducts.products.isNotEmpty)
                Flexible(
                  child: ListView.builder(
                    controller: scrollController,
                    shrinkWrap: true,
                    itemCount:
                        searchedProducts.products.length + (hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                     if (index == searchedProducts.products.length) {
                        if (hasMore) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: customLoading(),
                          );
                        } else {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: Center(
                              child: Text(
                                'No more results',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                            ),
                          );
                        }
                      }


                      return _buildProductCard(
                          context, searchedProducts.products[index]);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
