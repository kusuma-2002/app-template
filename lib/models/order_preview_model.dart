// class OrderPreviewModel {
//   late final int orderID;
//   late final String orderNo;
//   late final int orderStatus;
//   late final String orderStatusDescription;
//   late final int productID;
//   late final String productDescription;
//   late final String imageName;
//   late final String orderDate;

//   OrderPreviewModel(
//       {required this.orderID,
//       required this.orderNo,
//       required this.orderStatus,
//       required this.orderStatusDescription,
//       required this.productID,
//       required this.productDescription,
//       required this.imageName,
//       required this.orderDate});

//   OrderPreviewModel.fromJson(Map<String, dynamic> json) {
//     orderID = json['orderID'] ?? 0;
//     orderNo = json['orderNo'] ?? "";
//     orderStatus = json['orderStatus'] ?? 0;
//     orderStatusDescription = json['orderStatusDescription'] ?? "";
//     productID = json['productID'] ?? 0;
//     productDescription = json['productDescription'] ?? "";
//     imageName = json['imageName'] ?? "";
//     orderDate = json['orderDate'] ?? "";
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'orderID': orderID,
//       'orderNo': orderNo,
//       'orderStatus': orderStatus,
//       'orderStatusDescription': orderStatusDescription,
//       'productID': productID,
//       'productDescription': productDescription,
//       'imageName': imageName,
//       'orderDate': orderDate
//     };
//   }
// }

// import 'package:new_big_boss/constants/enum.dart';
// import 'package:new_big_boss/constants/string_constants.dart';
// import 'package:new_big_boss/utils/mini_func.dart';

import '../constants/enum.dart';
import '../constants/string_constants.dart';
import '../utils/mini_func.dart';

class OrderPreviewModel {
  OrderPreviewModel(
      {required this.orderID,
      required this.orderNo,
      required this.orderDate,
      required this.orderStatus,
      required this.orderStatusDescription,
      required this.productID,
      required this.productDescription,
      required this.imageName,
      required this.estimatedDeliveryDate,
      required this.size,
      required this.quantity,
      required this.discountPrice,
      required this.actualPrice,
      required this.orderStatusGroup});
  late final int orderID;
  late final String orderNo;
  late final String orderDate;
  late final int orderStatus;
  late final String orderStatusDescription;
  late final int productID;
  late final String productDescription;
  late final String imageName;
  late final String estimatedDeliveryDate;
  late final String size;
  late final int quantity;
  late final double discountPrice;
  late final double actualPrice;
  late final OrderTypes orderStatusGroup;

  OrderPreviewModel.fromJson(Map<String, dynamic> json) {
    orderID = json['orderID'] ?? 0;
    orderNo = json['orderNo'] ?? "";
    orderDate = json['orderDate'] ?? "";
    orderStatus = json['orderStatus'] ?? 0;
    orderStatusDescription = json['orderStatusDescription'] ?? "";
    productID = json['productID'] ?? 0;
    productDescription = json['productDescription'] ?? "";
    imageName = json['imageName'] ?? "";
    estimatedDeliveryDate = json['estimatedDeliveryDate'] ?? "";
    size = json['size'] ?? "";
    quantity = json['quantity'] ?? 0;
    discountPrice = json['discountPrice'] ?? 0;
    actualPrice = json['actualPrice'] ?? 0;
    orderStatusGroup = getOrderStatus(
        json["orderStatusGroup"] ?? StringConstants.currentStausGRP);
  }

  Map<String, dynamic> toJson() {
    return {
      'orderID': orderID,
      'orderNo': orderNo,
      'orderDate': orderDate,
      'orderStatus': orderStatus,
      'orderStatusDescription': orderStatusDescription,
      'productID': productID,
      'productDescription': productDescription,
      'imageName': imageName,
      'estimatedDeliveryDate': estimatedDeliveryDate,
      'size': size,
      'quantity': quantity,
      'discountPrice': discountPrice,
      'actualPrice': actualPrice,
      "orderStatusGroup": orderStatusGroup.name.toString()
    };
  }
}
