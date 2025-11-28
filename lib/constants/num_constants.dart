// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This screen contains IDs and lists used to manage app settings, payment types, delivery methods, and order statuses.
// It helps organize important values for the app's functionality.

// Modifications:

class NumConstants {
  static const memberType = 1001;
  static const int vendorID = 1060;

  // static int userId = 0;
  static const int appID = 6474177412;
  static const foldBreakPoint = 650;
  static int orderPaginationCount = 5;

  // payment type
  static int codLookupID = 0;
  static int onlinePayLookupID = 0;

  // delivery Channels
  static int shipRocketChannelID = 0;
  static int delhiveryChannelID = 0;

  // Platform Type
  static int platformLookupId = 0;

  // banners
  static int discountLookupId = 0;
  static int arrivalLookupId = 0;

  //discounts
  static int disAmountType = 0;
  static int disPercentType = 0;

  // order status Lookup ID's

  // payment Lookup Id's
  // static int paymentFailedID = 0;

  //current status
  static int orderPlacedID = 0;
  static int orderConfirmID = 0;
  // static int awaitShipmentID = 0;
  // static int shippedID = 0;
  // static int awaitingPickUpID = 0;
  // static int inProcessID = 0;

  //completed status
  // static int dispatchID = 0;
  // static int orderCompleteID = 0;
  // static int closedID = 0;

  // //returned
  // static int returnInitatedId = 0;
  // static int returnTransitId = 0;
  // static int returnDeliveredId = 0;
  // static int returnCancelledId = 0;
  // static int returnCancelRequestId = 0;

  //cancelled
  static int orderCancelledID = 0;
  static int orderDeclineID = 0;
  // static int orderCancelRequestID = 0;
  // static int orderCancelRejectID = 0;

  //current status
  // static List<int> currentStatusList = [
  //   orderConfirmID,
  //   orderPlacedID,
  //   // awaitShipmentID,
  //   // shippedID,
  //   // awaitingPickUpID,
  //   // inProcessID
  // ];

  //completed status
  // static List<int> completeStatusList = [orderCompleteID, closedID, dispatchID];

  // returned
  // static List<int> returnStatusList = [
  //   returnInitatedId,
  //   returnTransitId,
  //   returnDeliveredId,
  //   returnCancelledId,
  //   returnCancelRequestId
  // ];

  // cancelled
  // static List<int> cancelStatusList = [
  //   orderCancelRequestID,
  //   orderCancelledID,
  //   orderCancelRejectID,
  // ];
}
