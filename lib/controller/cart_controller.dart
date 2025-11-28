// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// The CartController manages the shopping cart, calculates shipping costs, and handles payments through different gateways.
// It processes the order, updates payment status, and tracks delivery options.
// It also resets the cart after an order is placed successfully.

// Modifications:

import 'dart:convert';
import 'dart:ffi';
import 'package:encrypt_shared_preferences/provider.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/cart_product_model.dart';
import 'package:new_big_boss/models/selected_cart_items_model.dart';
import '../constants/enum.dart';
import '../constants/num_constants.dart';
import '../constants/string_constants.dart';
import '../models/stock_verify_model.dart';
import '../utils/custom_logger.dart';
import '../data/api/razorpay_api.dart';
import '../data/api/shiprocket_api.dart';
import '../data/repositories/cart_repo.dart';
import '../data/repositories/order_repo.dart';
import '../data/repositories/product_repo.dart';
import '../utils/mini_func.dart';
import '../utils/pdf_func.dart';
import '../helper/google_analytics.dart';
import '../models/address_model.dart';
import '../models/invoice_data_model.dart';
import '../models/orders_model.dart';
import '../models/payment_models.dart';
import '../models/product_model.dart';
import '../utils/routes.dart';
import 'address_controller.dart';
import 'main_page_controller.dart';
import 'member_controller.dart';
import 'notification_controller.dart';
import 'product_controller.dart';

class CartController extends GetxController implements GetxService {
  final CartRepository cartRepo = CartRepository();
  final ProductRepository _productRepo = ProductRepository();
  final OrderRepository orderRepo = OrderRepository();
  final ShipRocketApi shipRocketApi = Get.find();
  // final MainPageController homePageController = Get.find();

  // final RxMap<int, int> _cartItemsMap = <int, int>{}.obs;
  // Map<int, int> get getCartItemsMap => _cartItemsMap;
  final RxList<CartProductModel> _fetchedCartItems = <CartProductModel>[].obs;
  List<CartProductModel> get getFetchedCartItems => _fetchedCartItems;
  void resetFetchCartItems() {
    _fetchedCartItems.value = [];
  }

  final RxList<SelectedCartItemsModel> _cartItems = <SelectedCartItemsModel>[].obs;
  List<SelectedCartItemsModel> get getCartItems => _cartItems;
  final RxBool isLoading = false.obs;

  ProductModel? buyNowItem;
  int buyNowQty = 0;

  double get buyNowActualPrice {
    final ProductController productController = Get.find();
    final pro = productController.getProductList
        .firstWhere((element) => element.productID == buyNowItem!.productID);
    return getDiscountAmt(
            discountType: pro.discountType,
            discountValue: pro.discountValue,
            actualAmount: buyNowItem!.prices[0].price) *
        buyNowQty;
  }

  double get buyNowTotal => buyNowActualPrice + shippingCost.value;

  double get totalPrice {
    return actualPrice + shippingCost.value;
  }

  int get totalCartQty {
    int val = 0;
    for (var item in _cartItems) {
      val = val + item.stock;
    }
    return val;
  }

  int deliveryChannelID = 0;
  // bool isOnlineAvailable = false;
  String deliveryInstructions = "";
  String recieverName = "";
  String recieverPhone = "";

  RxDouble shippingCost = 0.0.obs;
  RxString etd = "".obs;
  String vendorCode = "";

  RxBool initateOrder = false.obs;
  RxBool isOnlinePayment = false.obs;
  ProductModel? selectedProductSize;

  AddressModel? changedAddress;
  AddressModel? selectedAddress;

  set initAddSelection(AddressModel add) {
    changedAddress = add;
    selectedAddress = add;
    update(['selected-add']);
    update(['changed-add']);
  }

  void changeAddress(AddressModel add) {
    changedAddress = add;
    update(['changed-add']);
  }

  void updateSelectedAdd() {
    selectedAddress = changedAddress;
    update(['selected-add']);
  }

  void updateProSize(ProductModel pro) {
    selectedProductSize = pro;
    update(['change-cart-size']);
  }

  @override
  void onInit() {
    initCart();
    super.onInit();
  }

  @override
  void onClose() {
    deliveryInstructions = "";
    super.onClose();
  }

