// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
//The ReturnPolicy class outlines the conditions for returning a product, such as damage, wrong size, or delivery delays.
// It also includes details like maximum return days, media requirements (image/video), and optional remarks.

// Modifications:




class ReturnPolicy {
  ReturnPolicy({
    required this.memberID,
    required this.maxReturnDays,
    required this.isProductDamaged,
    required this.isWrongSize,
    required this.isDeliveryDelay,
    required this.isOthers,
    required this.isImage,
    required this.isVideo,
    required this.remarks,
  });
  late final int memberID;
  late final int maxReturnDays;
  late final bool isProductDamaged;
  late final bool isWrongSize;
  late final bool isDeliveryDelay;
  late final bool isOthers;
  late final bool isImage;
  late final bool isVideo;
  late final String remarks;
  
  ReturnPolicy.fromJson(Map<String, dynamic> json){
    memberID = json['memberID'];
    maxReturnDays = json['maxReturnDays'];
    isProductDamaged = json['isProductDamaged'];
    isWrongSize = json['isWrongSize'];
    isDeliveryDelay = json['isDeliveryDelay'];
    isOthers = json['isOthers'];
    isImage = json['isImage'];
    isVideo = json['isVideo'];
    remarks = json['remarks'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
   data['memberID'] = memberID;
   data['maxReturnDays'] = maxReturnDays;
   data['isProductDamaged'] = isProductDamaged;
   data['isWrongSize'] = isWrongSize;
   data['isDeliveryDelay'] = isDeliveryDelay;
   data['isOthers'] = isOthers;
   data['isImage'] = isImage;
   data['isVideo'] = isVideo;
   data['remarks'] = remarks;
    return data;
  }
}