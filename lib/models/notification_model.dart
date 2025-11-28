// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The NotificationModel class stores details about a notification, including sender, receiver, message, and status.
// It helps track whether the notification has been read, its event type, and associated order information.

// Modifications:




class NotificationModel {
  NotificationModel({
    required this.notificationID,
    required this.senderID,
    required this.receiverID,
    required this.notificationDate,
    required this.notificationMessage,
    required this.notificationEvent,
    required this.isRead,
    required this.notificationStatus,
    // required this.notificationTitle,
    required this.readOn,
    required this.isCancel,
    required this.orderID,
  });
  late final int notificationID;
  late final int senderID;
  late final int receiverID;
  late final String notificationDate;
  late final String notificationMessage;
  // late final String? notificationTitle;
  late final int notificationEvent;
  late  bool isRead;
  late final int notificationStatus;
  late final String readOn;
  late final bool isCancel;
  late final int orderID;
  
  NotificationModel.fromJson(Map<String, dynamic> json){
    notificationID = json['notificationID'];
    senderID = json['senderID'];
    receiverID = json['receiverID'];
    notificationDate = json['notificationDate'];
    notificationMessage = json['notificationMessage'] ?? "";
    notificationEvent = json['notificationEvent'];
    // notificationTitle = json['notificationTitle'];
    isRead = json['isRead'];
    notificationStatus = json['notificationStatus'];
    readOn = json['readOn'];
    isCancel = json['isCancel'];
    orderID = json['orderID'] ?? 0;
  }

  // Map<String, dynamic> toJson() {
  //   final _data = <String, dynamic>{};
  //   _data['notificationID'] = notificationID;
  //   _data['senderID'] = senderID;
  //   _data['receiverID'] = receiverID;
  //   _data['notificationDate'] = notificationDate;
  //   _data['notificationMessage'] = notificationMessage;
  //   _data['notificationEvent'] = notificationEvent;
  //   _data['isRead'] = isRead;
  //   _data['notificationStatus'] = notificationStatus;
  //   // _data['notificationTitle'] = notificationTitle;
  //   _data['readOn'] = readOn;
  //   _data['isCancel'] = isCancel;
  //   _data['orderID'] = orderID;
  //   return _data;
  // }
}