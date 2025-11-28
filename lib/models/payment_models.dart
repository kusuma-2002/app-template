// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The PaymentInitModel class holds payment initialization details such as the access key, order number, error message, and order ID.
// It helps process payment-related data and supports JSON conversion.

// Modifications:




class PaymentInitModel {
  PaymentInitModel({
    required this.accessKey,
    required this.orderNo,
    required this.errorMsg,
    required this.orderID,
  });
  late final String accessKey;
  late final String orderNo;
  late final String errorMsg;
  late final int orderID;
  
  PaymentInitModel.fromJson(Map<String, dynamic> json){
    accessKey = json['accessKey'] ;
    orderNo = json['orderNo'] ?? "";
    errorMsg = json['errorMsg'] ?? "";
    orderID = json['orderID'] ?? 0;
  }
}