// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The OrderController handles tasks related to orders, like getting order details, updating their status, tracking shipments, and canceling orders.
// It organizes orders into different groups like current, completed, and canceled.

// Modifications:

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/controller/member_controller.dart';
// import 'package:new_big_boss/utils/mini_func.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../constants/enum.dart';
import '../constants/num_constants.dart';
import '../constants/string_constants.dart';
import '../utils/custom_logger.dart';
import '../data/api/dhelivery_api.dart';
import '../data/api/shiprocket_api.dart';
import '../data/repositories/cart_repo.dart';
import '../data/repositories/lookup_repo.dart';
import '../data/repositories/order_repo.dart';
import '../utils/pdf_func.dart';
import '../models/invoice_data_model.dart';
import '../models/order_history_model.dart';
import '../models/order_info_model.dart';
import '../models/order_preview_model.dart';
import '../models/order_summary.dart';
import '../utils/routes.dart';
import '../models/tracking_data_model.dart';
import 'member_controller.dart';

class OrderController extends GetxController implements GetxService {
  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;
  final TextEditingController searchController = TextEditingController();
  String? _lastSearchQuery;

  final OrderRepository orderRepo = OrderRepository();
  final ShipRocketApi shipRocketApi = Get.find();
  final DheliveryApi _delhiveryApi = Get.find();
  final RxBool _hasMoreOrders = true.obs;
  bool get hasMoreOrders => _hasMoreOrders.value;

  OrderInfoModel? orderInfo;
  String? awbCode;
  RxString searchQuery = "".obs;
  RxInt pageNo = 1.obs;
  ORDERSTATUS orderstatus = ORDERSTATUS.waiting;

  void resetOrderState() {
    pageNo.value = 1;
    _hasMoreOrders.value = true;
    _filterOrderList.value = [];
    _selectedStatuses.value = [];
    searchQuery.value = "";
    orderInfo = null;
    awbCode = null;
  }

  void resetSearchState() {
    pageNo.value = 1;
    _hasMoreOrders.value = true;
    _filterOrderList.value = [];
    searchQuery.value = "";
  }

  void resetOrderFilters() {
    pageNo.value = 1;
    _hasMoreOrders.value = true;
    _filterOrderList.value = [];
    _selectedStatuses.value = [];
    orderInfo = null;
    awbCode = null;
  }

  // final RxList<OrderSummary> _ordersList = <OrderSummary>[].obs;
  // List<OrderSummary> get ordersList => _ordersList;

  // List<OrderSummary> get getCurrentOrders => _ordersList.where((order) => NumConstants.currentStatusList.contains(order.orderStatus)).toList();
  // List<OrderSummary> get getCompletedOrders => _ordersList.where((order) => NumConstants.completeStatusList.contains(order.orderStatus) ).toList();
  // List<OrderSummary> get getReturnedOrders => _ordersList.where((order) => NumConstants.returnStatusList.contains(order.orderStatus)  ).toList();
  // List<OrderSummary> get getCancelledByVendor => _ordersList.where((order) =>order.orderStatus == NumConstants.orderDeclineID ).toList();
  // List<OrderSummary> get getCancelledByUser => _ordersList.where((order) => NumConstants.cancelStatusList.contains(order.orderStatus) ).toList();

  final RxBool _isCurrentEnd = false.obs;
  bool get isCurrentEnd => _isCurrentEnd.value;
  final RxList<OrderSummary> _currentOrders = <OrderSummary>[].obs;
  List<OrderSummary> get getCurrentOrders => _currentOrders;

  final RxBool _isCompletedEnd = false.obs;
  bool get isCompletedEnd => _isCompletedEnd.value;
  final RxList<OrderSummary> _completedOrders = <OrderSummary>[].obs;
  List<OrderSummary> get getCompletedOrders => _completedOrders;

  final RxBool _isReturnEnd = false.obs;
  bool get isReturnEnd => _isReturnEnd.value;
  final RxList<OrderSummary> _returnedOrders = <OrderSummary>[].obs;
  List<OrderSummary> get getReturnedOrders => _returnedOrders;

