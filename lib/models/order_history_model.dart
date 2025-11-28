// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The OrderHistoryModel class represents an order, including details like items, order status, payment, and delivery information.
//It also includes customer and product details like address, contact info, and descriptions for the ordered products.

// Modifications:

import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/constants/string_constants.dart';
import 'package:new_big_boss/utils/mini_func.dart';

class OrderHistoryModel {
  OrderHistoryModel(
      {required this.items,
      required this.orderID,
      required this.orderNo,
      required this.orderDate,
      required this.settlementDate,
      // required this.vendorID,
      // required this.memberID,
      required this.orderStatus,
      required this.orderAmount,
      required this.discountAmount,
      required this.taxAmount,
      required this.totalAmount,
      // required this.isCancel,
      // required this.isDelivered,
      required this.remarks,
      required this.deliveryInstruction,
      required this.deliveryCost,
      required this.orderStatusDescription,
      required this.firstName,
      required this.lastName,
      required this.paymentType,
      required this.paymentTypeDescription,
      required this.addressID,
      // required this.mobileNo,
      required this.zipCode,
      required this.address1,
      required this.address2,
      required this.city,
      required this.state,
      required this.country,
      required this.landmark,
      required this.alternateNo,
      // required this.productID,
      required this.productDescription,
      required this.deliveryChannel,
      required this.deliveryChannelDescription,
      required this.canCancel,
      required this.orderStatusGroup,
      
    });
  late final List<Items> items;
  late final int orderID;
  late final String orderNo;
  late final String orderDate;
  late final String settlementDate;
  // late final int vendorID;
  // late final int memberID;
  late final int orderStatus;
  late final double orderAmount;
  late final double discountAmount;
  late final double taxAmount;
  late final double totalAmount;
  // late final bool isCancel;
  // late final bool isDelivered;
  late final String remarks;
  late final String deliveryInstruction;
  late final double deliveryCost;
  late final String orderStatusDescription;
  late final String firstName;
  late final String lastName;
  late final int paymentType;
  late final String paymentTypeDescription;
  late final int addressID;
  // late final String mobileNo;
  late final String zipCode;
  late final String address1;
  late final String address2;
  late final String city;
  late final String state;
  late final String country;
  late final String landmark;
  late final String alternateNo;
  // late final int productID;
  late final String productDescription;
  late final int deliveryChannel;
  late final String deliveryChannelDescription;
  late final bool canCancel;
  late final OrderTypes orderStatusGroup;

  OrderHistoryModel.fromJson(Map<String, dynamic> json) {
    items = List.from(json['items']).map((e) => Items.fromJson(e)).toList();
    orderID = json['orderID'];
    orderNo = json['orderNo'];
    orderDate = json['orderDate'];
    settlementDate = json['settlementDate'] ?? "";
    // vendorID = json['vendorID'];
    // memberID = json['memberID'];
    orderStatus = json['orderStatus'];
    orderAmount = json['orderAmount'] is String
        ? double.parse(json['orderAmount'])
        : json['orderAmount'];
    discountAmount = json['discountAmount'];
    taxAmount = json['taxAmount'];
    totalAmount = json['totalAmount'];
    // isCancel = json['isCancel'];
    // isDelivered = json['isDelivered'];
    remarks = json['remarks'];
    deliveryInstruction = json['deliveryInstruction'];
    deliveryCost = json['deliveryCost'];
    orderStatusDescription = json['orderStatusDescription'] ?? "";
    firstName = json['firstName'];
    lastName = json['lastName'];
    paymentType = json['paymentType'];
    paymentTypeDescription = json['paymentTypeDescription'] ?? "";
    addressID = json['addressID'];
    // mobileNo = json['mobileNo'];
    zipCode = json['zipCode'];
    address1 = json['address1'];
    address2 = json['address2'];
    city = json['city'];
    state = json['state'];
    country = json['country'];
    landmark = json['landmark'];
    alternateNo = json['alternateNo'];
    // productID = json['productID'];
    productDescription = json['productDescription'] ?? "";
    deliveryChannel = json['deliveryChannel']; //?? NumConstants.delhiveryChannelID;
    deliveryChannelDescription = json['deliveryChannelDescription'];
    canCancel = json['canCancel'];
    orderStatusGroup = getOrderStatus(
        json["orderStatusGroup"] ?? StringConstants.currentStausGRP);
  }
}

class Items {
  Items({
    required this.itemID,
    // required this.orderID,
    required this.productID,
    // required this.sellerID,
    required this.quantity,
    required this.unitPrice,
    required this.discountType,
    required this.discountAmount,
    required this.sellingPrice,
    // required this.isCancel,
    // required this.isDelivered,
    // required this.deliveryID,
    // required this.deliverDate,
    // required this.createdOn,
    // required  this.modifiedOn,
    // required this.cancelBy,
    required this.priceID,
    required this.size,
    required this.price,
    required this.weight,
    required this.productDescription,
    required this.hsnCode,
    required this.color,
    required this.imageName,
  });
  late final int itemID;
  // late final int orderID;
  late final int productID;
  late final int sellerID;
  late final int quantity;
  late final double unitPrice;
  late final int discountType;
  late final double discountAmount;
  late final double sellingPrice;
  // late final bool isCancel;
  // late final bool isDelivered;
  // late final String deliveryID;
  // late final String deliverDate;
  // late final String createdOn;
  // late final String modifiedOn;
  // late final String cancelBy;
  late final int priceID;
  late final String size;
  late final double price;
  late final double weight;
  late final String productDescription;
  late final String hsnCode;
  late final String color;
  late final String imageName;

  Items.fromJson(Map<String, dynamic> json) {
    itemID = json['itemID'];
    // orderID = json['orderID']??;
    productID = json['productID'];
    // sellerID = json['sellerID'];
    quantity = json['quantity'];
    unitPrice = json['unitPrice'];
    discountType = json['discountType'];
    discountAmount = json['discountAmount'];
    sellingPrice = json['sellingPrice'];
    // isCancel = json['isCancel'];
    // isDelivered = json['isDelivered'];
    // deliveryID = json['deliveryID'] ?? "";
    // deliverDate = json['deliverDate'] ?? "";
    // createdOn = json['createdOn'];
    // modifiedOn = json['modifiedOn'] ?? "";
    // cancelBy = json['cancelBy'] ?? "";
    priceID = json['priceID'];
    size = json['size'];
    price = json['price'];
    weight = json['weight'] ?? 0;
    productDescription = json['productDescription'] ?? "";
    hsnCode = json['hsnCode'] ?? "";
    color = json['color'] ?? "";
    imageName = json['imageName'] ?? "";
  }
}

// Appify@123
