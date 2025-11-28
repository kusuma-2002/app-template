// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The TrackingDataModel class contains shipment tracking details, including status, activities, and tracking URL.
// It also stores information like expected delivery date and shipment status, with options for handling different data sources like Delhivery.

// Modifications:





class TrackingDataModel {
  TrackingDataModel({
    required this.trackStatus,
    required this.shipmentStatus,
    required this.shipmentTrack,
    required this.shipmentTrackActivities,
    required this.trackUrl,
    // required this.etd,
  });
  late final int trackStatus;
  late final int? shipmentStatus;
  late final List<TrackingStatusModel>? shipmentTrack;
  late final List<TrackingInfoModel>? shipmentTrackActivities;
  late final String? trackUrl;
  late final String? etd;
  // late final String? error;
  
  TrackingDataModel.fromJson(Map<String, dynamic> json){
    trackStatus = json['track_status'];
    shipmentStatus = json['shipment_status'];
    shipmentTrack = json['shipment_track'] == null ? null : List.from(json['shipment_track']).map((e)=>TrackingStatusModel.fromJson(e)).toList();
    shipmentTrackActivities =json['shipment_track_activities']  == null ? null : List.from(json['shipment_track_activities']).map((e)=>TrackingInfoModel.fromJson(e)).toList();
    trackUrl = json['track_url'];
    etd = json['etd'];
    // error = json['error'];
  }

  TrackingDataModel.fromDelhivery(Map<String, dynamic> json){
    trackStatus = 1;
    shipmentStatus =  1;//json['Status']['Status'];
    shipmentTrack = [TrackingStatusModel.fromDelhivery(json)];
    shipmentTrackActivities =json['Scans']  == null ? null : List.from(json['Scans']).map((e)=>TrackingInfoModel.fromDelhivery(e['ScanDetail'])).toList();
    trackUrl = null;
    etd = json['DeliveryDate'] ?? json['ExpectedDeliveryDate'];
    // error = json['error'];
  }


}


class TrackingStatusModel {
  TrackingStatusModel({
    // required this.id,
    // required this.awbCode,
    // required this.shipmentId,
    required this.orderId,
    required  this.pickupDate,
     required this.deliveredDate,
    // required this.weight,
    // required this.packages,
    required this.currentStatus,
    // required this.deliveredTo,
    required this.destination,
    required this.consigneeName,
    required this.origin,
    // required this.courierAgentDetails,
    required this.courierName,
    // required this.edd,
    // required this.pod,
    // required this.podStatus,
    // required this.rtoDeliveredDate,
  });
  late final int id;
  late final String awbCode;
  late final int shipmentId;
  late final int orderId;
  late final String pickupDate;
  late final String deliveredDate;
  late final String weight;
  // late final int packages;
  late final String currentStatus;
  // late final String deliveredTo;
  late final String destination;
  late final String consigneeName;
  late final String origin;
  // late final String courierAgentDetails;
  late final String courierName;
  // late final String edd;
  // late final String pod;
  // late final String podStatus;
  // late final String rtoDeliveredDate;
  
  TrackingStatusModel.fromJson(Map<String, dynamic> json){
    // id = json['id'];
    awbCode = json['awb_code'];
    // shipmentId = json['shipment_id'];
    orderId = json['order_id'];
    pickupDate = json['pickup_date'] ?? ""  ;
    deliveredDate = json['delivered_date']  ?? "" ;
    weight = json['weight'];
    // packages = json['packages'] ;
    currentStatus = json['current_status'];
    // deliveredTo = json['delivered_to'];
    destination = json['consignee_name']; //json['destination'];
    consigneeName = json['consignee_name'];
    origin = json['origin'];
    // courierAgentDetails = json["courier_agent_details"]  ?? "";
    courierName = json['courier_name'];
    // edd = json['edd']  ?? "";
    // pod = json['pod']  ?? "";
    // podStatus = json['pod_status']  ?? "";
    // rtoDeliveredDate = json['rto_delivered_date']  ?? "";
  }

  TrackingStatusModel.fromDelhivery(Map<String, dynamic> json){

    // id = 12; //json['ReferenceNo'];
    awbCode = json['AWB'];
    // shipmentId =12313; //json['AWB'];
    // orderId = 12312312; //json['ReferenceNo'];
    pickupDate = json['PickedupDate'] ?? ""  ;
    deliveredDate = json['DeliveryDate']  ?? "" ;
    // weight = json['PickedupDate'];
    // packages = json['packages'] ;
    currentStatus = json['Status']['Status'] ?? "";
    // deliveredTo = json['Address1'];
    destination = json['Consignee']['Name'] ?? "";
    consigneeName = json['Consignee']['Name'] ?? "";
    origin = json['Origin'];
    // courierAgentDetails = json["courier_agent_details"]  ?? "";
    courierName = "Delhivery";
    // edd = json['edd']  ?? "";
    // pod = json['pod']  ?? "";
    // podStatus = json['pod_status']  ?? "";
    // rtoDeliveredDate = json['rto_delivered_date']  ?? "";
  }

}

class TrackingInfoModel {
  TrackingInfoModel({
    required this.date,
    required this.status,
    required this.activity,
    required this.location,
  });
  late final String date;
  late final String status;
  late final String activity;
  late final String location;
  
  TrackingInfoModel.fromJson(Map<String, dynamic> json){
    date = json['date'];
    status = json['status'];
    activity = json['activity'];
    location = json['location'];
  }

  TrackingInfoModel.fromDelhivery(Map<String, dynamic> json){
    date = json['StatusDateTime'];
    status = json['Scan'];
    activity = json['Instructions'];
    location = json['ScannedLocation'];
  }
}