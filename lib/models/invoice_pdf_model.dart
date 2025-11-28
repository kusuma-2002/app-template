// import 'package:new_big_boss/models/invoice_data_model.dart';

import 'invoice_data_model.dart';

/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// Invoice model class containing info,store,customer,items,amount properties.

/// Modifications:
///
///



class Invoice {
  final InvoiceInfo info;
  final StoreModel store;
  final Customer customer;
  final List<InvoiceItems> items;
  final CalculateAmount amount;

  const Invoice(
      {required this.info,
      required this.store,
      required this.customer,
      required this.items,
      required this.amount});
}

class InvoiceInfo {
  final String orderNo;
  final String invoiceNo;
  final String date;
  final String paymentId;
  final String paymentType;

  const InvoiceInfo(
      {required this.orderNo,
      required this.invoiceNo,
      required this.date,
      required this.paymentType,
      required this.paymentId});
}

class Customer {
  final String name;
  final String address;
  final String state;
  final String zipcode;
  final String gstIn;
  final String receiverName;
  final String receiverMobileNo;

  const Customer({
    required this.name,
    required this.address,
    required this.zipcode,
    required this.state,
    required this.gstIn,
    required this.receiverName,
    required this.receiverMobileNo,
  });
}

class StoreModel {
  final String name;
  final String address;
  final String city;
  final String zipcode;
  final String state;
  final String pan;
  final String gstIn;

  const StoreModel({
    required this.name,
    required this.address,
    required this.city,
    required this.zipcode,
    required this.state,
    required this.pan,
    required this.gstIn,
  });
}


class CalculateAmount {
  final double subtotal;
  final double totalGst;
  final double shippingCost;
  final double total;
  final double roundOffAmount;

  const CalculateAmount({
    required this.subtotal,
    required this.totalGst,
    required this.shippingCost,
    required this.total,
    required this.roundOffAmount,
  });
}
