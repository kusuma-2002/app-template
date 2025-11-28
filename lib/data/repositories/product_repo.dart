// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This class handles getting product details, prices, images, and banners.
// It fetches this information using the app's API.

// Modifications:

import 'package:get/get.dart';
import '../../constants/api_constants.dart';
import '../../constants/enum.dart';
import '../../constants/num_constants.dart';
import '../../controller/member_controller.dart';
import '../../utils/custom_logger.dart';
import '../../models/snapshot_model.dart';
import '../../utils/routes.dart';
import '../api/appify_api.dart';

class ProductRepository {
  final AppifyApi _appifyApi = Get.find();
  final MemberController memberController = Get.find();

  // Future<SnapshotModel> getPreviewProducts() async {
  //   try {
  //     final response = await _appifyApi.postRequest(
  //         endpoint: ApiConstants.productPreview,
  //         body: {"userID": NumConstants.vendorID},
  //         versionNo: "1.1",
  //         module: Routes.homePage);
  //     return SnapshotModel.fromJson(response.data);
  //   } catch (e) {
  //     return SnapshotModel(
  //         statusCode: 505,
  //         name: "Some thing went wrong",
  //         message: e.toString(),
  //         data: null);
  //   }
  // }

  Future<SnapshotModel> getPreviewProducts() async {
    try {
      final response = await _appifyApi.postRequest(
        endpoint: ApiConstants.productPreview,
        body: {"userID": NumConstants.vendorID},
        versionNo: "1.1",
        module: Routes.homePage,
      );

      final data = response.data;

      print("📦 Raw API response: ${data.runtimeType} → $data");

      if (data is Map<String, dynamic>) {
        return SnapshotModel.fromJson(data);
      } else if (data is String) {
        // Handle string-only API response gracefully
        return SnapshotModel(
          statusCode: 204, // or custom
          name: "NoContent",
          message: data,
          data: null,
        );
      } else {
        return SnapshotModel(
          statusCode: 500,
          name: "ParseError",
          message: "Unsupported response type: ${data.runtimeType}",
          data: null,
        );
      }
    } catch (e, st) {
      print("❌ Exception in getPreviewProducts: $e\n$st");
      return SnapshotModel(
        statusCode: 505,
        name: "Error",
        message: e.toString(),
        data: null,
      );
    }
  }

  Future<SnapshotModel> getProduct(int productID) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getProduct,
          body: {"productID": productID},
          module: Routes.productDetailsPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getFeaturedCategories() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getFeaturedCategories,
          body: {"userID": NumConstants.vendorID},
          module: Routes.productDetailsPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getPriceList(Map<String, dynamic> body) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getPriceList,
          body: body,
          module: Routes.productDetailsPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getImageList(Map<String, dynamic> body) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getImageList,
          body: body,
          module: Routes.productDetailsPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getAllBanners() async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.bannersList,
          body: {"userID": NumConstants.vendorID},
          module: Routes.homePage);
      return SnapshotModel.fromJson(Map<String, dynamic>.from(response.data));
    } catch (e) {
      CustomLogger.error(e);

      return SnapshotModel(
          statusCode: 505,
          name: "Something went wrong",
          message: e.toString(),
          data: true);
    }
  }

  Future<SnapshotModel> getCategoriesById({required int categoryId}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getCategoriesById,
          body: {"parentID": categoryId},
          versionNo: "1.1",
          module: "homePage");
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getParentCategory() async {
    try {
      final res = await _appifyApi.postRequest(
          endpoint: ApiConstants.getParentCategory,
          module: "homepage",
          versionNo: "1.1",
          body: {"userID": NumConstants.vendorID});
      return SnapshotModel.fromJson(res.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getPaginatedSearchProduct(
      {required int pageNo, required String searchText}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getPaginatedSearchProduct,
          body: {
            "vendorID": 1060,
            "productName": searchText,
            "categoryID": 0,
            "pageNo": pageNo,
            "rows": 5,
            "priceFrom": 0,
            "priceTo": 0,
            "stockFrom": 0,
            "stockTo": 0,
            "productCount": 10
          },
          module: Routes.productDetailsPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getProductListByCategory(
      {required int pageNo,
      required String breadcrumb,
      required int productCount}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.productlistbyfeaturedcatpageview,
          body: {
            "vendorID": NumConstants.vendorID,
            "breadCrumb": breadcrumb,
            "pageNo": pageNo,
            "rows": productCount
          },
          module: Routes.productDetailsPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getBannerProductList(
      {required int pageNo,
      required BannerTypes bannerType,
      required int productCount}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.bannerProductList,
          body: {
            "vendorID": NumConstants.vendorID,
            "isNewArrival": bannerType == BannerTypes.newArrival,
            "isDiscount": bannerType == BannerTypes.sale,
            "pageNo": pageNo,
            "rows": productCount
          },
          module: Routes.productDetailsPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }

  Future<SnapshotModel> getFeaturedCategoriesWithProducts(
      {int productCount = 3}) async {
    try {
      final response = await _appifyApi.postRequest(
          endpoint: ApiConstants.getproductlistbyfeaturedcat,
          body: {
            "vendorID": NumConstants.vendorID,
            "productCount": productCount
          },
          module: Routes.productDetailsPage);
      return SnapshotModel.fromJson(response.data);
    } catch (e) {
      return SnapshotModel(
          statusCode: 505,
          name: "Some thing went wrong",
          message: e.toString(),
          data: null);
    }
  }
}
