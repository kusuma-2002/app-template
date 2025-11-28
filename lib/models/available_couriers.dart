// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The AvailableCouriers class stores details about a courier service, such as the company ID, name, estimated delivery time, and charges. 
// It also includes a method to convert this information from JSON format.

// Modifications:




class AvailableCouriers {
  AvailableCouriers({
    required this.courierCompanyId,
    required this.courierName,
    required this.estimatedDeliveryDays,
    required this.etd,
    required this.freightCharge,
    required this.codCharge,
  });
     late final int courierCompanyId;
    late final String courierName;
    late final String estimatedDeliveryDays;
    late final String etd;
    late final double freightCharge;
    late final double codCharge;
  
  AvailableCouriers.fromJson(Map<String, dynamic> json){
    courierCompanyId = json['courier_company_id'];
    courierName = json['courier_name'];
    estimatedDeliveryDays = json['estimated_delivery_days'];
    etd = json['etd'];
    freightCharge =  double.parse(json['freight_charge'].toString());  //num.parse(json['freight_charge'].toString()).toDouble(); 
    codCharge = double.parse(json['cod_charges'].toString());
  }

}