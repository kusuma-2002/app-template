// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The ProductDetailsController handles the product details, including price, stock, and quantity.
//It helps add products to the cart, manage stock, and process purchases.

// Modifications:

import 'package:get/get.dart';
import '../data/repositories/product_repo.dart';
import '../models/product_model.dart';
import 'cart_controller.dart';

class ProductDetailsController extends GetxController implements GetxService {
  ProductPrices? selectedPrize;
  final RxMap<int, int> _itemsList = <int, int>{}.obs;
  Map<int, int> get itemsList => _itemsList;

  final ProductRepository _productRepo = ProductRepository();

  final CartController cartController = Get.find();
  ProductModel? selectedProduct;

  final RxBool _isAvailable = true.obs;
  bool get isAvailable => _isAvailable.value;
  set setAvailable(bool val) => _isAvailable.value = val;

  set setPrize(ProductPrices newPrize) {
    selectedPrize = newPrize;

    update(['pro-info']);
  }

  void removedProduct(int priceId) {
    _itemsList.remove(priceId);
  }

  void initData(ProductModel actualPro) {
    _itemsList.value = {};
    for (var size in actualPro.prices) {
      _itemsList.addAll({size.priceID: 1});
    }
    // cartController.getCartItemsMap.forEach((key, value) {
    //    if(actualPro.prices.any((price) => price.priceID == key )){
    //       _itemsList.addAll({key : value});
    //    }
    // });
  }

  Future<void> getProduct(
      {required int productID, required Function onError}) async {
    try {
      initProInfo() {
        selectedProduct!.prices.removeWhere((size) => size.stock <= 0);
        if (selectedProduct!.prices.isEmpty) {
          // selectedProduct = null;
          _isAvailable.value = false;
          update(['pro-info']);
          return;
        }
        selectedPrize = selectedProduct!.prices.first;
        initData(selectedProduct!);
        update(['pro-info']);
      }

      if (selectedProduct != null) {
        initProInfo();
        return;
      }
      final response = await _productRepo.getProduct(productID);
      if (response.statusCode == 200) {
        selectedProduct = ProductModel.fromJson(Map<String, dynamic>.from(
            Map<String, dynamic>.from(response.data)));
        initProInfo();
      } else {
        onError("Unable to fetch the product information");
      }
    } catch (e) {
      onError(e.toString());
    }
  }

  void addProduct({required ProductModel product, required Function onError}) {
    if (selectedPrize == null) {
      onError("Please select a size");
      return;
    }

    if (_itemsList[selectedPrize!.priceID] != null) {
      if (selectedPrize!.stock == 0) {
        onError("${product.productName} is out of stock");
        return;
      }
      if (selectedPrize!.stock == _itemsList[selectedPrize!.priceID]!) {
        onError(
            "${product.productName} have only ${selectedPrize!.stock} items in stock");
        return;
      }
      _itemsList[selectedPrize!.priceID] =
          _itemsList[selectedPrize!.priceID]! + 1;
      print(
          '===============selected quantity ${_itemsList[selectedPrize!.priceID]}');
    } else {
      _itemsList[selectedPrize!.priceID] = 1;
    }
  }

  void removeProduct(
      {required ProductModel product, required Function onError}) {
    if (selectedPrize == null) {
      onError("Please select a size");
      return;
    }

    if (_itemsList[selectedPrize!.priceID] != null &&
        _itemsList[selectedPrize!.priceID]! > 1) {
      _itemsList[selectedPrize!.priceID] =
          _itemsList[selectedPrize!.priceID]! - 1;
      return;
    }

    if (_itemsList[selectedPrize!.priceID] == null ||
        _itemsList[selectedPrize!.priceID] == 1) {
      onError("Quantity cannot be less than 1");
      //  _itemsList[selectedPrize.priceID] = _itemsList[selectedPrize.priceID]! - 1;
    }
  }

  void setProduct(
      {required ProductModel product,
      required Function onError,
      required Function onItemAdded}) {
    if (_itemsList.isEmpty || _itemsList[selectedPrize!.priceID] == null) {
      onError("Add atleast 1 product of ${selectedPrize!.size} size");
      return;
    }
    final selectedItem = cartController.getCartItems
        .firstWhereOrNull((item) => item.priceId == selectedPrize!.priceID);
    if (_itemsList[selectedPrize!.priceID] == 0) {
      if (selectedItem != null) {
        cartController.removeItem(selectedPrize!.priceID);
      }
      return;
    }
    final proInfo = ProductModel.fromJson(product
        .toJson()); // ProductModel(productData: product.productData, prices: [selectedPrize], images: product.images);
    proInfo.prices = [selectedPrize!];
    final qty =
        _itemsList[selectedPrize!.priceID]! + (selectedItem?.stock ?? 0);
    if (qty > selectedPrize!.stock) {
      onError(
          "${product.productName} have only ${selectedPrize!.stock} items in stock");
      return;
    }

    cartController.manageCart(
        product: proInfo,
        value:
            _itemsList[selectedPrize!.priceID]! + (selectedItem?.stock ?? 0));
    onItemAdded("Your product has been successfully added to the cart!");
  }

  Future<void> buyProduct(
      {required ProductModel product,
      required Function onError,
      required Function onSuccess}) async {
    if (product.prices[0].stock > 0) {
      if (_itemsList[selectedPrize!.priceID] != null &&
          _itemsList[selectedPrize!.priceID]! > 0) {
        final pro = ProductModel.fromJson(product.toJson());
        pro.prices = [selectedPrize!];
        await cartController.buyNow(
            productId: pro.productID,
            selectedPro: pro,
            qty: _itemsList[selectedPrize!.priceID]!,
            onError: onError,
            onSuccess: onSuccess);
      } else {
        onError("Add atleast 1 product of ${selectedPrize!.size} size");
      }
    } else {
      onError("${product.productName} is out of stock");
      return;
    }
  }
}