  void replaceProductSize(
      {required int prevPriceId,
      required int newQty,
      required ProductPrices newPrice,
      required ProductModel productInfo}) {
    final index = _cartItems.indexWhere((pro) => pro.priceId == prevPriceId);
    print(_cartItems[index].toJson());
    final proIndex =
        _fetchedCartItems.indexWhere((pro) => pro.priceID == prevPriceId);
    print(_fetchedCartItems[proIndex].toJson());
    final prevPriceInfo =
        CartProductModel.fromJson(_fetchedCartItems[proIndex].toJson());
    if (index >= 0) {
      _cartItems.removeAt(index);
      _fetchedCartItems.removeAt(proIndex);
      final newItemIndex =
          _cartItems.indexWhere((pro) => pro.priceId == newPrice.priceID);
      final selectedPro = SelectedCartItemsModel(
          priceId: newPrice.priceID,
          productId: productInfo.productID,
          stock: newQty);
      if (newItemIndex >= 0) {
        _cartItems[newItemIndex] = selectedPro;
      } else {
        _cartItems.add(selectedPro);
      }
      final cartInfo = CartProductModel(
          priceID: newPrice.priceID,
          brand: productInfo.brand,
          productName: productInfo.productName,
          color: productInfo.color,
          imageName: productInfo.images.first.imageName,
          price: newPrice.price,
          discount: prevPriceInfo.discount,
          discountType: prevPriceInfo.discountType,
          stock: newPrice.stock,
          size: newPrice.size,
          weight: newPrice.weight);
      final fetchItemIndex = _fetchedCartItems
          .indexWhere((pro) => pro.priceID == newPrice.priceID);
      if (fetchItemIndex >= 0) {
        _fetchedCartItems[fetchItemIndex] = cartInfo;
      } else {
        _fetchedCartItems.add(cartInfo);
      }

      storeCartData();
    }
  }

  Future<void> initCart() async {
    try {
      CustomLogger.debug("init cart --> ${DateTime.now()}");
      final EncryptedSharedPreferencesAsync prefs = Get.find();

      CustomLogger.debug("items mapping --->");
      final itemsMapList = await prefs.getStringList(StringConstants.cartItemsMap);
      CustomLogger.debug("items mapping ---> $itemsMapList");
      // CustomLogger.debug("items mapping ---> $itemsMapList");
      if (itemsMapList != null && itemsMapList.isNotEmpty) {

        _cartItems.value = itemsMapList
            .map((item) => SelectedCartItemsModel.fromJson(
                Map<String, dynamic>.from(jsonDecode(item))))
            .toList();

        print("CART ITEMS ::: ${_cartItems.map((item) => "${item.priceId} - ${item.stock}").toList()}");
      }
    } catch (e) {
      CustomLogger.error("NEED TO CHECK ON CART INIT ERROR --->");
      CustomLogger.error(e.toString());
    }
  }

  Future<void> storeCartData() async {
    final EncryptedSharedPreferencesAsync prefs = Get.find();

    await prefs.setStringList(StringConstants.cartItemsMap,
        _cartItems.map((pro) => jsonEncode(pro.toJson())).toList());
  }

  Future<void> fetchCartProducts() async {
    try {
      // _fetchedCartItems.value = [];
       isLoading.value = true;
      await initCart();
      print("CART ITEMS ::: ---> ${_cartItems.map((item) => item.priceId).toList()}");
      final priceIds = _cartItems.map((item) => item.priceId).toList();
      final response = await cartRepo.getProInfoByPriceId(priceIds);
      if (response.statusCode == 200) {
        _fetchedCartItems.value = (response.data as List).map((info) => CartProductModel.fromJson(Map<String, dynamic>.from(info))).toList();
        for (var proPriceId in priceIds) {
          if (_fetchedCartItems.firstWhereOrNull((element) => element.priceID == proPriceId) == null) {
            _cartItems.removeWhere((item) => item.priceId == proPriceId);
            // await storeCartData();
          }
        }
        for (var item in _fetchedCartItems) {
          print("fetched cart items ---> ${item.priceID} --- ${item.stock}");
          final index = _cartItems.indexWhere((itemx) => itemx.priceId == item.priceID);
          if (_cartItems[index].stock > item.stock) {
            _cartItems[index].stock = item.stock;
          }
          if(_cartItems[index].stock == 0 && item.stock > 0){
              _cartItems[index].stock = 1;
          }

        }
      } else if (response.statusCode == 400 && response.message == StringConstants.noContent) {
        _cartItems.value = [];
      }
      await storeCartData();
    } catch (e) {
      CustomLogger.error(e.toString());
    }finally {
    isLoading.value = false; 
  }
  }

