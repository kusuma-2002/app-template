// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The BannerModel class holds details about a banner, like its name, image, type, and dates. 
// It stores information about a clicked banner, such as its image and type.

// Modifications:




class BannerModel {
  BannerModel({
    required this.bannerID,
    required this.bannerName,
    required this.imageName,
    required this.bannerType,
    required this.startDate,
    required this.endDate,
    required this.isCancel,
  });
  late final int bannerID;
  late final String bannerName;
  late final String imageName;
  late final int bannerType;
  late final String startDate;
  late final String endDate;
  late final bool isCancel;
  
  BannerModel.fromJson(Map<String, dynamic> json){
    bannerID = json['bannerID'];
    bannerName = json['bannerName'] ?? "";
    imageName = json['imageName'];
    bannerType = json['bannerType'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    isCancel = json['isCancel'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['bannerID'] = bannerID;
    data['bannerName'] = bannerName;
    data['imageName'] = imageName;
    data['bannerType'] = bannerType;
    data['startDate'] = startDate;
    data['endDate'] = endDate;
    data['isCancel'] = isCancel;
    return data;
  }
}

enum ClickType { newArrival , sale , none }

class BannerClickModel {
  BannerClickModel({
    required this.imageName,
    required this.bannerType,
  });

  late final String imageName;
  late final ClickType bannerType;
  
 

}