  final RxBool _isCancelEnd = false.obs;
  bool get isCancelEnd => _isCancelEnd.value;
  final RxList<OrderSummary> _cancelledByUser = <OrderSummary>[].obs;
  List<OrderSummary> get getCancelledByUser => _cancelledByUser;

  final RxBool _isDeclineEnd = false.obs;
  bool get isDeclineEnd => _isDeclineEnd.value;
  final RxList<OrderSummary> _cancelledByVendor = <OrderSummary>[].obs;
  List<OrderSummary> get getCancelledByVendor => _cancelledByVendor;

  final RxList<OrderPreviewModel> _filterOrderList = <OrderPreviewModel>[].obs;
  List<OrderPreviewModel> get getFilterOrderList => _filterOrderList;

  final RxList<OrderPreviewModel> _allOrdersList = <OrderPreviewModel>[].obs;
  List<OrderPreviewModel> get getAllOrdersList => _allOrdersList;

  final RxList<OrderTypes> _selectedStatuses = <OrderTypes>[].obs;
  List<OrderTypes> get selectedStatuses => _selectedStatuses;
  RxBool isPaginatedLoading = false.obs;

  void updateSelectedStatus(List<OrderTypes> selectedStatus) {
    _selectedStatuses.value = selectedStatus;
  }

  final RxBool canCancel = false.obs;

  final isSelectedReason = ''.obs;
  final isOtherSelected = false.obs;
  final otherReasonController = TextEditingController();

  final FormGroup cancellationForm = FormGroup({
    'selectedReason': FormControl<String>(
      validators: [Validators.required],
    ),
    'otherReason': FormControl<String>(
     validators: [
        Validators.minLength(1),
      ],
    ),
  });

  @override
  void onClose() {
    otherReasonController.dispose();
    super.onClose();
  }

  void initCancellationForm() {
    resetCancellationValues();
  }

  void resetCancellationValues() {
    isSelectedReason.value = '';
    isOtherSelected.value = false;
    otherReasonController.clear();

    cancellationForm.reset();
  }

  @override
  void onInit() {
    super.onInit();
    resetCancellationValues();
    resetFilters();
  }

