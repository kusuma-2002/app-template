import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/widgets/bottom_nav.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../home/category_products.dart';

class SearchCategoryPage extends StatefulWidget {
  const SearchCategoryPage({super.key});

  @override
  _SearchCategoryPageState createState() => _SearchCategoryPageState();
}

class _SearchCategoryPageState extends State<SearchCategoryPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool isSearchFocused = false;
  final ProductController productController = Get.put(ProductController());
  bool isSearchActive = false;
  Map<String, List<ProductPreviewModel>> categoryMap = {};
  Map<String, List<ProductPreviewModel>> filteredCategoryMap = {};
  List<String> recentSearches = [];
  final int maxRecentSearches = 3;
  Map<String, int> realCounts = {};
  bool isLoading = true;

  Timer? _debounceTimer;
  static const int _debounceDuration = 500;

  int _currentPage = 1;
  int _itemsPerPage = 10;
  bool _hasMoreData = true;
  bool _isPaginating = false;
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(() {
      setState(() {
        isSearchFocused = _searchFocusNode.hasFocus;
      });
    });

    for (var product in productController.getProductList) {
      categoryMap.putIfAbsent(product.categoryName, () => []).add(product);
    }
    filteredCategoryMap = Map.from(categoryMap);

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
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer?.cancel();
    }

    _debounceTimer = Timer(const Duration(milliseconds: _debounceDuration), () {
      final query = _searchController.text.trim().toLowerCase();
      _filterData(query);
    });
  }

  void _filterData(String query) {
    setState(() {
      isSearchActive = query.isNotEmpty;
      filteredCategoryMap.clear();

      if (isSearchActive) {
        categoryMap.forEach((category, products) {
          if (category.toLowerCase().contains(query)) {
            filteredCategoryMap[category] = List.from(products);
          } else {
            var matchingProducts = products
                .where((product) =>
                    product.productName.toLowerCase().contains(query))
                .toList();
            if (matchingProducts.isNotEmpty) {
              filteredCategoryMap[category] = matchingProducts;
            }
          }
        });
      } else {
        filteredCategoryMap = Map.from(categoryMap);
      }

      _currentPage = 1;
      _hasMoreData = true;
      _isPaginating = false;
    });
  }

  void _handleSearchSubmit(String query) {
    if (query.isNotEmpty) {
      _addToRecentSearches(query);
    }
  }

  void _addToRecentSearches(String searchTerm) {
    if (searchTerm.isEmpty) return;
    setState(() {
      recentSearches.remove(searchTerm);
      recentSearches.insert(0, searchTerm);
      if (recentSearches.length > maxRecentSearches) {
        recentSearches = recentSearches.sublist(0, maxRecentSearches);
      }
    });
  }

  void _onScroll() async {
    if (_isPaginating || !_hasMoreData || isSearchActive) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      setState(() {
        _isPaginating = true;
      });

      await Future.delayed(const Duration(milliseconds: 800));

      setState(() {
        _isPaginating = false;
        _hasMoreData = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildSearchBar() {
    return Container(
      height: 45.h,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsTheme.backgroundBoxColor
            : ColorConstantsdarkTheme.backgroundBoxColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: isSearchFocused
              ? (Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor)
              : (Theme.of(context).brightness == Brightness.dark
                  ? ColorConstantsdarkTheme.subtextColor
                  : ColorConstantsTheme.subtextColor),
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: SvgPicture.asset(
              "lib/assets/icons/modern/search1.svg",
              color: ColorConstantsTheme.subtextColor,
            ),
          ),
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
                      color: ColorConstantsTheme.subtextColor, fontSize: 14.sp),
                  contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                ),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                ),
                onSubmitted: _handleSearchSubmit,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear,
                  color: ColorConstantsTheme.subtextColor, size: 20.w),
              onPressed: () {
                _searchController.clear();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildRecentSearches() {
    if (recentSearches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 12),
        child: Text(
          'No recent searches',
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentSearches.length,
      separatorBuilder: (context, index) => Divider(
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsTheme.greyColor.withOpacity(0.1)
            : ColorConstantsdarkTheme.subtextColor,
      ),
      itemBuilder: (context, index) {
        final item = recentSearches[index];
        return ListTile(
          title: Text(
            item,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
          ),
          trailing: SizedBox(
            width: 16,
            child: Icon(
              Icons.north_west_outlined,
              size: 25,
              color: ColorConstantsTheme.subtextColor,
            ),
          ),
          onTap: () {
            _searchController.text = item;
            _handleSearchSubmit(item);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 15),
                    child: IconButton(
                      icon: Icon(Icons.close, size: 24.w),
                      onPressed: () {
                        if (isSearchActive) {
                          _searchController.clear();
                        } else {
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.w),
                  child: _buildSearchBar(),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 23.r, vertical: 20.r),
                  child: Text(
                    'Discover from our wide range of\ncategories',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                    ),
                  ),
                ),
                Expanded(
                  child: isLoading
                      ? Center(child: customLoading())
                      : ListView(
                          controller: _scrollController,
                          children: [
                            if (filteredCategoryMap.isEmpty)
                              Padding(
                                padding: EdgeInsets.all(20.r),
                                child: Center(
                                  child: Text(
                                    "No matching products or categories found.",
                                    style: TextStyle(
                                      color: Theme.of(context).brightness == Brightness.light ?  ColorConstantsTheme.subtextColor:ColorConstantsdarkTheme.textColor,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...filteredCategoryMap.entries.map((entry) {
                                var categoryName = entry.key;
                                var products = entry.value;

                                return Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10.w, vertical: 6.h),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 25.r,
                                      backgroundImage: NetworkImage(
                                          products.first.imageName),
                                    ),
                                    title: Text(
                                      categoryName,
                                      style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Text(
                                      "${realCounts[categoryName] ?? products.length} ${(realCounts[categoryName] ?? products.length) == 1 ? 'product' : 'products'}",
                                      style: TextStyle(
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsTheme.greyColor
                                            : ColorConstantsdarkTheme.greyColor,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    trailing: SizedBox(
                                      child: SvgPicture.asset(
                                        "lib/assets/icons/modern/arrowlef.svg",
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsTheme.iconColor
                                            : ColorConstantsdarkTheme.textColor,
                                      ),
                                    ),
                                    onTap: () {
                                      _addToRecentSearches(categoryName);
                                      Get.to(() => CategoryProductsPage(
                                            // products: products,
                                            categoryName:
                                                getFeaturedCategoryName(
                                                    products.first.breadCrumb),
                                          ));
                                    },
                                  ),
                                );
                              }).toList(),

                            // 🔹 Loading Indicator (shown during pagination)
                            if (_isPaginating)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 10.h),
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                          ],
                        ),
                ),
                if (!isSearchActive)
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.subtextColor
                                      .withOpacity(0.2)
                                  : ColorConstantsdarkTheme.textColor
                                      .withOpacity(0.1),
                          blurRadius: 1,
                          spreadRadius: 0.2.r,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 12, right: 180),
                          child: Text(
                            'Your recent searches',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.textColor,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20, right: 20),
                          child: Divider(
                            color: Theme.of(context).brightness ==
                                    Brightness.light
                                ? ColorConstantsTheme.greyColor.withOpacity(0.1)
                                : ColorConstantsdarkTheme.subtextColor,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 10, right: 10),
                          child: _buildRecentSearches(),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      // bottomNavigationBar: BottomNavBar(),
    );
  }
}
