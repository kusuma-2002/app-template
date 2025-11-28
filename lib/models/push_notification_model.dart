// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
//The PushNotificationModel class represents a push notification with a title and body message.
// It stores the notification's content to be displayed to the user.

// Modifications:




class PushNotificationModel{
   late final String title;
   late final String body;

    PushNotificationModel({
      required this.body , 
      required this.title
    });
}