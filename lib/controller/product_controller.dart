// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The ProductController handles product data, filter products by category or search, and shows banners for new arrivals or discounts.
// It organizes products into categories and updates the list as needed.

// Modifications:

import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/models/category_model.dart';
import 'package:new_big_boss/models/parent_category_model.dart';
import 'package:new_big_boss/models/product_response_model.dart';
import '../constants/num_constants.dart';
import '../constants/string_constants.dart';
import '../templates/gold/widgets/custom_snackbar.dart';
import '../utils/custom_logger.dart';
import '../data/repositories/product_repo.dart';
import '../utils/mini_func.dart';
import '../models/banner_model.dart';
import '../models/featured_categories_model.dart';
import '../models/product_preview_model.dart';

class ProductController extends GetxController implements GetxService {
  final ProductRepository _productRepo = ProductRepository();

  List<BannerClickModel> bannerUrls = [];

  final RxList<FeaturedCategoriesModel> featuredCategoriesList =
      <FeaturedCategoriesModel>[].obs;
  List<FeaturedCategoriesModel> get getFeaturedCategoriesList =>
      featuredCategoriesList;

  final RxList<FeaturedCategoriesModel> filteredFeaturedCategoriesList =
      <FeaturedCategoriesModel>[].obs;
  List<FeaturedCategoriesModel> get getFilteredFeaturedCategoriesList =>
      filteredFeaturedCategoriesList;
  final RxList<ParentCategoryModel> _parentCategories =
      <ParentCategoryModel>[].obs;
  List<ParentCategoryModel> get getParentCategories => _parentCategories;

  final RxList<ParentCategoryModel> _activeParentCategories =
      <ParentCategoryModel>[].obs;
  List<ParentCategoryModel> get getActiveParentCategories =>
      _activeParentCategories;

  final Rx<ParentCategoryModel?> _selectedParentCategorys =
      Rx<ParentCategoryModel?>(null);
  ParentCategoryModel? get selectedParentCategorys =>
      _selectedParentCategorys.value;
  // Add this getter to expose the reactive object for UI
  Rx<ParentCategoryModel?> get selectedParentCategorysRx =>
      _selectedParentCategorys;

  // final RxBool _isLoading = false.obs;
  // bool get isLoading => _isLoading.value;

  final RxList<ProductPreviewModel> featuredCategoriesWithProductList =
      <ProductPreviewModel>[].obs;
  final RxList<ProductPreviewModel> filteredFeaturedCategoriesWithProductsList =
      <ProductPreviewModel>[].obs;

  final RxList<CategoryModel> _mainCategories = <CategoryModel>[].obs;
  RxList<CategoryModel> get getMainCategories => _mainCategories;

  final RxList<ProductPreviewModel> _productList = <ProductPreviewModel>[].obs;
  List<ProductPreviewModel> get getProductList => _productList;

  final RxList<ProductPreviewModel> _filterProductList =
      <ProductPreviewModel>[].obs;
  List<ProductPreviewModel> get getFilterProductList => _filterProductList;
  set setFilterProductList(int catType) => _filterProductList.value =
      _productList.where((pro) => pro.category == catType).toList();

  final RxList<ProductPreviewModel> _searchProductList =
      <ProductPreviewModel>[].obs;

  final RxList<ProductPreviewModel> _categoryProductList =
      <ProductPreviewModel>[].obs;
  List<ProductPreviewModel> get getCategoryProductList => _categoryProductList;

  final RxInt categoryPageNo = 1.obs;
  final RxBool _hasMoreCategoryProducts = false.obs;
  bool get hasMoreCategoryProducts => _hasMoreCategoryProducts.value;

  final RxInt bannerProPageNo = 1.obs;
  final RxBool _hasMoreBannerProducts = false.obs;
  bool get hasMoreBannerProducts => _hasMoreBannerProducts.value;

  final RxList<ProductPreviewModel> _bannerProductList =
      <ProductPreviewModel>[].obs;
  List<ProductPreviewModel> get getBannerProductList => _bannerProductList;

  List<ProductPreviewModel> get getSearchProductList => _searchProductList;
  set setSearchProductList(String val) =>
      _searchProductList.value = _productList
          .where((pro) =>
              (pro.productName.toLowerCase().contains(val.toLowerCase()) ||
                  pro.brand.toLowerCase().contains(val.toLowerCase())))
          .toList();
  set setSearchList(List<ProductPreviewModel> pro) =>
      _searchProductList.value = pro;

  final RxInt _selectedParentCategory = 0.obs;
  int get selectedParentCategory => _selectedParentCategory.value;

  set setSelectedParentCategory(int val) {
    _selectedParentCategory.value = val;
    filteredFeaturedCategoriesList.value = val == 0
        ? featuredCategoriesList
        : featuredCategoriesList.where((cat) => cat.parentId == val).toList();
  }