  Future<void> initCod(
      {required bool isBuyNow, required Function onError}) async {
    try {
      Get.back();
      isOnlinePayment.value = false;
      await Future.delayed(const Duration(milliseconds: 500));
      updateDeliveryCharges(
          isBuyNow: isBuyNow, isOnlinePayment: false, onError: onError);
      // await controller.createOrder(isBuyNow);
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> showInvoice(
      {required int orderId, required Function onError,required Function onSuccess}) async {
    try {
      final cartRepo = CartRepository();
      final getInvoiceSnap = await cartRepo.getInvoice(
          module: Routes.successPage, orderID: orderId);
      final invoiceData = InvoiceDataModel.fromJson(
          Map<String, dynamic>.from(getInvoiceSnap.data as Map));
      Future.delayed(const Duration(milliseconds: 200),
          () => openPdf(invoiceData: invoiceData, onError: onError,onSuccess: onSuccess));
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
    }
  }

  Future<void> addMultipleItems(
      List<ProductModel> pro, Map<int, int> itemQty) async {
    for (var element in pro) {
      await manageCart(
          product: element, value: itemQty[element.prices.first.priceID]!);
    }
  }

  Future<void> manageCart(
      {required ProductModel product, required int value}) async {
    final priceId = product.prices[0].priceID;
    print("<--- item priceId info ---> $priceId");
    final index = _cartItems.indexWhere((pro) => pro.priceId == priceId);
    print("<--- item index info ---> $index");
    final item = SelectedCartItemsModel(
        priceId: priceId, productId: product.productID, stock: value);
    print("<--- item info ---> ${item.toJson()}");

    if (value > 0) {
      if (index >= 0) {
        _cartItems[index] = item;
      } else {
        _cartItems.add(item);
        _fetchedCartItems.add(CartProductModel(
            priceID: priceId,
            productName: product.productName,
            color: product.color,
            brand: product.brand,
            imageName: product.images[0].imageName,
            price: product.prices[0].price,
            discount: product.prices[0].discount,
            discountType: product.prices[0].discountType,
            stock: product.prices[0].stock,
            size: product.prices[0].size,
            weight: product.prices[0].weight));
      }

      GoogleAnalayticsClass.updateGoogleAnalaytics(
          StringConstants.addTocart, {});
    } else {
      if (index < 0) {
        return;
      }

      _cartItems.removeWhere((pro) => pro.priceId == priceId);
      GoogleAnalayticsClass.updateGoogleAnalaytics(
          StringConstants.removeFromCart, {
        "productID": product.productID,
        "itemID": product.prices[0].priceID,
        "price": product.prices[0].price
      });
    }
    await storeCartData();
  }

  Future<ProductModel?> getProduct(
      {required int productID, required Function onError}) async {
    try {
      final response = await _productRepo.getProduct(productID);
      if (response.statusCode == 200) {
        final actProduct = ProductModel.fromJson(Map<String, dynamic>.from(
            Map<String, dynamic>.from(response.data)));
        actProduct.prices.removeWhere((size) => size.stock <= 0);
        if (actProduct.prices.isNotEmpty) {
          return actProduct;
        }
        return null;
      } else {
        return null;
      }
    } catch (e) {
      onError(e.toString());
      return null;
    }
  }

  Future<void> addToCart(
      {required int productId,
      required bool isBuyNow,
      required Function onError,
      required Function itemSuccessFn,
      Function? buyNowSucessFn}) async {
    Future addNewPro() async {
      final product = await getProduct(productID: productId, onError: onError);
      if (product != null) {
        print("--- pro info ---> ${product.toJson()} ---");
        if (product.prices[0].stock > 0) {
          final cartPro = product;
          print("--- cart pro info ---> ${cartPro.toJson()} ---");
          cartPro.prices = [product.prices[0]];
          manageCart(product: cartPro, value: 1);
          itemSuccessFn(
              "Your product has been successfully added to the cart!");
        } else {
          onError("${product.productName} is out of stock");
          return;
        }
      } else {
        onError("Currently item is out of stock");
      }
    }

    try {
      final priceId = _cartItems
          .firstWhereOrNull((pro) => pro.productId == productId)
          ?.priceId;
      CustomLogger.debug("check ::: $priceId");
      if (priceId == null) {
        await addNewPro();
      } else {
        changeCartItem(
            priceId: priceId,
            isAdd: true,
            onError: onError,
            onSuccess: itemSuccessFn);
      }
      if (isBuyNow) {
        buyNowSucessFn!();
      }
    } catch (e) {
      onError(e.toString());
    }
    print(">>>>>> _cartItems <<<<");
    for (var item in _cartItems) {
      print(item.toJson());
    }
    print(">>>>>> _fetchedCartItems <<<<");
    for (var item in _fetchedCartItems) {
      print(" item is :: ${item.toJson()}");
    }
    print(">>>>>> _fetchedCartItems_2 <<<<");
    storeCartData();
  }

  Future<void> buyNow(
      {required int productId,
      required Function onSuccess,
      required Function onError,
      ProductModel? selectedPro,
      int? qty}) async {
    try {
      if (selectedPro != null) {
        if (selectedPro.prices[0].stock > 0) {
          buyNowItem = selectedPro;
          buyNowQty = qty!;
          GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.buyNow, {
            "productID": productId,
          });
          onSuccess();
          // Future.delayed(const Duration(milliseconds: 200), () => Get.to(() => const OrderConfirmPage(isBuyNow: true)));
        } else {
          onError("${selectedPro.productName} is out of stock");
          return;
        }
      } else {
        final product =
            await getProduct(productID: productId, onError: onError);
        if (product != null) {
          if (product.prices[0].stock > 0) {
            final buyNowItem = product;
            buyNowItem.prices = [product.prices[0]];

            buyNowQty = 1;
            GoogleAnalayticsClass.updateGoogleAnalaytics(
                StringConstants.buyNow, {
              "productID": productId,
            });
            onSuccess();
            // Future.delayed(const Duration(milliseconds: 200),() => Get.to(() => const OrderConfirmPage(isBuyNow: true)));
          } else {
            onError("${product.productName} is out of stock");
            return;
          }
        } else {
          onError("Unable to check this product right now. please try later");
        }
      }
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
    }
  }

  // Future<void> editCart({ required int productId, required BuildContext context,required int priceId , required Function onError}) async {
  //   try {
  //     final product = await getProduct(productID: productId ,onError:onError );
  //     if (product != null) {
  //       Future.delayed(const Duration(milliseconds: 500), () => showAvailableSizes(context, product, priceId));
  //     } else {
  //       onError("something went wrong ,please refresh after sometime!",);
  //     }
  //   } catch (e) {
  //     onError(e.toString());
  //   }
  // }
  Future<ProductModel?> editCart({
    required int productId,
    required Function(String) onError,
  }) async {
    try {
      return await getProduct(productID: productId, onError: onError);
    } catch (e) {
      onError(e.toString());
    }
    return null;
  }

  int totalItems() {
    int val = 0;
    for (var item in _cartItems) {
      val = val + item.stock;
    }
    return val;
  }

  double get actualPrice {
    double value = 0;
    for (var pro in _fetchedCartItems) {
      final stock = _cartItems
              .firstWhereOrNull((item) => item.priceId == pro.priceID)
              ?.stock ??
          0;
      value = value +
          getDiscountAmt(
                  discountType: pro.discountType,
                  discountValue: pro.discount,
                  actualAmount: pro.price) *
              stock;
    }

    return value;
  }

  void removeItem(int priceId) {
    GoogleAnalayticsClass.updateGoogleAnalaytics(
        StringConstants.removeFromCart, {});
    _cartItems.removeWhere((item) => item.priceId == priceId);
    _fetchedCartItems.removeWhere((item) => item.priceID == priceId);
    storeCartData();
  }

  void changeCartItem(
      {required int priceId,
      required bool isAdd,
      required Function onError,
      required Function onSuccess,
      bool showPopup = true}) {
    final item = _fetchedCartItems.firstWhere((pro) => pro.priceID == priceId);
    CustomLogger.debug(" item info :: ${item.productName} ---->");
    final itemIndex = _cartItems.indexWhere((item) => item.priceId == priceId);
    CustomLogger.debug(" item index :: $itemIndex ---->");
    CustomLogger.debug(" item is $item <---- with index of $itemIndex ---->");

    if (isAdd) {
      if (item.stock == _cartItems[itemIndex].stock) {
        onError("Right now we only have ${item.stock} items available");
        return;
      }

      CustomLogger.debug(
          " item info :: ${_cartItems[itemIndex].productId} <---- with index of ${_cartItems[itemIndex].stock} ---->");

      _cartItems[itemIndex] = SelectedCartItemsModel(
          priceId: priceId,
          productId: _cartItems[itemIndex].productId,
          stock: _cartItems[itemIndex].stock + 1);
      GoogleAnalayticsClass.updateGoogleAnalaytics(
          StringConstants.addTocart, {});
      if (showPopup) {
        onSuccess("Your product has been successfully added to the cart!");
      }
    } else {
      if (_cartItems[itemIndex].stock == 1) {
        onSuccess("Quantity cannot be less than 1");
        return;
      }

      _cartItems[itemIndex] = SelectedCartItemsModel(
          priceId: priceId,
          productId: _cartItems[itemIndex].productId,
          stock: _cartItems[itemIndex].stock - 1);
      GoogleAnalayticsClass.updateGoogleAnalaytics(
          StringConstants.removeFromCart, {});
    }
    storeCartData();
  }

  RxBool fetchingInfo = false.obs;
  RxBool status = false.obs;

  Future<OrderValidationResult> validateUserAddress(
      {required Function onError}) async {
    try {
      final AddressController addressController = Get.find();
      await addressController.getDefaultUserAdd();
      final defaultAddress = addressController.getAddressList
          .firstWhereOrNull((add) => add.isDefault == true);
      CustomLogger.debug(
          ":::::::::::: DEFAULT ADDRESS  :${defaultAddress?.addressID} ::::::::::::::::");
      if (defaultAddress == null) {
        onError("Add a Default address to proceed further");
        return OrderValidationResult.missingAddress;
      }
      initAddSelection = defaultAddress;
      selectedAddress = defaultAddress;
      update(["selected-add"]);
      return OrderValidationResult.success;
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
      return OrderValidationResult.error;
    }
  }

  OrderValidationResult validateUserDetails({required Function onError}) {
    final MemberController memberController = Get.find();

    if (!memberController.member!.emailId.isEmail) {
      onError("Email Address is required to place an order");
      return OrderValidationResult.missingEmail;
    }

    if (memberController.member!.firstName.isEmpty) {
      onError("First Name is required to place an order");
      return OrderValidationResult.missingMobile;
    }

    if (memberController.member!.lastName.isEmpty) {
      onError("Last Name is required to place an order");
      return OrderValidationResult.missingMobile;
    }

    return OrderValidationResult.success;
  }

  Future<OrderValidationResult> checkBeforeOrderConfirmation(
      {required bool isBuyNow,
      required Function onError,
      bool isValidateUserAddress = true}) async {
    try {
      final AddressController addressController = Get.find();
      final MainPageController homePageController = Get.find();
      deliveryChannelID = 0;
      etd.value = "";
      vendorCode = "";

      final checkUserInfo = validateUserDetails(onError: onError);
      if (checkUserInfo != OrderValidationResult.success) {
        return checkUserInfo;
      }

      if (isValidateUserAddress) {
        final checkUserAddress = await validateUserAddress(onError: onError);
        if (checkUserAddress != OrderValidationResult.success) {
          return checkUserAddress;
        }
      }

      final getVendorAddSnap = await addressController.getVendorPinCode();
      if (getVendorAddSnap == null) {
        onError("Currently we are not accepting any orders. please try later ");
        return OrderValidationResult.vendorUnavailable;
      }

      await homePageController.systemConfigFn(module: Routes.orderConfirmPage);
      vendorCode = getVendorAddSnap;

      return OrderValidationResult.success;
    } catch (e) {
      onError(e.toString());
      return OrderValidationResult.error;
    }
  }

  Future<bool> paymentProcessing(
      {required bool isBuyNow, required Function onError}) async {
    try {
      await checkOnlinePayment();
      final result = await updateDeliveryCharges(
          isBuyNow: isBuyNow,
          isOnlinePayment: isOnlinePayment.value,
          onError: onError);
      if (!result) {
        return false;
      }
      CustomLogger.debug("delivery partner ID : $deliveryChannelID");
      return true;
    } catch (e) {
      onError(e.toString());
      return false;
    }
  }

  Future<bool> updateDeliveryCharges(
      {required bool isOnlinePayment,
      required bool isBuyNow,
      required Function onError}) async {
    try {
      final MainPageController homePageController = Get.find();

      final defaultAddress =
          selectedAddress!; //addressController.getAddressList.firstWhere((add) => add.isDefault == true);

      double shiprocketCost = 0;
      double delhiveryCost = 0;

      if(!homePageController.isDeliveryAvailable){
        shippingCost.value = 0;
        etd.value = "";
        deliveryChannelID = 0;
        return true;
      }

      if (homePageController.getSystemConfig!.shipRocket) {
        shiprocketCost = await getShipRocketCost(
            startPin: int.parse(defaultAddress.zipCode),
            destPin: int.parse(vendorCode),
            onError: onError);
      }

      CustomLogger.debug("shiprocket cost : $shiprocketCost");

      if (homePageController.getSystemConfig!.delhivery) {
        // final isDelhiveryVendorAvail = await cartRepo.checkDheliveryService(vendorCode);
        // final isDelhiveryUserAvail = await cartRepo.checkDheliveryService(defaultAddress.zipCode);

        // if(isDelhiveryVendorAvail && isDelhiveryUserAvail ){
        delhiveryCost = await cartRepo.getDheliveryShippingCost(
            startPin: vendorCode,
            destPin: defaultAddress.zipCode,
            isOnlinePayment: isOnlinePayment,
            codAmount: isOnlinePayment
                ? 0
                : isBuyNow
                    ? buyNowTotal
                    : totalPrice,
            weight: 500);
        // }
      }

      CustomLogger.debug("delivery cost : $delhiveryCost");

      if (delhiveryCost > 0) {
        if (shiprocketCost > 0) {
          if (shiprocketCost > delhiveryCost) {
            shippingCost.value = delhiveryCost;
            deliveryChannelID = NumConstants.delhiveryChannelID;
            etd.value = "";
          } else {
            shippingCost.value = shiprocketCost;
            deliveryChannelID = NumConstants.shipRocketChannelID;
          }
        } else {
          shippingCost.value = delhiveryCost;
          deliveryChannelID = NumConstants.delhiveryChannelID;
          etd.value = "";
        }
      } else {
        if (shiprocketCost > 0) {
          shippingCost.value = shiprocketCost;
          deliveryChannelID = NumConstants.shipRocketChannelID;
        } else {
          return false;
        }
      }

      if (shippingCost.value < 1) {
        onError(
            "Oops we are not available at ${defaultAddress.zipCode} pincode ");
        return false;
      }
    } catch (e) {
      CustomLogger.error(e);
    }
    return true;
  }

  Future<void> updatePurchaseAnalytics() async {
    try {
      final response = await cartRepo.getOrderCount();
      if (response.statusCode == 200) {
        if (response.message == StringConstants.noContent ||
            response.data == 1) {
          await GoogleAnalayticsClass.updateGoogleAnalaytics(
              StringConstants.orderPlaceEvent, {});
        } else {
          await GoogleAnalayticsClass.updateGoogleAnalaytics(
              StringConstants.subSequentPurchase, {"count": response.data});
        }
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<bool> checkSameState(
      {required String vendorCode,
      required String usercode,
      required Function onError}) async {
    try {
      final getVendorState = await shipRocketApi.getPinCodeState(vendorCode);
      final getUserState = await shipRocketApi.getPinCodeState(usercode);
      if (getUserState != null &&
          getVendorState != null &&
          getVendorState == getUserState) {
        return true;
      }
      return false;
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
      return false;
    }
  }

  // Future<void> initEasebuzzGtw(
  //     {required PaymentInitModel paymentResp, required bool isBuyNow}) async {
  //   try {
  //     const MethodChannel channel = MethodChannel('easebuzz');
  //     final parameters = {
  //       "access_key": paymentResp.accessKey,
  //       "pay_mode": "production"
  //     };

  //     final response =
  //         await channel.invokeMethod("payWithEasebuzz", parameters);
  //     String result = response['result'];
  //     if (result == "payment_successfull") {
  //       isOnlinePayment.value = true;
  //       await orderSucess(isBuyNow: isBuyNow, orderId: paymentResp.orderID);
  //       // await updateOrderStatus(
  //       //     orderId: paymentResp.orderID,
  //       //     statusId: NumConstants.orderPlacedID);
  //       await GoogleAnalayticsClass.updateGoogleAnalaytics(
  //           StringConstants.onlinePayment, {});
  //     } else if (result == "user_cancelled" || result == "user_failed") {
  //       // updateOrderStatus(
  //       //     orderId: paymentResp.orderID,
  //       //     statusId: NumConstants.paymentFailedID);
  //       GoogleAnalayticsClass.updateGoogleAnalaytics(
  //           StringConstants.paymentCancelled, {});
  //     } else if (result == "payment_failed") {
  //       GoogleAnalayticsClass.updateGoogleAnalaytics(
  //           StringConstants.paymentFailed, {});
  //       // updateOrderStatus(
  //       //     orderId: paymentResp.orderID,
  //       //     statusId: NumConstants.paymentFailedID);
  //     } else {
  //       // updateOrderStatus(
  //       //       orderId: paymentResp.orderID,
  //       //       statusId: NumConstants.paymentFailedID);
  //     }

  //     CustomLogger.debug(result);
  //     CustomLogger.debug(response);
  //   } catch (e) {
  //     CustomLogger.error(e);
  //   }
  // }

  // Future<void> initPhonepeGtw({required PaymentInitModel paymentResp, required bool isBuyNow}) async {
  //   try {
  //     final result = await Phonepe().init(
  //         amount:
  //             // 1
  //             isBuyNow ? buyNowTotal : totalPrice,
  //         orderId: paymentResp.orderID.toString());

  //     if (result == StringConstants.phonepeSuccess) {
  //       isOnlinePayment.value = true;
  //       //  updateOrderStatus(orderId: paymentResp.orderID, statusId: NumConstants.orderPlacedID);
  //       orderSucess(isBuyNow: isBuyNow, orderId: paymentResp.orderID);
  //       GoogleAnalayticsClass.updateGoogleAnalaytics(
  //           StringConstants.onlinePayment, {});
  //       return;
  //     } else if (result == StringConstants.phonepeInterupted) {
  //       // updateOrderStatus(orderId: paymentResp.orderID, statusId: NumConstants.paymentFailedID);
  //       GoogleAnalayticsClass.updateGoogleAnalaytics(
  //           StringConstants.paymentCancelled, {});
  //     } else if (result == StringConstants.phonepeFailure) {
  //       GoogleAnalayticsClass.updateGoogleAnalaytics(
  //           StringConstants.paymentFailed, {});
  //       // updateOrderStatus( orderId: paymentResp.orderID, statusId: NumConstants.paymentFailedID);
  //     } else {
  //       // updateOrderStatus(orderId: paymentResp.orderID,statusId: NumConstants.paymentFailedID);
  //     }
  //     Get.to(() => PayementFailPage(isBuyNow: isBuyNow));
  //   } catch (e) {
  //     CustomLogger.error(e);
  //   }
  // }

  Future<void> orderSucess({
    required bool isBuyNow,
    required int orderId,
    required Function onError,
    required Function onSuccess,
  }) async {
    try {
      final NotificationController notificationController = Get.find();
      final MainPageController homePageController = Get.find();
      resetCartInfo(isBuyNow: isBuyNow);
      notificationController.getNotificationCount(module: Routes.successPage);
      updatePurchaseAnalytics();
      homePageController.setCurrentIndex = 0;
      onSuccess(deliveryDate: etd.value, orderId: orderId);
      // await Future.delayed(const Duration(microseconds: 500),
      //     () => Get.until((route) => route.isFirst));
      // await Future.delayed(
      //     const Duration(milliseconds: 100),
      //     () => Get.to(
      //         () => SuccessPage(deliveryDate: etd.value, orderId: orderId)));
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
    }
  }

  Future<void> resetCartInfo({ required bool isBuyNow })async{
    if(!isBuyNow){
    _cartItems.removeWhere((item) => item.stock > 0);

    storeCartData();
    }
    shippingCost.value = 0;
    deliveryChannelID = 0;
    deliveryInstructions = "";
  }

  Future<void> createOrder(
      {required bool isBuyNow,
      required Function onError,
      required Function onSuccess,
      required Function onPaymentFailure}) async {
    CustomLogger.debug("order init : ${DateTime.now()}");

    if (recieverPhone.isNotEmpty &&
        !(recieverPhone.length == 10 && int.tryParse(recieverPhone) != null)) {
      onError("Please enter a valid reciever phone number ");
      return;
    }

    // final fireMessage = FirebaseMessaging.instance;
    // final fireToken = await fireMessage.getToken();
    

    try {
      initateOrder.value = true;
      final CartRepository cartRepo = CartRepository();
      final MemberController memberController = Get.find();
      final MainPageController homePageController = Get.find();

      final selectedAdd = selectedAddress!;

      final isSameState = await checkSameState(
          vendorCode: vendorCode,
          usercode: selectedAdd.zipCode,
          onError: onError);
      CustomLogger.debug("retriving state info : ${DateTime.now()}");

      List<Items> getItems() {
        List<Items> totalItems = [];

        for (var pro in _fetchedCartItems) {
          final item = _cartItems
              .firstWhereOrNull((item) => item.priceId == pro.priceID);
          if (item != null && item.stock > 0) {
            final discAmount = getDiscountAmt(
                discountType: pro.discountType,
                discountValue: pro.discount,
                actualAmount: pro.price);
            final product =
                _cartItems.firstWhere((item) => item.priceId == pro.priceID);

            totalItems.add(Items(
                itemID: pro.priceID,
                priceID: pro.priceID,
                orderID: 0,
                productID: product.productId,
                sellerID: NumConstants.vendorID,
                quantity: product.stock,
                unitPrice: pro.price,
                discountType: pro.discountType, //item.discountType,
                discountAmount: pro.discount, //item.discount,
                sellingPrice:
                    discAmount //(item.price * _cartItemsMap[item.priceID]! - item.discount)
                ));
          }
        }
        return totalItems;
      }

      List<Items> getBuyNowItems() {
        final ProductController productController = Get.find();

        final proModel = productController.getProductList.firstWhere(
            (element) => element.productID == buyNowItem!.productID);
        final discAmount = getDiscountAmt(
            discountType: proModel.discountType,
            discountValue: proModel.discountValue,
            actualAmount: buyNowItem!.prices[0].price);
        return [
          Items(
              itemID: buyNowItem!.prices[0].priceID, //0,
              priceID: buyNowItem!.prices[0].priceID,
              orderID: 0,
              productID: buyNowItem!.productID,
              sellerID: NumConstants.vendorID,
              quantity: buyNowQty,
              unitPrice: buyNowItem!.prices[0].price,
              discountType:
                  proModel.discountType, //buyNowItem!.prices[0].discountType,
              discountAmount:
                  proModel.discountValue, //buyNowItem!.prices[0].discount,
              sellingPrice:
                  discAmount // (buyNowItem!.prices[0].price - buyNowItem!.prices[0].discount)
              )
        ];
      }

      final order = OrderModel(
          orderID: 0,
          orderNo: "",
          orderDate: DateTime.now().toString(),
          memberID: memberController.member!.userId,
          vendorID: NumConstants.vendorID,
          addressID: selectedAdd.addressID,
          orderAmount: isBuyNow ? buyNowActualPrice : actualPrice,
          discountAmount: 0,
          taxAmount: 0,
          totalAmount: isBuyNow ? buyNowTotal : totalPrice,
          currency: "INR",
          paidAmount: 0,
          remarks: "",
          deliveryInstruction: deliveryInstructions,
          items: isBuyNow ? getBuyNowItems() : getItems(),
          firstName: memberController.member!.firstName,
          emailID: memberController.member!.emailId,
          mobileNo: memberController.member!.mobileNo,
          receiverMobileNo: recieverPhone,
          receiverName: recieverName,
          deliveryCost: shippingCost.value,
          deviceToken: "",
          // deviceToken: fireToken ?? "",
          paymentType: isOnlinePayment.value
              ? NumConstants.onlinePayLookupID
              : NumConstants.codLookupID,
          isSameState: isSameState, //
          deliveryChannel: homePageController.isDeliveryAvailable ? deliveryChannelID : 0,
          deliveryChannelDescription: homePageController.isDeliveryAvailable ? 
              deliveryChannelID == NumConstants.shipRocketChannelID
                  ? "SHIP ROCKET"
                  : "DELHIVERY"  : "NONE");

      CustomLogger.debug(order.toJson());
      final orderResp = await cartRepo.saveOrder(order);
      CustomLogger.debug("placed order at : ${DateTime.now()}");
      final paymentResp = PaymentInitModel.fromJson(orderResp.data);

      CustomLogger.debug(paymentResp.orderID);
      if (orderResp.statusCode == 200) {
        if (isOnlinePayment.value) {
          final config = homePageController.getSystemConfig;
          if (config!.easebuzz) {
            // initEasebuzzGtw(isBuyNow: isBuyNow, paymentResp: paymentResp);
          } else if (config.phonepe) {
            // initPhonepeGtw(paymentResp: paymentResp, isBuyNow: isBuyNow);
          } else if (config.razorpay) {
            final RazorpayApi rzp = Get.find();
            final rzpTxnId = await rzp.createRazorOrder(
                ((isBuyNow ? buyNowTotal : totalPrice) * 100).toInt());
            if (rzpTxnId != null) {
              rzp.openRazorpayCheckOut(
                  razorOrderId: rzpTxnId,
                  amount: isBuyNow ? buyNowTotal : totalPrice,
                  orderId: paymentResp.orderID,
                  onError: onError);
              rzp.razorPayListener(
                  isBuyNow: false,
                  orderId: paymentResp.orderID,
                  onError: onError,
                  onSuccess: onSuccess,
                  onPaymentFailure: onPaymentFailure);
            }
          }
        } else {

          GoogleAnalayticsClass.updateGoogleAnalaytics(
              StringConstants.codPayment, {});
          isOnlinePayment.value = true;
          orderSucess(
              isBuyNow: isBuyNow,
              orderId: paymentResp.orderID,
              onError: onError,
              onSuccess: onSuccess);
          CustomLogger.debug("placed order completed at : ${DateTime.now()}");
        }
        initateOrder.value = false;
      } else {
        onError(orderResp.message);
        initateOrder.value = false;
      }
    } catch (e) {
      onError(e.toString());
      CustomLogger.error(e);
      initateOrder.value = false;
    }
  }

  Future<void> updateOrderStatus(
      {required int orderId, required statusId, required String module}) async {
    try {
      CustomLogger.debug(
          "order status updating for order ID : $orderId ---> status ID : $statusId");
      final response = await orderRepo.updateOrderStatus(
          orderId: orderId,
          statusId: statusId,
          module: Routes.orderConfirmPage);

      CustomLogger.debug(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> checkOnlinePayment() async {
    CustomLogger.info("<<<---CHECKING ONLINE STATUS  ---->>>>");
    final MainPageController mainPageController = Get.find();
    final MemberController memberController = Get.find();
    if (memberController.member == null) {
      return;
    }
    if (mainPageController.onlinePaymentType != OnlinePaymentType.fetch) {
      return;
    }

    try {
      final response = await cartRepo.checkOnlinePaymentAvailabe();
      if (response.statusCode == 200) {
        final resp = response.data ?? false;
        isOnlinePayment.value = resp;
        if (resp) {
          mainPageController.onlinePaymentType = OnlinePaymentType.yes;
        } else {
          mainPageController.onlinePaymentType = OnlinePaymentType.no;
        }
      }

      CustomLogger.debug(response.data);
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<double> getShipRocketCost(
      {required int startPin,
      required int destPin,
      required Function onError}) async {
    double amount = 0;
    try {
      final ShipRocketApi shipRocketApi = Get.find();
      final response = await shipRocketApi.getCheckServiceability(
          startPin, destPin, isOnlinePayment.value);
      if (response != null) {
        etd.value = response.etd;
        amount = (response.freightCharge + response.codCharge).toPrecision(2);
      }
    } catch (e) {
      CustomLogger.error(e);
      onError(e);
    }
    return amount;
  }

  Future<bool> getStockInfo({required Function onError}) async {
    try {
      bool isStockUpdated = false;
      final priceList = _cartItems.map((e) => e.priceId).join(", ");
      final response = await cartRepo.getCartStock(priceList);
      if (response.statusCode == 200) {
        final stockList = (response.data as List)
            .map((v) => StockVerifyModel.fromJson(Map<String, int>.from(v)))
            .toList();
        _cartItems.asMap().forEach((index, item) {
          final stockInfo = stockList
                  .firstWhereOrNull((stock) => stock.priceID == item.priceId)
                  ?.stock ??
              0;
          if (item.stock > stockInfo) {
            _cartItems[index] = SelectedCartItemsModel(
                priceId: item.priceId,
                productId: item.productId,
                stock: stockInfo);
            isStockUpdated = true;
          }
        });

        // await storeCartData();
        if (isStockUpdated) { 
          onError("stock info has updated. please re check and proceed further");
        }
      } else {
        isStockUpdated = true;
        onError(response.message);
      }
      return isStockUpdated;
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
      return false;
    }
  }


  void resetController() {
    _cartItems.value = [];
    shippingCost.value = 0;
    deliveryChannelID = 0;
    deliveryInstructions = "";
  }
}
