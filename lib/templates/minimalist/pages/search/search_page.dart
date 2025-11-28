/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The `SearchPage` allows users to search for products by name or brand.
/// It provides a search bar where users can type their query, and displays matching products with their name, brand, image, and discounted price in a list.
/// Tapping on a product redirects to the `ProductDetailsPage`, and if no results are found, a message is displayed indicating no matches were found.

///
/// Modifications:
///
///
///
///
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/debouncer_class.dart';
import 'package:new_big_boss/models/product_response_model.dart';
import '../../../../controller/product_controller.dart';
import '../../../../models/product_preview_model.dart';
import 'dart:async';
import '../../widgets/mini_widgets.dart';

hideKeyboard() {
  // FocusScope.of(context).requestFocus(FocusNode());
  FocusManager.instance.primaryFocus?.unfocus();
}

class ProductSeachWithPaginationWidget extends StatefulWidget {
  final Function() onPressBack;
  const ProductSeachWithPaginationWidget(
      {super.key, required this.onPressBack});

  @override
  _ProductSeachWithPaginationWidgetState createState() =>
      _ProductSeachWithPaginationWidgetState();
}

class _ProductSeachWithPaginationWidgetState
    extends State<ProductSeachWithPaginationWidget> {
  ProductController controller = Get.find();
  late final TextEditingController textController;
  ProductResponseModel searchedProducts =
      ProductResponseModel(products: [], totalCount: 0);
  late ScrollController scrollController;
  late final FocusNode _searchFocusNode;
  bool isSearchFocused = false;
  int pageNo = 1;
  bool hasMore = false;
  final _debouncer = DebouncerService(delay: const Duration(milliseconds: 800));
  bool isLoading = false;
  Future<void> onSearchChanged({required bool doClear}) async {
    if (textController.text.length < 3) {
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

      final result = await controller.getPaginatedSearchProduct(
        pageNo: pageNo,
        searchText: trimmed,
      );

      if (result != null) {
        searchedProducts.products.addAll(result.products);
        hasMore =
            searchedProducts.products.length != searchedProducts.totalCount;
      }

      setState(() {
        isLoading = false;
      });
    }, textController.text);
  }

  @override
  void initState() {
    scrollController = ScrollController();
    textController = TextEditingController();
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent &&
          hasMore) {
        pageNo = pageNo + 1;
        overlayLoading(onSearchChanged(doClear: false));
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    _searchFocusNode = FocusNode();
    textController.dispose();
    scrollController.dispose();
    super.dispose();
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
                focusNode: _searchFocusNode,
                controller: textController,
                onChanged: (v) {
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
          if (textController.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear, color: Colors.grey[400], size: 20.w),
              onPressed: () {
                // textController.clear();
                // setState(() {
                //   // isSearchActive = false;
                //   // filteredSuggestions = [];
                // });
                textController.clear();
                controller.setSearchProductList = '';
                setState(() {
                  searchedProducts =
                      ProductResponseModel(products: [], totalCount: 0);
                  pageNo = 1;
                  hasMore = false;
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
          onTap: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String query = textController.text.trim();
    final bool isSearching = query.length >= 3;

    final bool showNoResults = textController.text.trim().length >= 3 &&
        !isLoading &&
        searchedProducts.products.isEmpty;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color.fromRGBO(244, 247, 249, 1),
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
                        icon: Icon(Icons.arrow_back, size: 24.w),
                        onPressed: () {
                          widget.onPressBack();
                        },
                      ),
                      Expanded(child: _buildSearchBar()),
                    ],
                  ),
                ),
                if (isLoading && isSearching)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    child: customLoading(),
                  ),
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
                if (isSearching &&
                    !isLoading &&
                    searchedProducts.products.isNotEmpty)
                  Flexible(
                    child: ListView.builder(
                      controller: scrollController,
                      shrinkWrap: true,
                      itemCount: searchedProducts.products.length,
                      itemBuilder: (context, index) => _buildSuggestionTile(
                          searchedProducts.products[index]),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
