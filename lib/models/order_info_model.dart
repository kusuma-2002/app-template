// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The OrderInfoModel holds details about an order like customer information, shipping and billing addresses, payment, and items in the order. 
//It also includes charges, discounts, and order totals.

// Modifications:




class OrderInfoModel {
  OrderInfoModel({
    required this.orderId,
    required this.orderDate,
    required this.pickupLocation,
    required this.channelId,
    required this.comment,
    required this.billingCustomerName,
    required this.billingLastName,
    required this.billingAddress,
    required this.billingAddress_2,
    required this.billingCity,
    required this.billingPincode,
    required this.billingState,
    required this.billingCountry,
    required this.billingEmail,
    required this.billingPhone,
    required this.shippingIsBilling,
    required this.shippingCustomerName,
    required this.shippingLastName,
    required this.shippingAddress,
    required this.shippingAddress_2,
    required this.shippingCity,
    required this.shippingPincode,
    required this.shippingCountry,
    required this.shippingState,
    required this.shippingEmail,
    required this.shippingPhone,
    required this.paymentMethod,
    required this.shippingCharges,
    required this.giftwrapCharges,
    required this.transactionCharges,
    required this.totalDiscount,
    required this.subTotal,
    required this.orderItems,
  });
  late final String orderId;
  late final String orderDate;
  late final String pickupLocation;
  late final String channelId;
  late final String comment;
  late final String billingCustomerName;
  late final String billingLastName;
  late final String billingAddress;
  late final String billingAddress_2;
  late final String billingCity;
  late final String billingPincode;
  late final String billingState;
  late final String billingCountry;
  late final String billingEmail;
  late final String billingPhone;
  late final bool shippingIsBilling;
  late final String shippingCustomerName;
  late final String shippingLastName;
  late final String shippingAddress;
  late final String shippingAddress_2;
  late final String shippingCity;
  late final String shippingPincode;
  late final String shippingCountry;
  late final String shippingState;
  late final String shippingEmail;
  late final String shippingPhone;
  late final String paymentMethod;
  late final double shippingCharges;
  late final double giftwrapCharges;
  late final double transactionCharges;
  late final double totalDiscount;
  late final double subTotal;
  late final List<OrderItems> orderItems;
  
  OrderInfoModel.fromJson(Map<String, dynamic> json){
    orderId = json['order_id'] ?? "";
    orderDate = json['order_date'] ?? "";
    pickupLocation = json['pickup_location'] ?? "";
    channelId = json['channel_id'] ?? "";
    comment = json['comment'] ?? "";
    billingCustomerName = json['billing_customer_name'] ?? "";
    billingLastName = json['billing_last_name'] ?? "";
    billingAddress = json['billing_address'] ?? "";
    billingAddress_2 = json['billing_address_2'] ?? "";
    billingCity = json['billing_city'] ?? "";
    billingPincode = json['billing_pincode'] ?? "";
    billingState = json['billing_state'] ?? "";
    billingCountry = json['billing_country'] ?? "";
    billingEmail = json['billing_email'] ?? "";
    billingPhone = json['billing_phone'] ?? "";
    shippingIsBilling = json['shipping_is_billing'] ?? true;
    shippingCustomerName = json['shipping_customer_name'] ?? "";
    shippingLastName = json['shipping_last_name'] ?? "";
    shippingAddress = json['shipping_address'] ?? "";
    shippingAddress_2 = json['shipping_address_2'] ?? "";
    shippingCity = json['shipping_city'] ?? "";
    shippingPincode = json['shipping_pincode'] ?? "";
    shippingCountry = json['shipping_country'] ?? "";
    shippingState = json['shipping_state'] ?? "";
    shippingEmail = json['shipping_email'] ?? "";
    shippingPhone = json['shipping_phone'] ?? "";
    paymentMethod = json['payment_method'];
    shippingCharges = json['shipping_charges'] ?? 0.0;
    giftwrapCharges = json['giftwrap_charges'] ?? 0.0;
    transactionCharges = json['transaction_charges'] ?? 0.0;
    totalDiscount = json['total_discount'] ?? 0.0;
    subTotal = json['sub_total'] ?? 0.0;
    orderItems = List.from(json['order_items']).map((e)=>OrderItems.fromJson(e)).toList();
  }

}

class OrderItems {
  OrderItems({
    required this.name,
    required this.sku,
    required this.units,
    required this.sellingPrice,
    required this.discount,
    required this.tax,
    required this.hsn,
  });
  late final String name;
  late final String sku;
  late final int units;
  late final double sellingPrice;
  late final double discount;
  late final double tax;
  late final String hsn;
  
  OrderItems.fromJson(Map<String, dynamic> json){
    name = json['name'] ?? "";
    sku = json['sku'] ?? "";
    units = json['units'] ?? 0;
    sellingPrice = json['selling_price'] ?? 0.0;
    discount = json['discount'] ?? 0.0;
    tax = json['tax'] ?? 0.0;
    hsn = json['hsn'] ?? "";
  }

}