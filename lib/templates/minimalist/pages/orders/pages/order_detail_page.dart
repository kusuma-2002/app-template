/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-18
///
/// Description:

/// The `OrderDetailsPage` shows detailed order information, including status, delivery partner, AWB code, and tracking updates.
/// It uses a `FutureBuilder` to load tracking data and displays relevant shipment details.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/num_constants.dart';
import '../../../../../controller/order_controller.dart';
import '../../../../../models/order_history_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../background_screen.dart';
import '../widgets/order_items_info_widget.dart';
import '../widgets/order_tracker_widget.dart';

class OrderDetailsPage extends GetView<OrderController> {
  final int orderID;
  final int orderStatusCode;
  final OrderHistoryModel order;
  const OrderDetailsPage(
      {super.key,
      required this.orderID,
      required this.orderStatusCode,
      required this.order});

  @override
  Widget build(BuildContext context) {
    Widget pageWrapper(Widget infoWidget) {
      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.r),
        children: [
          OrderInfoWidget(
            orderId: orderID,
            orderStatusCode: orderStatusCode,
            order: order,
          ),
          SizedBox(height: 25.r),
          infoWidget,
          SizedBox(height: 50.r),
        ],
      );
    }

    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          centerTitle: true,
          leading: customBackButton(context),
        ),
        body: FutureBuilder(
            future: controller.trackOrder(
                deliveryChannelId: order.deliveryChannel,
                orderID: orderID,
                isShipRocket:
                    order.deliveryChannel == NumConstants.shipRocketChannelID
                        ? true
                        : false,
                onError: (msg) => overlaySnackBar(message: msg, error: true)),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: customLoading());
              } else if (snapshot.hasError || snapshot.data == null) {
                return pageWrapper(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Order Status",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 17.r, color: ColorConstants.bigTextColor),
                    ),
                    SizedBox(height: 6.r),
                    Text(
                      orderStatusCode == NumConstants.orderCancelledID
                          ? "Order has been cancelled by you 🥲"
                          : orderStatusCode == NumConstants.orderDeclineID
                              ? "Order has been cancelled by the vendor"
                              : "Order has not confirmed by the vendor. Please hold for a moment",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 13.r, color: ColorConstants.bigTextColor
                          //  color: Colors.black54
                          ),
                    ),
                  ],
                ));
              }
              final trackData = snapshot.data!;
              if (trackData.trackStatus == 0) {
                return pageWrapper(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Order Status",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 17.r),
                    ),
                    SizedBox(height: 6.r),
                    Text(
                      orderStatusCode == NumConstants.orderCancelledID
                          ? "Order has been cancelled by you 🥲"
                          : orderStatusCode == NumConstants.orderDeclineID
                              ? "Order has been cancelled by the vendor"
                              : "Order has been confirmed by the vendor. Please hold for a moment to start shipment",
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontSize: 13.r, color: Colors.black54),
                    ),
                  ],
                ));
              }
              return pageWrapper(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        decoration: BoxDecoration(
                          color: ColorConstants.boxColor,
                          // color: Colors.white,
                          gradient: ColorConstants.whiteGradient,
                          borderRadius: BorderRadius.circular(15.r),
                          boxShadow: ColorConstants.boxShadow,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.all(0),
                                    minVerticalPadding: 0,
                                    title: Text(
                                        "Delivery partner : ${trackData.shipmentTrack![0].courierName}",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w400,
                                                fontSize: 14.r,
                                                height: 1.5)),
                                    subtitle: Padding(
                                      padding: EdgeInsets.only(top: 5.r),
                                      child: Text(
                                          "to :${trackData.shipmentTrack![0].destination}",
                                          maxLines: 1,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  color: Colors.black54,
                                                  fontSize: 13.r)),
                                    ),
                                    trailing: trackData.shipmentTrack![0]
                                            .currentStatus.isEmpty
                                        ? const SizedBox()
                                        : Container(
                                            margin: EdgeInsets.symmetric(
                                                vertical: 7.r),
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(25.r),
                                                color:
                                                    ColorConstants.greenColor,
                                                boxShadow:
                                                    ColorConstants.boxShadow),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 5.r,
                                                  horizontal: 12.r),
                                              child: Text(
                                                  trackData.shipmentTrack![0]
                                                      .currentStatus,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.white,
                                                          fontSize: 12.r)),
                                            ),
                                          ),
                                  ),
                                  Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      child: Text(
                                          "AWB CODE : ${trackData.shipmentTrack![0].awbCode}",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  color: Colors.black54,
                                                  fontSize: 13.r,
                                                  fontWeight:
                                                      FontWeight.w500))),
                                  RichText(
                                      text: TextSpan(
                                          text: "Delivered by :\t",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 13.r,
                                                  color: Colors.black54),
                                          children: [
                                        TextSpan(
                                            text: trackData.etd != null
                                                ? DateFormat(
                                                        "dd/MM/yyyy | hh:mm a")
                                                    .format(DateTime.parse(
                                                        trackData.etd!))
                                                : "",
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 13.r,
                                                    color: Colors.black))
                                      ])),
                                ],
                              ),
                            ),
                          ],
                        )),
                    Padding(
                      padding: EdgeInsets.only(top: 15.r, left: 20.r),
                      child: Text("Tracking Details",
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                  fontWeight: FontWeight.w500, fontSize: 25.r)),
                    ),
                    OrderTrackerWidget(
                      trackList: [
                        if (order.deliveryChannel ==
                                NumConstants.shipRocketChannelID &&
                            trackData.shipmentTrackActivities != null)
                          ...trackData.shipmentTrackActivities!.reversed
                              .toList(),
                        if (order.deliveryChannel ==
                                NumConstants.delhiveryChannelID &&
                            trackData.shipmentTrackActivities != null)
                          ...trackData.shipmentTrackActivities!.toList()
                      ],
                    )
                  ],
                ),
              );
            }),
      ),
    );
  }
}