  Future<void> showInvoice(
      {required int orderId,
      required Function onError,
      required Function onSuccess}) async {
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

  void resetOrderStates(OrderTypes orderType) {
    if (orderType == OrderTypes.Current) {
      _currentOrders.value = [];
      _isCurrentEnd.value = false;
    } else if (orderType == OrderTypes.Completed) {
      _completedOrders.value = [];
      _isCompletedEnd.value = false;
    } else if (orderType == OrderTypes.Returned) {
      _returnedOrders.value = [];
      _isReturnEnd.value = false;
    } else if (orderType == OrderTypes.Cancelled) {
      _cancelledByUser.value = [];
      _isCancelEnd.value = false;
    } else if (orderType == OrderTypes.Declined) {
      _cancelledByVendor.value = [];
      _isDeclineEnd.value = false;
    }
  }

  RxString cancelReason = "".obs;

  // Future<void> getOrdersList() async {
  //   try {

  //     if(NumConstants.orderPlacedID == 0){
  //       await LookUpRepo().getOrderLookUps();
  //     }

  //     final orderSnap = await orderRepo.getOrdersList();
  //     if (orderSnap.statusCode == 200) {
  //       _ordersList.value = (orderSnap.data as List)
  //           .map((e) => OrderSummary.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  //     } else if(orderSnap.statusCode == 400 && orderSnap.message == StringConstants.noContent)  {

  //     }
  //      else{
  //       customSnackBar(title: "Something went wrong", message: orderSnap.message, error: true);
  //     }
  //   } catch (e) {
  //     customSnackBar(
  //         title: "Something went wrong", message: e.toString(), error: true);
  //   }
  // }

  void filterOrderStatus() {
    if (_selectedStatuses.isEmpty) {
      if (_lastSearchQuery != null && _lastSearchQuery!.isNotEmpty) {
        filterOrders(_lastSearchQuery!);
      } else {
        _filterOrderList.value = _allOrdersList;
      }
    } else {
      _filterOrderList.value = _allOrdersList.where((order) {
        return _selectedStatuses.contains(order.orderStatusGroup);
      }).toList();
    }
    if (_lastSearchQuery != null && _lastSearchQuery!.isNotEmpty) {
      filterOrders(_lastSearchQuery!);
    }
    update(["order-list"]);
  }

  Color getStatusColor(OrderTypes status, ThemeData theme) {
    if (status == OrderTypes.Current) {
      return const Color.fromARGB(255, 131, 133, 134);
    } else if (status == OrderTypes.Completed) {
      return const Color.fromRGBO(7, 148, 85, 1);
    } else if (status == OrderTypes.Cancelled) {
      return const Color.fromRGBO(217, 45, 32, 1);
    } else if (status == OrderTypes.Returned) {
      return const Color.fromRGBO(156, 39, 176, 1);
    } else if (status == OrderTypes.Declined) {
      return const Color.fromRGBO(255, 152, 0, 1);
    }
    return theme.brightness == Brightness.light
        ? const Color.fromRGBO(0, 0, 0, 1)
        : Colors.white;
  }

  void filterOrders(String val) {
    // TODO : NEED TO CHECK
    _lastSearchQuery = val.trim().toLowerCase();
    List<String> searchQuery = _lastSearchQuery!.split(RegExp(r'\s+'));

    _filterOrderList.value = _allOrdersList.where((order) {
      String orderNo = order.orderNo.toLowerCase();
      String prodDescription = order.productDescription.toLowerCase();
      String orderStatusText = order.orderStatusGroup.name.toLowerCase();

      bool matchesSearch = searchQuery.isEmpty ||
          searchQuery.every((query) =>
              orderNo.contains(query) ||
              prodDescription.contains(query) ||
              orderStatusText.contains(query));

      bool matchesStatus = _selectedStatuses.isEmpty ||
          _selectedStatuses.contains(order.orderStatusGroup);

      return matchesSearch && matchesStatus;
    }).toList();

    update();
  }

  // @override
  // void onInit() {
  //   super.onInit();
  //   resetFilters();
  // }

  void resetFilters() {
    _selectedStatuses.clear();
    _allOrdersList.clear();
    _lastSearchQuery = '';

    update();
  }

  Future<void> getAllOrderList({required Function onError}) async {
    _lastSearchQuery = '';
    String currentSearchQuery = searchController.text.trim().toLowerCase();
    _isLoading.value = true;
    _allOrdersList.clear();
    _selectedStatuses.clear();
    final MemberController memberController = Get.find();
    try {
      if (NumConstants.orderPlacedID == 0) {
        await LookUpRepo().getOrderLookUps();
      }

      if (memberController.member == null) {
        return;
      }

      final orderSnap = await orderRepo.getOrdersListAll();
      if ((orderSnap.statusCode == 200) ||
          (orderSnap.statusCode == 400 &&
              orderSnap.message == StringConstants.noContent)) {
        final orders = orderSnap.data == null
            ? <OrderPreviewModel>[]
            : (orderSnap.data as List)
                .map((e) {
                  final order = OrderPreviewModel.fromJson(
                      Map<String, dynamic>.from(e as Map));
                  return order;
                })
                .toList()
                .toList();
        _allOrdersList.addAll(orders);
        if (currentSearchQuery.isEmpty && _lastSearchQuery != null) {
          currentSearchQuery = _lastSearchQuery!;
        } else {
          _lastSearchQuery = currentSearchQuery;
        }
        filterOrders(currentSearchQuery);
        // _filterOrderList.value = _allOrdersList;
      }
    } catch (e) {
      onError(e.toString());
    } finally {
      _isLoading.value = false;
    }
    update();
  }

  Future<void> getPaginatedOrders(
      {required int pageNo, bool isReset = false}) async {
    // if (isReset) {
    //   resetOrderState();
    // }
    final response = await orderRepo.getPaginatedOrder(
      pageNo: pageNo,
      search: searchQuery.value,
      filterBy: selectedStatuses,
    );

    if (response.statusCode == 200 ||
        response.statusCode == 400 &&
            response.message == StringConstants.noContent) {
      final data = response.data == null
          ? <OrderPreviewModel>[]
          : (response.data as List)
              .map((e) => OrderPreviewModel.fromJson(
                  Map<String, dynamic>.from(e as Map)))
              .toList();

      if (data.length < NumConstants.orderPaginationCount) {
        _hasMoreOrders.value = false;
      }

      if (isReset) {
        _filterOrderList.value = [];
      }
      _filterOrderList.value = [..._filterOrderList, ...data];
    }
    Future.delayed(
        const Duration(milliseconds: 100), () => update(["order-list"]));
  }

  // Future<void> getPaginatedOrders(
  //     {required OrderTypes orderType,
  //     required int pageNo,
  //     required Function onError}) async {
  //   try {
  //     if (NumConstants.orderPlacedID == 0) {
  //       await LookUpRepo().getOrderLookUps();
  //     }

  //     final orderSnap =
  //         await orderRepo.getOrdersList(orderType: orderType, pageNo: pageNo);
  //     if ((orderSnap.statusCode == 200) ||
  //         (orderSnap.statusCode == 400 &&
  //             orderSnap.message == StringConstants.noContent)) {
  //       final orders = orderSnap.data == null
  //           ? <OrderSummary>[]
  //           : (orderSnap.data as List)
  //               .map((e) =>
  //                   OrderSummary.fromJson(Map<String, dynamic>.from(e as Map)))
  //               .toList()
  //               .toList();
  //       final isEnd = orders.length < NumConstants.orderPaginationCount;
  //       if (orderType == OrderTypes.Current) {
  //         _currentOrders.addAll(orders);
  //         _isCurrentEnd.value = isEnd;
  //       } else if (orderType == OrderTypes.Completed) {
  //         _completedOrders.addAll(orders);
  //         _isCompletedEnd.value = isEnd;
  //       } else if (orderType == OrderTypes.Returned) {
  //         _returnedOrders.addAll(orders);
  //         _isReturnEnd.value = isEnd;
  //       } else if (orderType == OrderTypes.Cancelled) {
  //         _cancelledByUser.addAll(orders);
  //         _isCancelEnd.value = isEnd;
  //       } else if (orderType == OrderTypes.Declined) {
  //         _cancelledByVendor.addAll(orders);
  //         _isDeclineEnd.value = isEnd;
  //       }
  //     } else if (orderSnap.statusCode == 400 &&
  //         orderSnap.message == StringConstants.noContent) {
  //     } else {
  //       onError(orderSnap.message);
  //       // customSnackBar(
  //       //     title: "Something went wrong",
  //       //     message: orderSnap.message,
  //       //     error: true);
  //     }
  //   } catch (e) {
  //     // customSnackBar(
  //     //     title: "Something went wrong", message: e.toString(), error: true);
  //     onError(message: e.toString());
  //   }
  // }

  // Future<void> getOrdersHistory() async {
  //   try {
  //     final orderSnap = await orderRepo.getOrdersList();
  //     if (orderSnap.statusCode == 200) {
  //       _ordersList.value = (orderSnap.data as List)
  //           .map((e) => OrderSummary.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  //     } else if(orderSnap.statusCode == 400 && orderSnap.message == StringConstants.noContent)  {

  //     }
  //      else{
  //       customSnackBar(title: "Something went wrong", message: orderSnap.message, error: true);
  //     }
  //   } catch (e) {
  //     customSnackBar(
  //         title: "Something went wrong", message: e.toString(), error: true);
  //   }
  // }

  Future<OrderHistoryModel?> getOrderInfo({
    required int orderId,
    required Function onError,
  }) async {
    try {
      // for notifications
      if (NumConstants.orderPlacedID == 0) {
        await LookUpRepo().getOrderLookUps();
      }

      final orderSnap = await orderRepo.getOrderInfo(orderId);
      if (orderSnap.statusCode == 200) {
        final order = OrderHistoryModel.fromJson(
            Map<String, dynamic>.from(orderSnap.data as Map));

        return order;

        // print("------------------------${order.canCancel}-----------------");
      } else if (orderSnap.statusCode == 400 &&
          orderSnap.message == StringConstants.noContent) {
      } else {
        onError(orderSnap.message);
      }
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
    }
    return null;
  }

  Future<void> getOrderPickupItems(
      {required int orderId, required Function onError}) async {
    try {
      final orderSnap = await orderRepo.getOrderPickupItems(orderId: orderId);
      if (orderSnap.statusCode == 200) {
        orderInfo =
            OrderInfoModel.fromJson(Map<String, dynamic>.from(orderSnap.data));
      }
    } catch (e) {
      onError(e.toString());
    }
  }

  // Future<void> updateOrderStatus({required int orderId , required statusId , String remarks = ""}) async {
  //   try {
  //     final orderSnap = await orderRepo.updateOrderStatus(orderId: orderId , statusId: statusId , remarks: remarks );
  //     if(orderSnap.statusCode == 200){
  //         final order = _ordersList.firstWhereOrNull((order) => order.orderID == orderId);
  //         if(order != null){
  //           order.orderStatus = statusId;
  //           _ordersList.removeWhere((order) => order.orderID == orderId);
  //           _ordersList.add(order);
  //         }
  //     }
  //     // Future.delayed(const Duration(milliseconds: 100) , () => customSnackBar(title: orderSnap.name, message: orderSnap.message, error: true) );
  //   } catch (e) {
  //     customSnackBar(title: "Something went wrong", message: e.toString(), error: true);
  //   }
  // }

  Future<void> updateOrderStatus(
      {required OrderTypes orderType,
      required int orderId,
      required int statusId,
      required String module,
      required Function onError,
      String remarks = ""}) async {
    try {
      final orderSnap = await orderRepo.updateOrderStatus(
          orderId: orderId,
          statusId: statusId,
          remarks: remarks,
          module: module);
      if (orderSnap.statusCode == 200) {
        // if (orderType == OrderTypes.Current) {
        //   final orderIndex = _currentOrders.indexWhere((order) => order.orderID == orderId);
        //   final newOrder = _currentOrders[orderIndex];
        //   newOrder.orderStatus = statusId;
        //   _currentOrders[orderIndex] = newOrder;
        // } else if (orderType == OrderTypes.Completed) {
        //   final orderIndex =
        //       _completedOrders.indexWhere((order) => order.orderID == orderId);
        //   final newOrder = _completedOrders[orderIndex];
        //   newOrder.orderStatus = statusId;
        //   _completedOrders[orderIndex] = newOrder;
        // } else if (orderType == OrderTypes.Returned) {
        //   final orderIndex =
        //       _returnedOrders.indexWhere((order) => order.orderID == orderId);
        //   final newOrder = _returnedOrders[orderIndex];
        //   newOrder.orderStatus = statusId;
        //   _returnedOrders[orderIndex] = newOrder;
        // } else if (orderType == OrderTypes.Cancelled) {
        //   _currentOrders.removeWhere((order) => order.orderID == orderId);
        //   // final orderIndex = _cancelledByUser.indexWhere((order) => order.orderID == orderId);
        //   // final newOrder = _cancelledByUser[orderIndex];
        //   // newOrder.orderStatus = statusId;
        //   // _cancelledByUser[orderIndex] = newOrder;
        // } else if (orderType == OrderTypes.Declined) {
        //   final orderIndex = _cancelledByVendor
        //       .indexWhere((order) => order.orderID == orderId);
        //   final newOrder = _cancelledByVendor[orderIndex];
        //   newOrder.orderStatus = statusId;
        //   _cancelledByVendor[orderIndex] = newOrder;
        // }
        // Future.delayed(const Duration(milliseconds: 100) , () => update(["order-list"]));
      }
      // Future.delayed(const Duration(milliseconds: 100) , () => customSnackBar(title: orderSnap.name, message: orderSnap.message, error: true) );
    } catch (e) {
      CustomLogger.error(e);
      onError(e.toString());
    }
  }

  Future<TrackingDataModel?> trackOrder(
      {required int orderID,
      required bool isShipRocket,
      required int deliveryChannelId,
      required Function onError}) async {
    try {
      await getOrderPickupItems(onError: onError, orderId: orderID);
      final response = await orderRepo.trackingIDs(orderID);
      if (response.statusCode == 200) {
        if (deliveryChannelId == 0) {
          return null;
        }

        if (isShipRocket) {
          awbCode = response.data["awb"];
          if (awbCode != null) {
            final trackingData = await shipRocketApi.getTrackingData(
                awbCode: awbCode!, onError: onError);
            CustomLogger.info("tracking data -->");
            CustomLogger.info(trackingData);

            if (trackingData != null) {
              final tracData = TrackingDataModel.fromJson(
                  Map<String, dynamic>.from(trackingData));
              if (tracData.trackStatus == 0) {
                orderstatus = ORDERSTATUS.confirmed;
              } else {
                orderstatus = ORDERSTATUS.initated;
              }
              return tracData;
            }
          }
          return null;
        } else {
          final waybillNo = response.data["shipmentID"];
          if (waybillNo != null) {
            final response = await _delhiveryApi.trackDeliveryOrder(waybillNo);
            CustomLogger.info("tracking data -->");
            CustomLogger.info(response.data);

            if (response.statusCode == 200) {
              final trackData = response.data['ShipmentData'][0]['Shipment'];

              CustomLogger.debug(trackData);
              orderstatus = ORDERSTATUS.confirmed;

              return TrackingDataModel.fromDelhivery(
                  Map<String, dynamic>.from(trackData));
            }
          }
        }
      }
      orderstatus = ORDERSTATUS.waiting;
      return null;
    } catch (e) {
      onError(e.toString());
      // customSnackBar(
      //     title: "Something went wrong", message: e.toString(), error: true);
      return null;
    }
  }

  Future<void> cancelOrder(
      {required int orderId,
      required OrderHistoryModel orderHistory,
      required Function onSuccess,
      required Function onError}) async {
    try {
      // final MainPageController homePageController = Get.find();

      CustomLogger.debug(orderHistory.items.first.productID);
      CustomLogger.debug(
          "order cancel id : ${NumConstants.orderPlacedID} ${orderHistory.orderStatus}");

      if (orderHistory.orderStatus == NumConstants.orderPlacedID) {
        await updateOrderStatus(
            orderId: orderId,
            statusId: NumConstants.orderCancelledID,
            remarks: cancelReason.value,
            orderType: OrderTypes.Cancelled,
            module: Routes.orderCancelPage,
            onError: onError);
        onSuccess();
        // Get.offUntil( GetPageRoute(page: () => CancelSuccessPage(order: orderHistory)), (route) => route.isFirst);
      } else {
        // TODO : NEED TO CHECK FOR CANCEL REQUEST
        // final response = await orderRepo.trackingIDs(orderId);
        // if (response.statusCode == 200) {
        //   if (orderHistory.deliveryChannel == NumConstants.delhiveryChannelID) {
        //     final cancelStatus =
        //         await _delhiveryApi.cancelOrder(response.data["shipmentID"]);
        //     if (cancelStatus.statusCode == 200) {
        //       await updateOrderStatus(
        //           orderId: orderId,
        //           statusId: NumConstants.orderCancelRequestID,
        //           remarks: cancelReason.value,
        //           orderType: OrderTypes.Cancelled,
        //           module: Routes.orderCancelPage,
        //           onError: onError);
        //       onSuccess();
        //     }
        //   } else {
        //     final isCancelled = await orderRepo.cancelOrder(
        //         orderId: orderId,
        //         awbCode: response.data["courierRefID"],
        //         onError: onError);
        //     if (isCancelled) {
        //       await updateOrderStatus(
        //           orderId: orderId,
        //           statusId: NumConstants.orderCancelRequestID,
        //           remarks: cancelReason.value,
        //           orderType: OrderTypes.Cancelled,
        //           module: Routes.orderCancelPage,
        //           onError: onError);
        //       onSuccess();
        //     }
        //   }
        // }

        // if(orderSnap.statusCode == 200){
        //     final order = _ordersList.firstWhere((order) => order.orderID == orderId);
        //     order.orderStatus =  NumConstants.orderCancelledID ;
        //     _ordersList.removeWhere((order) => order.orderID == orderId);
        //     _ordersList.add(order);
        //       homePageController.setCurrentIndex = 1;
        //     await Future.delayed(const Duration(microseconds: 500),
        //         () => Get.until((route) => route.isFirst));
        // }
      }
    } catch (e) {
      CustomLogger.error(e);
      // customSnackBar(
      //     title: "Something went wrong", message: e.toString(), error: true);
      onError(e.toString());
    }
  }

  //   Future<void> returnPickup({required int orderId}) async {
  //     final date = DateTime.now();
  //   try {
  //     final body = {
  //           "order_id": "R${date.millisecondsSinceEpoch}",
  //           "order_date": date.toIso8601String().split("T")[0],
  //           "pickup_customer_name": orderInfo!.billingCustomerName ,
  //           "pickup_last_name":  orderInfo!.billingLastName,
  //           "pickup_address": "Home",
  //           "pickup_address_2": "",
  //           "pickup_city": "Delhi",
  //           "pickup_state": "New Delhi",
  //           "pickup_country": "India",
  //           "pickup_pincode": 110030,
  //           "pickup_email": "deadpool@red.com",
  //           "pickup_phone": "9810363552",
  //           "pickup_isd_code": "91",
  //           "shipping_customer_name": "Jax",
  //           "shipping_last_name": "Doe",
  //           "shipping_address": "Castle",
  //           "shipping_address_2": "Bridge",
  //           "shipping_city": "Delhi",
  //           "shipping_country": "India",
  //           "shipping_pincode": 110015,
  //           "shipping_state": "New Delhi",
  //           "shipping_email": "kumar.abhishek@shiprocket.com",
  //           "shipping_isd_code": "91",
  //           "shipping_phone": 8888888888,
  //           "order_items": [
  //             {
  //             "sku": "test10",
  //             "name": "shoes",
  //             "units": 2,
  //             "selling_price": 100,
  //             "discount": 0
  //             }
  //           ],
  //           "payment_method": "COD",
  //           "total_discount": "0",
  //           "sub_total": 400,
  //           "length": 11,
  //           "breadth": 11,
  //           "height": 11,
  //           "weight": orderInfo!.,
  //           "request_pickup": true
  //           };
  //     final orderSnap = await orderRepo.cancelOrder(orderId: orderId , awbCode: awbCode!);
  //     if(orderSnap.statusCode == 200){
  //         final order = _ordersList.firstWhere((order) => order.orderID == orderId);
  //         order.orderStatus =  NumConstants.orderCancelledID ;
  //         _ordersList.removeWhere((order) => order.orderID == orderId);
  //         _ordersList.add(order);
  //     }
  //     Future.delayed(const Duration(milliseconds: 100) , () => customSnackBar(title: orderSnap.name, message: orderSnap.message, error: true) );
  //   } catch (e) {
  //     customSnackBar(title: "Something went wrong", message: e.toString(), error: true);
  //   }
  // }

  Future<bool> checkOrderCancelStatus(int orderId) async {
    try {
      final response = await orderRepo.getOrderInfo(orderId);
      if (response.statusCode == 200) {
        final orderInfo = OrderHistoryModel.fromJson(
            Map<String, dynamic>.from(response.data as Map));
        return orderInfo.canCancel;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> cancelOrderFunction(
      {required OrderHistoryModel order,
      required Function onSuccess,
      required Function onError}) async {
    try {
      final canCancel = await checkOrderCancelStatus(order.orderID);
      if (canCancel) {
        onSuccess();
      } else {
        onError("Can't we cancel this order right now");
      }
    } catch (e) {
      onError(e.toString());
    }
  }
}
