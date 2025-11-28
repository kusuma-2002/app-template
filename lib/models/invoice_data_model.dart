// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The InvoiceDataModel class stores information about an invoice, like the order details, customer, seller, and payment. 
// It stores details for each item in the invoice, such as quantity, price, and taxes.

// Modifications:




class InvoiceDataModel {
  InvoiceDataModel({
    required this.invoiceNo,
    required this.orderNo,
    required this.orderDate,
    required this.sellerID,
    required this.memberID,
    required this.invoiceAmount,
    required this.taxAmount,
    required this.totalAmount,
    required this.companyName,
    required this.companyAddress1,
    required this.companyAddress2,
    required this.companyState,
    required this.companyZipCode,
    required this.customerName,
    required this.customerAddress1,
    required this.customerAddress2,
    required this.customerState,
    required this.customerZipCode,
    required this.deliveryCost,
    required this.deliveryGST,
    required this.deliveryGSTPercent,
    required this.sellerGSTIN,
    required this.sellerPAN,
    required this.memberGSTIN,
    required this.memberPAN,
    required this.paymentType,
    required this.receiverName,
    required this.receiverMobileNo,
    required this.paymentReference,
    required this.invoiceItems,
    required this.roundOffAmount,
    required this.subTotal,
    required this.grandTotal,
  });
  late final String invoiceNo;
  late final String orderNo;
  late final String orderDate;
  late final int sellerID;
  late final int memberID;
  late final double invoiceAmount;
  late final double taxAmount;
  late final double totalAmount;
  late final String companyName;
  late final String companyAddress1;
  late final String companyAddress2;
  late final String companyState;
  late final String companyZipCode;
  late final String customerName;
  late final String customerAddress1;
  late final String customerAddress2;
  late final String customerState;
  late final String customerZipCode;
  late final double deliveryCost;
  late final double deliveryGST;
  late final double deliveryGSTPercent;
  late final String sellerGSTIN;
  late final String memberGSTIN;
  late final String memberPAN;
  late final String sellerPAN;
  late final String paymentType;
  late final String receiverName;
  late final String receiverMobileNo;
  late final String paymentReference;
  late final double roundOffAmount;
  late final double subTotal;
  late final double grandTotal;
  late final List<InvoiceItems> invoiceItems;
  
  InvoiceDataModel.fromJson(Map<String, dynamic> json){
    invoiceNo = json['invoiceNo'] ?? "";
    orderNo = json['orderNo'] ?? "";
    orderDate = json['orderDate'] ?? "";
    sellerID = json['sellerID'];
    memberID = json['memberID'];
    invoiceAmount = json['invoiceAmount'] ?? 0.0;
    taxAmount = json['taxAmount'] ?? 0.0;
    totalAmount = json['totalAmount'] ?? 0.0;
    companyName = json['companyName'] ?? "";
    companyAddress1 = json['companyAddress1'] ?? "";
    companyAddress2 = json['companyAddress2'] ?? "";
    companyState = json['companyState'] ?? "";
    companyZipCode = json['companyZipCode'] ?? "";
    customerName = json['customerName'] ?? "";
    customerAddress1 = json['customerAddress1'] ?? "";
    customerAddress2 = json['customerAddress2'] ?? "";
    customerState = json['customerState'] ?? "";
    customerZipCode = json['customerZipCode'] ?? "";
    deliveryCost = json['deliveryCost'];
    deliveryGST = json['deliveryGST'];
    deliveryGSTPercent = json['deliveryGSTPercent'] ?? 0.0;
    sellerGSTIN = json['sellerGSTIN'] ?? "";
    sellerPAN = json['sellerPAN'] ?? "";
    memberGSTIN = json['memberGSTIN'] ?? "";
    receiverMobileNo = json['receiverMobileNo'] ?? "";
    receiverName = json['receiverName'] ?? "";
    memberPAN = json['memberPAN'] ?? "";
    paymentType = json['paymentType'] ?? ""; 
    paymentReference = json['paymentReference'] ?? ""; 
    roundOffAmount = json['roundOffAmount'] ?? 0; 
    subTotal = json['subTotal'] ?? 0; 
    grandTotal = json['grandTotal'] ?? 0; 
    invoiceItems = List.from(json['invoiceItems']).map((e)=>InvoiceItems.fromJson(e)).toList();
  }

}

class InvoiceItems {
  InvoiceItems({
    required this.productID,
    required this.quantity,
    required this.unitPrice,
    required this.taxAmount,
    required this.sellingAmount,
    required this.productName,
    required this.description,
    required this.brand,
    required this.discountAmount,
    required this.discountPrice,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.cgstPercent,
    required this.sgstPercent,
    required this.igstPercent,
    required this.hsnCode,
    required this.discountTypeDescription,
  });
  late final String productID;
  late final int quantity;
  late final double unitPrice;
  late final double taxAmount;
  late final double cgst;
  late final double sgst;
  late final double igst;
  late final double sellingAmount;
  late final double sellingPrice;
  late final String productName;
  late final String description;
  late final String brand;
  late final double discountAmount;
  late final double discountPrice;
  late final double cgstPercent;
  late final double sgstPercent;
  late final double igstPercent;
  late final String hsnCode;
  late final String discountTypeDescription;
  
  InvoiceItems.fromJson(Map<String, dynamic> json){
    productID = json['productID'];
    quantity = json['quantity'];
    unitPrice = json['unitPrice'];
    taxAmount = json['taxAmount'];
    cgst = json['cgst'];
    sgst = json['sgst'];
    igst = json['igst'];
    sellingAmount = json['sellingAmount'];
    sellingPrice = json['sellingPrice'];
    productName = json['productName'];
    description = json['description'];
    brand = json['brand'] ?? "";
    discountAmount = json['discountAmount'];
    discountPrice = json['discountPrice'];
    cgstPercent = json['cgstPercent'] ?? 0;
    sgstPercent = json['sgstPercent'] ?? 0 ;
    igstPercent = json['igstPercent'] ?? 0;
    hsnCode = json['hsnCode'] ?? "";
    discountTypeDescription = json['discountTypeDescription'] ?? ""; 
  }


}

