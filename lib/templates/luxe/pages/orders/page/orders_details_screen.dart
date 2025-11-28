import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/order_history_model.dart';
import '../../../../../constants/num_constants.dart';
import '../../../widgets/app_bar.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import 'order_track.dart';
import 'request_cancellation_page.dart';

class OrderDetailsScreen extends GetView<OrderController> {
  final OrderHistoryModel order;
  final int orderStatusCode;
  final OrderTypes orderType;
  final int orderID;

  const OrderDetailsScreen({
    super.key,
    required this.order,
    required this.orderID,
    required this.orderStatusCode,
    required this.orderType,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT3.backgroundBoxColor
          : ColorConstantsdarkThemeT3.backgroundBoxColor,
      appBar: customAppBar(
          leading: customBackButton(context),
          context,
          centerTitle: true,
          title: "Order details",
          showBackButton: true),
      body: FutureBuilder(
          future: controller.trackOrder(
              orderID: orderID,
              deliveryChannelId: order.deliveryChannel,
              isShipRocket:
                  order.deliveryChannel == NumConstants.shipRocketChannelID
                      ? true
                      : false,
              onError: (msg) => overlaySnackBar(message: msg, error: true)),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: customLoading());
            }

            String getDisplayDate() {
              // Use settlement date for completed/settled orders
              if (orderType == OrderTypes.Cancelled ||
                  orderType == OrderTypes.Declined) {
                return order.settlementDate != ""
                    ? DateFormat("MMM d, y")
                        .format(DateTime.parse(order.settlementDate))
                    : "N/A";
              }
              // Use order date for current/active orders
              else {
                return DateFormat("MMM d, y")
                    .format(DateTime.parse(order.orderDate));
              }
            }

            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
                child: Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (snapshot.hasError || snapshot.data == null)
                          Text(
                            "Order has been ${order.orderStatusDescription}",
                            style: TextStyle(
                              fontSize: 14.r,
                              fontWeight: FontWeight.w700,
                              color: controller.getStatusColor(
                                  orderType, Get.theme),
                            ),
                          ),
                        if (!snapshot.hasError &&
                            snapshot.data != null &&
                            snapshot.data?.trackStatus == 0)
                          Text(
                            order.orderStatus == NumConstants.orderCancelledID
                                ? "Order has been cancelled"
                                : order.orderStatus ==
                                        NumConstants.orderDeclineID
                                    ? "Order has been cancelled"
                                    : "Order has been confirmed",
                            style: TextStyle(
                              fontSize: 14.r,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.deleteIconColor
                                  : ColorConstantsdarkThemeT3.deleteIconColor,
                            ),
                          ),
                        if (!snapshot.hasError &&
                            snapshot.data != null &&
                            snapshot.data!.trackStatus != 0)
                          _buildShipmentTracking(context, snapshot.data),
                        SizedBox(height: 10.h),
                        Padding(
                          padding: EdgeInsets.only(right: 140.w),
                          child: Text(
                            'Order ID : ${order.orderNo}',
                            style: TextStyle(
                              fontFamily: "Lato",
                              fontSize: 13.r,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.subtextColor
                                  : ColorConstantsdarkThemeT3.textColor,
                            ),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          'Payment Mode : ${order.paymentTypeDescription}',
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 13.r,
                            fontWeight: FontWeight.w400,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          "Order Placed : ${DateFormat('dd/MM/yyyy').format(DateTime.parse(order.orderDate))}  |  ${DateFormat('hh:mm a').format(DateTime.parse(order.orderDate))}",
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontWeight: FontWeight.w400,
                            fontSize: 13.r,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),

                    ...order.items
                        .map((item) => Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 104.w,
                                      height: 100.h,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius:
                                            BorderRadius.circular(15.r),
                                      ),
                                      child: item.imageName.isNotEmpty
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(15.r),
                                              child: Image.network(
                                                width: 104.w,
                                                height: 120.h,
                                                item.imageName,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : const Center(
                                              child: Icon(
                                                  Icons.image_not_supported,
                                                  size: 40,
                                                  color: Colors.grey),
                                            ),
                                    ),
                                    SizedBox(width: 16.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.productDescription,
                                            style: TextStyle(
                                              fontFamily: "Lato",
                                              fontSize: 12.r,
                                              color: Theme.of(context)
                                                          .brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT3
                                                      .subtextColor
                                                  : ColorConstantsdarkThemeT3
                                                      .textColor,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 3.h,
                                          ),
                                          Text(
                                            'Size: ${item.size}',
                                            style: TextStyle(
                                              fontFamily: "Lato",
                                              color: Theme.of(context)
                                                          .brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT3
                                                      .subtextColor
                                                  : ColorConstantsdarkThemeT3
                                                      .subtextColor,
                                              fontSize: 12.r,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 3.h,
                                          ),
                                          Row(
                                            children: [
                                              Text(
                                                '₹${item.sellingPrice.toStringAsFixed(2)}',
                                                style: TextStyle(
                                                  fontSize: 16.sp,
                                                  color: Theme.of(context)
                                                              .brightness ==
                                                          Brightness.light
                                                      ? ColorConstantsThemeT3
                                                          .textColor
                                                      : ColorConstantsdarkThemeT3
                                                          .textColor,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              if (item.sellingPrice <
                                                  item.price) ...[
                                                SizedBox(width: 4.w),
                                                Text(
                                                  '₹ ${item.price.toStringAsFixed(2)}',
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                    decorationColor:
                                                        ColorConstantsThemeT3
                                                            .subtextColor,
                                                    color: Theme.of(context)
                                                                .brightness ==
                                                            Brightness.light
                                                        ? ColorConstantsThemeT3
                                                            .subtextColor
                                                        : ColorConstantsdarkThemeT3
                                                            .subtextColor,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding:
                                      EdgeInsets.only(top: 5.h, bottom: 5.w),
                                  child: Divider(
                                    height: 22.h,
                                    thickness: 0.2,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3.subtextColor
                                        : ColorConstantsdarkThemeT3
                                            .subtextColor,
                                  ),
                                ),
                              ],
                            ))
                        .toList(),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 120.w),
                          child: Text(
                            'Shipping address',
                            style: TextStyle(
                              fontFamily: "Lato",
                              fontSize: 12.r,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              top: 3.h, bottom: 15.h, right: 50.w),
                          child: Text(
                            "${order.address1} ${order.address2} ${order.city} ${order.state} ${order.zipCode}",
                            style: TextStyle(
                              fontFamily: "Lato",
                              fontSize: 12.r,
                              fontWeight: FontWeight.w400,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                            ),
                          ),
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        if (order.orderStatus == NumConstants.orderPlacedID)
                          Expanded(
                            child: customOutlineButton(
                              text: 'Cancel order',
                              outlineColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? order.canCancel
                                      ? ColorConstantsThemeT3.primaryColor
                                      : ColorConstantsThemeT3.primaryColor
                                          .withOpacity(0.5)
                                  : ColorConstantsdarkThemeT3.primaryColor,
                              onTap: () {
                                if (order.canCancel) {
                                  showPageExitBottomSheet(
                                    context: context,
                                    onTap: () =>
                                        Get.to(() => RequestCancellationPage(
                                              order: order,
                                            )),
                                  );
                                }
                              },
                            ),
                          ),
                        if (order.orderStatus == NumConstants.orderPlacedID)
                          SizedBox(width: 10.w),
                        Expanded(
                          child: SizedBox(
                            height: 46.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.primaryColor
                                    : ColorConstantsdarkThemeT3.primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              onPressed: () =>
                                  overlayLoading(controller.showInvoice(
                               onSuccess: (msg) =>
                          overlaySnackBar(message: msg),
                                orderId: order.orderID,
                                onError: (msg) =>
                                    overlaySnackBar(message: msg,),
                              )),
                              child: Text(
                                'Download invoice',
                                style: TextStyle(
                                  fontFamily: "Lato",
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsdarkThemeT3.textColor
                                      : ColorConstantsThemeT3.textColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Divider
                    Padding(
                      padding: EdgeInsets.only(top: 10.h, bottom: 5.h),
                      child: Divider(
                        height: 11.h,
                        thickness: 0.2,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.subtextColor
                            : ColorConstantsdarkThemeT3.subtextColor,
                      ),
                    ),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildOrderTracking(context, snapshot),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
    );
  }

  Widget _buildOrderTracking(BuildContext context, AsyncSnapshot snapshot) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order tracking',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          if (snapshot.hasError || snapshot.data == null)
            Text(
              order.orderStatus == NumConstants.orderCancelledID
                  ? "Order has been cancelled by you 🥲"
                  : order.orderStatus == NumConstants.orderDeclineID
                      ? "Order has been cancelled by the vendor"
                      : "Order has not confirmed by the vendor.Please hold for a moment",
              style: TextStyle(
                fontSize: 13.r,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.subtextColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ),
          if (!snapshot.hasError &&
              snapshot.data != null &&
              snapshot.data.trackStatus == 0)
            Text(
              order.orderStatus == NumConstants.orderCancelledID
                  ? "Order has been cancelled by you 🥲"
                  : order.orderStatus == NumConstants.orderDeclineID
                      ? "Order has been cancelled by the vendor"
                      : "Order has been confirmed by the vendor. Please hold for a moment to start shipment",
              style: TextStyle(
                fontSize: 13.r,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.subtextColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ),
          if (!snapshot.hasError &&
              snapshot.data != null &&
              snapshot.data.trackStatus != 0)
            _buildShipmentTracking(context, snapshot.data),
        ],
      ),
    );
  }

  Widget _buildShipmentTracking(BuildContext context, trackData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.backgroundBoxColor
                  : ColorConstantsdarkThemeT3.backgroundBoxColor,
              gradient: ColorConstantsThemeT3.whiteGradient,
              borderRadius: BorderRadius.circular(15.r),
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
                                  height: 1.5,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.textColor
                                      : ColorConstantsdarkThemeT3.textColor,
                                )),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 5.r),
                          child: Text(
                              "to: ${trackData.shipmentTrack![0].destination}",
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.textColor
                                          : ColorConstantsdarkThemeT3.textColor,
                                      fontSize: 13.r)),
                        ),
                        trailing: trackData
                                .shipmentTrack![0].currentStatus.isEmpty
                            ? const SizedBox()
                            : Container(
                                margin: EdgeInsets.symmetric(vertical: 7.r),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(25.r),
                                    color: ColorConstantsThemeT3.greenColor,
                                    boxShadow: ColorConstantsThemeT3.boxShadow),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 5.r, horizontal: 12.r),
                                  child: Text(
                                      trackData.shipmentTrack![0].currentStatus,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              fontSize: 12.r)),
                                ),
                              ),
                      ),
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Text(
                              "AWB CODE : ${trackData.shipmentTrack![0].awbCode}",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.textColor
                                          : ColorConstantsdarkThemeT3.textColor,
                                      fontSize: 13.r,
                                      fontWeight: FontWeight.w500))),
                      RichText(
                          text: TextSpan(
                              text: "Delivered by :\t",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.r,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3.textColor
                                        : ColorConstantsdarkThemeT3.textColor,
                                  ),
                              children: [
                            TextSpan(
                                text: trackData.etd != null
                                    ? DateFormat("dd/MM/yyyy | hh:mm a")
                                        .format(DateTime.parse(trackData.etd!))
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
          padding: EdgeInsets.only(top: 15.r, left: 5.r),
          child: Text("Tracking Details",
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w500, fontSize: 18.r)),
        ),
        SizedBox(height: 10.r),
        OrderTrackerWidget(
          trackList: [
            if (order.deliveryChannel == NumConstants.shipRocketChannelID &&
                trackData.shipmentTrackActivities != null)
              ...trackData.shipmentTrackActivities!.reversed.toList(),
            if (order.deliveryChannel == NumConstants.delhiveryChannelID &&
                trackData.shipmentTrackActivities != null)
              ...trackData.shipmentTrackActivities!.toList()
          ],
        )
      ],
    );
  }
}
