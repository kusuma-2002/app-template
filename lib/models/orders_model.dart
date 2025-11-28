// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The OrderModel class stores order details like customer info, payment, and delivery instructions.
// It also includes a list of items in the order and supports JSON conversion.

// Modifications:

// import 'package:new_big_boss/constants/num_constants.dart';

import '../constants/num_constants.dart';

class OrderModel {
  OrderModel({
    required this.orderID,
    required this.orderNo,
    required this.orderDate,
    required this.vendorID,
    required this.memberID,
    required this.addressID,
    required this.orderAmount,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    required this.currency,
    required this.paidAmount,
    required this.remarks,
    required this.deliveryInstruction,
    required this.deliveryCost,
    required this.items,
    required this.firstName,
    required this.emailID,
    required this.mobileNo,
    required this.paymentType,
    required this.isSameState,
    required this.receiverMobileNo,
    required this.receiverName,
    required this.deliveryChannel,
    required this.deliveryChannelDescription,
    required this.deviceToken,
  });
  late final int orderID;
  late final String orderNo;
  late final String orderDate;
  late final int vendorID;
  late final int memberID;
  late final int addressID;
  late final double orderAmount;
  late final double discountAmount;
  late final double taxAmount;
  late final double totalAmount;
  late final String currency;
  late final int paidAmount;
  late final String remarks;
  late final String deliveryInstruction;
  late final double deliveryCost;
  late final List<Items> items;
  late final String firstName;
  late final String emailID;
  late final String mobileNo;
  late final int paymentType;
  late final bool isSameState;
  late final String receiverName;
  late final String receiverMobileNo;
  late final int deliveryChannel;
  late final String deliveryChannelDescription;
  late final String deviceToken;

  OrderModel.fromJson(Map<String, dynamic> json) {
    orderID = json['orderID'];
    orderNo = json['orderNo'] ?? "";
    orderDate = json['orderDate'];
    memberID = json['memberID'];
    memberID = json['vendorID'];
    addressID = json['addressID'];
    orderAmount = json['orderAmount'] ?? 0.0;
    discountAmount = json['discountAmount'] ?? 0.0;
    taxAmount = json['taxAmount'] ?? 0.0;
    totalAmount = json['totalAmount'] ?? 0.0;
    currency = json['currency'] ?? "INR";
    paidAmount = json['paidAmount'] ?? 0.0;
    deliveryCost = json['deliveryCost'] ?? 0.0;
    remarks = json['remarks'] ?? "";
    deliveryInstruction = json['deliveryInstruction'] ?? "";
    items = List.from(json['items']).map((e) => Items.fromJson(e)).toList();
    firstName = json["firstName"] ?? "";
    emailID = json["emailID"] ?? "";
    mobileNo = json["mobileNo"] ?? "";
    paymentType = json["paymentType"];
    isSameState = json["isSameState"] ?? false;
    receiverName = json["receiverName"] ?? "";
    receiverMobileNo = json["receiverMobileNo"] ?? "";
    deliveryChannel =
        json["deliveryChannel"] ?? NumConstants.delhiveryChannelID;
    deliveryChannelDescription = json["deliveryChannelDescription"] ?? "";
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['orderID'] = orderID;
    data['orderNo'] = orderNo;
    data['orderDate'] = orderDate;
    data['memberID'] = memberID;
    data['vendorID'] = vendorID;
    data['addressID'] = addressID;
    data['orderAmount'] = orderAmount;
    data['discountAmount'] = discountAmount;
    data['taxAmount'] = taxAmount;
    data['totalAmount'] = totalAmount;
    data['currency'] = currency;
    data['paidAmount'] = paidAmount;
    data['remarks'] = remarks;
    data['deliveryInstruction'] = deliveryInstruction;
    data['items'] = items.map((e) => e.toJson()).toList();
    data["firstName"] = firstName;
    data["emailID"] = emailID;
    data["mobileNo"] = mobileNo;
    data["deliveryCost"] = deliveryCost;
    data["paymentType"] = paymentType;
    data["isSameState"] = isSameState;
    data["receiverName"] = receiverName;
    data["receiverMobileNo"] = receiverMobileNo;
    data["deliveryChannel"] = deliveryChannel;
    data["deliveryChannelDescription"] = deliveryChannelDescription;
    data["deviceToken"] = deviceToken;
    return data;
  }
}

class Items {
  Items({
    required this.itemID,
    required this.orderID,
    required this.productID,
    required this.sellerID,
    required this.quantity,
    required this.unitPrice,
    required this.discountType,
    required this.discountAmount,
    required this.sellingPrice,
    required this.priceID,
  });
  late final int itemID;
  late final int priceID;
  late final int orderID;
  late final int productID;
  late final int sellerID;
  late final int quantity;
  late final double unitPrice;
  late final int discountType;
  late final double discountAmount;
  late final double sellingPrice;

  Items.fromJson(Map<String, dynamic> json) {
    itemID = json['itemID'];
    priceID = json['priceID'];
    orderID = json['orderID'];
    productID = json['productID'];
    sellerID = json['sellerID'];
    quantity = json['quantity'] ?? 1;
    unitPrice = json['unitPrice'] ?? 0.0;
    discountType = json['discountType'];
    discountAmount = json['discountAmount'] ?? 0.0;
    sellingPrice = json['sellingPrice'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['itemID'] = itemID;
    data['priceID'] = priceID;
    data['orderID'] = orderID;
    data['productID'] = productID;
    data['sellerID'] = sellerID;
    data['quantity'] = quantity;
    data['unitPrice'] = unitPrice;
    data['discountType'] = discountType;
    data['discountAmount'] = discountAmount;
    data['sellingPrice'] = sellingPrice;
    return data;
  }
}