  final RxInt _filterCategory = (-1).obs;
  int get getFilterCategory => _filterCategory.value;
  set setFilterCategory(int val) {
    _filterCategory.value = val;
    if (val < 0) {
      _filterProductList.value = _productList;
      return;
    }
    _filterProductList.value =
        _productList.where((pro) => pro.category == val).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _initData();
  }

  Future<void> _initData() async {
    await mainCategoriesList();
    await fetchParentCategories();
    await featuredCategoriesGetList();
    // await featuredCategoriesGetListWithProduts();
    // Force the filter after everything is loaded
    if (_selectedParentCategorys.value != null) {
      setSelectedParentCategorys(_selectedParentCategorys.value!);
    }
  }

  void resetCategoryProductInfo() {
    _categoryProductList.value = [];
    _hasMoreCategoryProducts.value = true;
    categoryPageNo.value = 1;
  }

  void resetBannerProductInfo() {
    _bannerProductList.value = [];
    _hasMoreBannerProducts.value = true;
    bannerProPageNo.value = 1;
  }

  Future<void> featuredCategoriesGetListWithProduts() async {
    final snapShot = await _productRepo.getFeaturedCategoriesWithProducts();

    if (snapShot.statusCode == 200) {
      _productList.value = (snapShot.data as List)
          .map(
              (e) => ProductPreviewModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      // List<ProductPreviewModel> catListInfo = [];
      // for (var cat in catList) {
      //   final proItem = getProductList.firstWhereOrNull((p) => p.category == cat.category);
      //   if (proItem != null) {
      //     catListInfo.add(cat);
      //   }
      // }

      // featuredCategoriesWithProductList.value = catListInfo;

      // // CHANGED: Apply filter based on selected parent category
      // if (_selectedParentCategorys.value != null) {
      //   final selectedId = _selectedParentCategorys.value!.parentCatID;
      //   if (selectedId == 0) {
      //     filteredFeaturedCategoriesWithProductsList.value = catListInfo;
      //   } else {
      //     filteredFeaturedCategoriesWithProductsList.value = catListInfo
      //         .where((cat) => cat.productID == selectedId)
      //         .toList();
      //   }
      // } else {
      //   filteredFeaturedCategoriesWithProductsList.value = catListInfo;
      // }

      CustomLogger.info(
          "featuredCategoriesGetList ${featuredCategoriesList.length}");
    }
  }

  Future<void> mainCategoriesList() async {
    try {
      final response = await _productRepo.getCategoriesById(categoryId: 0);
      if (response.statusCode == 200) {
        final mainCats = (response.data as List)
            .map((v) => CategoryModel.fromJson(v))
            .toList();
        _mainCategories.value = mainCats;
        CustomLogger.debug('MainCategoriesGetList ${_mainCategories.length}');
      }
    } catch (e) {
      print('Error fetching main categories');
      rethrow;
    }
  }

  ProductPreviewModel? getProductPreviewById(int productId) {
    return _productList
        .firstWhereOrNull((product) => product.productID == productId);
  }

  Future<ProductResponseModel?> getPaginatedSearchProduct(
      {required int pageNo, required String searchText}) async {
    ProductResponseModel? searchedTeams;
    final response = await _productRepo.getPaginatedSearchProduct(
      searchText: searchText,
      pageNo: pageNo,
    );
    searchedTeams =
        ProductResponseModel.fromJson(response.data as Map<String, dynamic>);

    return searchedTeams;
  }

  Future<FeaturedCategoriesModel?> featuredCategoriesGetList() async {
    try {
      final snapShot = await _productRepo.getFeaturedCategories();
      if (snapShot.statusCode == 200) {
        final catList = (snapShot.data as List)
            .map((e) =>
                FeaturedCategoriesModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        List<FeaturedCategoriesModel> catListInfo = [];
        for (var cat in catList) {
          final proItem = getProductList
              .firstWhereOrNull((p) => p.category == cat.categoryId);
          if (proItem != null) {
            catListInfo.add(cat);
          }
        }

        featuredCategoriesList.value = catListInfo;

        // CHANGED: Apply filter based on selected parent category
        if (_selectedParentCategorys.value != null) {
          final selectedId = _selectedParentCategorys.value!.parentCatID;
          if (selectedId == 0) {
            filteredFeaturedCategoriesList.value = catListInfo;
          } else {
            filteredFeaturedCategoriesList.value =
                catListInfo.where((cat) => cat.parentId == selectedId).toList();
          }
        } else {
          filteredFeaturedCategoriesList.value = catListInfo;
        }

        CustomLogger.info(
            "featuredCategoriesGetList ${featuredCategoriesList.length}");
      }
    } catch (e) {
      print('Error fetching featured categories');
      rethrow;
    }
    return null;
  }

  Future<void> fetchParentCategories({Function? onError}) async {
    try {
      final response = await _productRepo.getParentCategory();
      if (response.statusCode == 200) {
        final parentCatList = (response.data as List)
            .map((e) =>
                ParentCategoryModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        _parentCategories.value = parentCatList;
        _activeParentCategories.value =
            parentCatList.where((category) => category.isActive).toList();

        final allCategory = ParentCategoryModel(
          userID: NumConstants.vendorID,
          parentCatID: 0,
          categoryName: "All",
          isActive: true,
          isDefault: false,
        );

        if (_selectedParentCategorys.value == null) {
          _selectedParentCategorys.value = allCategory;
        }

        // ✅ Always refresh filtered list
        if (featuredCategoriesList.isNotEmpty) {
          await featuredCategoriesGetList();
        }

        update(); // ✅ Force UI rebuild
      } else {
        if (response.message != StringConstants.noContent && onError != null) {
          onError(response.message);
          CustomLogger.error(
              '------------------ from product controller fetchParentCategories StringConstants.noContent ${response.message}---------------------');
        }
      }
    } catch (e) {
      CustomLogger.error('Exception in fetchParentCategories: $e');
      if (onError != null) onError(e.toString());
      CustomLogger.error(
          '------------------ from product controller fetchParentCategories ${e.toString()}---------------------');
    }
  }

  Future<void> getFeaturedPaginatedProducts(
      {required String breadcrumb, int productCount = 6}) async {
    try {
      final response = await _productRepo.getProductListByCategory(
          breadcrumb: breadcrumb,
          pageNo: categoryPageNo.value,
          productCount: productCount);
      if (response.statusCode == 200 ||
          response.statusCode == 400 &&
              response.message == StringConstants.noContent) {
        final data = (response.data == null ||
                response.data == StringConstants.noContent)
            ? <ProductPreviewModel>[]
            : (response.data as List)
                .map((e) =>
                    ProductPreviewModel.fromJson(Map<String, dynamic>.from(e)))
                .toList();
        if (data.length < productCount) {
          _hasMoreCategoryProducts.value = false;
        }
        _categoryProductList.value = [..._categoryProductList, ...data];
      }
      update(["category-products"]);
    } catch (e) {
      CustomLogger.debug(">>>> Exception in getFeaturedPaginatedProducts <<<<");
      CustomLogger.error(e);
    }
  }

  Future<void> getPaginatedBannerProducts(
      {required BannerTypes bannerType, int productCount = 6}) async {
    try {
      final response = await _productRepo.getBannerProductList(
          pageNo: bannerProPageNo.value,
          bannerType: bannerType,
          productCount: productCount);
      if (response.statusCode == 200 ||
          response.statusCode == 400 &&
              response.message == StringConstants.noContent) {
        final data = (response.data == null ||
                response.data == StringConstants.noContent)
            ? <ProductPreviewModel>[]
            : (response.data as List)
                .map((e) =>
                    ProductPreviewModel.fromJson(Map<String, dynamic>.from(e)))
                .toList();
        if (data.length < productCount) {
          _hasMoreBannerProducts.value = false;
        }
        _bannerProductList.value = [..._bannerProductList, ...data];
      }
      update(["banner-products"]);
    } catch (e) {
      CustomLogger.debug(">>>> Exception in getFeaturedPaginatedProducts <<<<");
      CustomLogger.error(e);
    }
  }

  void setSelectedParentCategorys(ParentCategoryModel category) {
    CustomLogger.debug(
        'Setting selected parent category: ${category.categoryName} with ID: ${category.parentCatID}');

    _selectedParentCategorys.value = category;

    if (category.parentCatID == 0) {
      filteredFeaturedCategoriesList.value = featuredCategoriesList;
    } else {
      filteredFeaturedCategoriesList.value = featuredCategoriesList
          .where((cat) => cat.parentId == category.parentCatID)
          .toList();
    }

    CustomLogger.debug(
        'Selected parent category set to: ${_selectedParentCategorys.value?.categoryName}');
    CustomLogger.debug(
        'Filtered featured categories: ${filteredFeaturedCategoriesList.length}');

    filteredFeaturedCategoriesList.refresh();
    _selectedParentCategorys.refresh();
  }

  void setSelectedParentCategoryById(int parentCatID) {
    final category = _activeParentCategories.firstWhereOrNull(
      (cat) => cat.parentCatID == parentCatID,
    );
    if (category != null) {
      setSelectedParentCategorys(category);
    }
  }

  ParentCategoryModel? getParentCategoryById(int parentCatID) {
    return _parentCategories.firstWhereOrNull(
      (category) => category.parentCatID == parentCatID,
    );
  }

  void refreshParentCategories({Function? onError}) {
    fetchParentCategories(onError: onError);
  }

  Future<void> getBannersList() async {
    try {
      if (bannerUrls.isNotEmpty) {
        return;
      }
      final isNewArrivalsAvail =
          _productList.firstWhereOrNull((element) => element.isNew == true);
      final isDiscountsAvail =
          _productList.firstWhereOrNull((element) => element.discountValue > 0);
      final getAllBanners = await _productRepo.getAllBanners();
      if (getAllBanners.statusCode == 200) {
        final bannersList = (getAllBanners.data as List)
            .map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        CustomLogger.info("Banners init");
        CustomLogger.debug(bannersList.length);
        for (var ban in bannersList) {
          final todayDate = DateTime.now();
          final now = DateTime(todayDate.year, todayDate.month, todayDate.day)
              .millisecondsSinceEpoch;
          final today = DateTime.parse(ban.startDate).millisecondsSinceEpoch;
          final end = DateTime.parse(ban.endDate).millisecondsSinceEpoch;

          if (now >= today && now <= end) {
            CustomLogger.info("banner count");
            if ((ban.bannerType == NumConstants.arrivalLookupId &&
                    isNewArrivalsAvail != null) ||
                (ban.bannerType == NumConstants.discountLookupId &&
                    isDiscountsAvail != null)) {
              if (bannerUrls.length < 4) {
                bannerUrls.add(BannerClickModel(
                    imageName: ban.imageName,
                    bannerType: ban.bannerType == NumConstants.discountLookupId
                        ? ClickType.sale
                        : ClickType.newArrival));
              }
            }
          }
        }
        if (bannerUrls.length < 4) {
          await getAzureImages();
        }
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> getProductsPreview(
      {required Function onError, bool isReftech = false}) async {
    try {
      final response = await _productRepo.getPreviewProducts();

      // if (response.statusCode == 200) {
      //   // Always update product list
      //   _productList.value = (response.data as List)
      //       .map((e) =>
      //           ProductPreviewModel.fromJson(Map<String, dynamic>.from(e)))
      //       .toList();
      //   _filterProductList.value = [..._productList];
      //   CustomLogger.error(
      //       '-------------------------response ${response.data}---------------------');

      //   // ✅ Always reload these, even if not refetching products
      //   await mainCategoriesList();
      //   await fetchParentCategories(); // This will update parent cats
      //   await featuredCategoriesGetList();

      //   // Ensure selected category is applied
      //   if (_selectedParentCategorys.value != null) {
      //     setSelectedParentCategorys(_selectedParentCategorys.value!);
      //   }
      // } else {
      //   if (response.message != StringConstants.noContent) {
      //     onError(response.message);
      //     CustomLogger.error(
      //         '------------------ from product controller getProductsPreview StringConstants.noContent ${response.message}---------------------');
      //   }
      // }

      if (response.statusCode == 200) {
        if (response.data is List) {
          _productList.value = (response.data as List)
              .map((e) => ProductPreviewModel.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ))
              .toList();
          _filterProductList.value = [..._productList];
          print(
              "📦 Raw API response: ${response.data.runtimeType} → ${response.data}");
        } else {
          // Log unexpected data shape
          CustomLogger.error("❌ Unexpected response.data: ${response.data}");
          _productList.clear();
          _filterProductList.clear();
        }

        await mainCategoriesList();
        await fetchParentCategories();
        await featuredCategoriesGetList();

        if (_selectedParentCategorys.value != null) {
          setSelectedParentCategorys(_selectedParentCategorys.value!);
        }
      } else if (response.statusCode == 204 ||
          response.name == StringConstants.noContent) {
        print("⚠️ No content: ${response.message}");
      } else {
        final msg = response.message;
        if (msg != StringConstants.noContent) {
          onError(msg);
          CustomLogger.error(
            '------------------ from product controller getProductsPreview error: $msg ---------------------',
          );
        }
      }
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
      CustomLogger.error(
          '------------------ from product controller getProductsPreview ${e.toString()}---------------------');
    }
  }

  void resetController() {
    _productList.clear();
    _filterProductList.clear();
    _searchProductList.clear();
    _categoryProductList.clear();
    _parentCategories.clear();
    _activeParentCategories.clear();
    featuredCategoriesList.clear();
    filteredFeaturedCategoriesList.clear();

    final allCategory = ParentCategoryModel(
      userID: NumConstants.vendorID,
      parentCatID: 0,
      categoryName: "All",
      isActive: true,
      isDefault: false,
    );
    _selectedParentCategorys.value = allCategory;

    bannerUrls.clear();
  }
}
