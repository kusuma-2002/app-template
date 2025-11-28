// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The OrderSummary class stores basic information about an order, such as the order ID, number, date, status, and total amount. 
//It provides a way to represent and retrieve these details from JSON data.

// Modifications:




class OrderSummary {
  OrderSummary({
    required this.orderID,
    required this.orderNo,
    required this.orderDate,
    required this.orderStatus,
    required this.orderAmount,
  });
  late final int orderID;
  late final String orderNo;
  late final String orderDate;
  late int orderStatus;
  late final double orderAmount;
  
  OrderSummary.fromJson(Map<String, dynamic> json){
    orderID = json['orderID'];
    orderNo = json['orderNo'];
    orderDate = json['orderDate'];
    orderStatus = json['orderStatus'];
    orderAmount = json['orderAmount'];
  }
}