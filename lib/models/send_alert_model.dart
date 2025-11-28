// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The SendAlertModel class represents an alert with details like the service, member information, order ID, and app version.
// It is used to structure data for sending alerts within an app.

// Modifications:



class SendAlertModel {

  late final String service;
  late final int memberID;
  late final int memberTyoe;
  late final int orderID;
  late final String appVersion;
  late final String appName;

  SendAlertModel({ 
    required this.service,
    required this.memberID,
    required this.memberTyoe,
    required this.orderID,
    required this.appVersion,
    required this.appName
  });

  SendAlertModel.fromJson(Map<String, dynamic> json) {
    
    service = json['service'];
    memberID = json['memberID'];
    memberTyoe = json['memberTyoe'];
    orderID = json['orderID'];
    appVersion = json['appVersion'];
    appName =    json['appName'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['service'] = service;
    data['memberID'] = memberID;
    data['memberTyoe'] = memberTyoe;
    data['orderID'] = orderID;
    data['appVersion'] = appVersion;
    data['appName'] = appName;
    return data;
  }
}
