// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The AppSettingsModel class holds app details like name, description, and store IDs.
// It can convert this information to and from JSON.

// Modifications:



class AppSettingsModel {
  AppSettingsModel({
    required this.userID,
    required this.appName,
    required this.description,
    required this.logo,
    required this.playStoreID,
    required this.appStoreID,
  });
  late final int userID;
  late final String appName;
  late final String description;
  late final String logo;
  late final String playStoreID;
  late final String appStoreID;
  
  AppSettingsModel.fromJson(Map<String, dynamic> json){
    userID = json['userID'] ;
    appName = json['appName'] ?? "";
    description = json['description'] ?? "";
    logo = json['logo'] ?? "";
    playStoreID = json['playStoreID'] ?? "";
    appStoreID = json['appStoreID'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['appName'] = appName;
    data['description'] = description;
    data['playStoreID'] = playStoreID;
    data['appStoreID'] = appStoreID;
    return data;
  }
}

