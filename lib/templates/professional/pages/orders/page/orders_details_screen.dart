import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/constants/num_constants.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/order_history_model.dart';

import 'package:new_big_boss/templates/professional/pages/orders/page/order_track.dart';
import 'package:new_big_boss/templates/professional/pages/orders/page/request_cancellation_page.dart';
import 'package:new_big_boss/templates/professional/widgets/app_bar.dart';

import 'package:new_big_boss/templates/professional/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/professional/widgets/mini_widget.dart';

class OrderDetailsScreen extends GetView<OrderController> {
  final OrderHistoryModel order;
  final int orderStatusCode;
  final OrderTypes orderType;
  final int orderID;

  const OrderDetailsScreen(
      {super.key,
      required this.order,
      required this.orderID,
      required this.orderStatusCode,
      required this.orderType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT2.backgroundBoxColor
          : ColorConstantsdarkThemeT2.backgroundBoxColor,
      appBar: customAppBar(
          leading: customBackButton(context),
          context,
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

            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order header information
                    const SizedBox(
                      height: 20,
                    ),
                    _buildOrderHeader(context),

                    Padding(
                        padding: EdgeInsets.only(top: 5.r, bottom: 5.r),
                        child: Divider(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.subtextColor
                                      .withOpacity(0.1)
                                  : ColorConstantsdarkThemeT2.subtextColor
                                      .withOpacity(0.1),
                        )),

                    ..._buildOrderItems(context),

                    _buildShippingAddress(context),

                    _buildActionButtons(context),

                    Padding(
                        padding: EdgeInsets.only(top: 10.r, bottom: 5.r),
                        child: Divider(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.subtextColor
                                        .withOpacity(0.1)
                                    : ColorConstantsdarkThemeT2.subtextColor
                                        .withOpacity(0.1))),

                    _buildOrderTracking(context, snapshot),
                    const SizedBox(
                      height: 20,
                    )
                  ],
                ),
              ),
            );
          }),
    );
  }

  Widget _buildOrderHeader(BuildContext context) {
    final statusCode = order.orderStatus;
    // final orderType = controller.getOrderTypeFromInt(statusCode);

    controller.getStatusColor(orderType, Get.theme);
    String getDisplayDate() {
      // Use settlement date for completed/settled orders
      if (statusCode == NumConstants.orderCancelledID ||
          statusCode == NumConstants.orderDeclineID) {
        // ignore: unnecessary_null_comparison
        return order.settlementDate != null
            ? DateFormat("MMM d, y")
                .format(DateTime.parse(order.settlementDate))
            : "N/A";
      }
      // Use order date for current/active orders
      else {
        // ignore: unnecessary_null_comparison
        return order.orderDate != null
            ? DateFormat("MMM d, y").format(DateTime.parse(order.orderDate))
            : "N/A";
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   order.productDescription,
        //   style: TextStyle(
        //     fontSize: 16.sp,
        //     color: Theme.of(context).brightness == Brightness.light
        //         ? ColorConstantsTheme.textColor
        //         : ColorConstantsdarkTheme.textColor,
        //     fontWeight: FontWeight.w700,
        //   ),
        // ),
        Text(
          'Order #: ${order.orderNo}',
          style: TextStyle(
              fontSize: 16.sp,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor,
              fontWeight: FontWeight.bold),
        ),
        Text(
          '${order.orderStatusDescription} on ${getDisplayDate()}',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15.sp,
            color: controller.getStatusColor(orderType, Get.theme
                // controller.getOrderTypeFromInt(order.orderStatus ?? 0)
                ),
          ),
        ),
        Text(
          'Mode of payment: ${order.paymentTypeDescription}',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.textColor
                : ColorConstantsdarkThemeT2.textColor,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildOrderItems(BuildContext context) {
    bool isOrderNoDisplayed = false; // Track if order number has been displayed

    return order.items.map(
      (item) {
        final showOrderNo = !isOrderNoDisplayed;
        if (showOrderNo) {
          isOrderNoDisplayed = true;
        }

        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 104.w,
                  height: 120.h,
                  decoration: BoxDecoration(
                    //  color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: item.imageName.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15.r),
                          child: Image.network(
                            width: 104.w,
                            height: 120.h,
                            item.imageName,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Center(
                          child: Icon(Icons.image_not_supported,
                              size: 40, color: Colors.grey),
                        ),
                ),
                SizedBox(width: 14.r),
                Expanded(
                  child: SizedBox(
                    height: 120.h,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productDescription, // Removed the leading space
                          style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.textColor
                                  : ColorConstantsdarkThemeT2.textColor,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold),
                          maxLines: 2, // Add maxLines to prevent overflow
                          overflow:
                              TextOverflow.ellipsis, // Handle text overflow
                        ),
                        SizedBox(height: 4.h), // Add spacing between elements
                        Text(
                          'Size: ${item.size}',
                          style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsdarkThemeT2.subtextColor,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400),
                        ),
                        SizedBox(height: 2.h), // Add small spacing
                        Text(
                          'QTY: ${item.quantity}',
                          style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsdarkThemeT2.subtextColor,
                              fontSize: 12.sp),
                        ),
                        const Spacer(), // This pushes the price to the bottom
                        Row(
                          children: [
                            Text(
                              '₹${item.sellingPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT2.textColor
                                    : ColorConstantsdarkThemeT2.textColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (item.sellingPrice < item.price) ...[
                              SizedBox(width: 4.w),
                              Text(
                                '₹${item.price.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor:
                                      ColorConstantsThemeT2.subtextColor,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.subtextColor
                                      : ColorConstantsdarkThemeT2.subtextColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
                padding: EdgeInsets.only(top: 5.r, bottom: 5.r),
                child: Divider(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.subtextColor.withOpacity(0.1)
                      : ColorConstantsdarkThemeT2.subtextColor.withOpacity(0.1),
                ))
          ],
        );
      },
    ).toList();
  }

  Widget _buildShippingAddress(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shipping address',
          style: TextStyle(
            fontSize: 12.sp,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.textColor
                : ColorConstantsdarkThemeT2.textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: 5.r, bottom: 15.r),
          child: Text(
            "${order.address1} ${order.address2} ${order.city} ${order.state} ${order.zipCode}",
            style: TextStyle(
              fontSize: 12.r,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor,
            ),
          ),
        ),
      ],
    );
  }

  // Widget _buildActionButtons(BuildContext context) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       if (order.orderStatus == NumConstants.orderPlacedID)
  //         Expanded(
  //           child: customOutlineButton(
  //               text: 'Cancel order',
  //               outlineColor: Theme.of(context).brightness == Brightness.light
  //                   ? order.canCancel
  //                       ? ColorConstantsThemeT2.primaryColor
  //                       : ColorConstantsThemeT2.primaryColor.withOpacity(0.5)
  //                   : order.canCancel
  //                       ? ColorConstantsdarkThemeT2.primaryColor
  //                       : ColorConstantsdarkThemeT2.primaryColor.withOpacity(0.5),
  //               onTap: () {
  //                 if (order.canCancel) {
  //                   Get.to(() => RequestCancellationPage(order: order));
  //                 }
  //               }),
  //         ),
  //       if (order.orderStatus == NumConstants.orderPlacedID)
  //         SizedBox(width: 15.r),
  //       Expanded(
  //           child: customElevatedButton(
  //               text: 'Download invoice',
  //               isRounded: false,
  //               backColor: Theme.of(context).brightness == Brightness.light
  //                   ? ColorConstantsThemeT2.primaryColor
  //                   : ColorConstantsdarkThemeT2.primaryColor,
  //               onTap: () {
  //                 controller.showInvoice(
  //                     orderId: order.orderID,
  //                     onError: (msg) => overlaySnackBar(message: msg),
  //                     onSuccess: (_) {});
  //               }))
  //     ],
  //   );
  // }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (order.orderStatus == NumConstants.orderPlacedID)
          Expanded(
            flex: 2,
            child: customOutlineButton(
              text: 'Cancel order',
              outlineColor: Theme.of(context).brightness == Brightness.light
                  ? order.canCancel
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsThemeT2.primaryColor.withOpacity(0.5)
                  : order.canCancel
                      ? ColorConstantsdarkThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor.withOpacity(0.5),
              onTap: () {
                if (order.canCancel) {
                  Get.to(() => RequestCancellationPage(order: order));
                }
              },
            ),
          ),
        if (order.orderStatus == NumConstants.orderPlacedID)
          SizedBox(width: 8.r),
        Expanded(
          flex: 2,
          child: customElevatedButtonResponsive(
            text: 'Download invoice',
            isRounded: false,
            backColor: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.primaryColor
                : ColorConstantsdarkThemeT2.primaryColor,
            onTap: () {
              controller.showInvoice(
                orderId: order.orderID,
                onError: (msg) => overlaySnackBar(message: msg),
               onSuccess: (msg) =>
                          overlaySnackBar(message: msg),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOrderTracking(BuildContext context, AsyncSnapshot snapshot) {
    return Column(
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
            if (!snapshot.hasError &&
                snapshot.data != null &&
                snapshot.data.trackStatus != 0)
              TextButton(
                onPressed: () {},
                child: Text(
                  'Tracking link',
                  style: TextStyle(
                    fontSize: 14.r,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.primaryColor
                        : ColorConstantsdarkThemeT2.primaryColor,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.primaryColor
                            : ColorConstantsdarkThemeT2.primaryColor,
                  ),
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
                    : "Order has not confirmed by the vendor. Please hold for a moment",
            style: TextStyle(
              fontSize: 13.r,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black54
                  : Colors.white70,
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
                  ? Colors.black54
                  : Colors.white70,
            ),
          ),
        if (!snapshot.hasError &&
            snapshot.data != null &&
            snapshot.data.trackStatus != 0)
          _buildShipmentTracking(context, snapshot.data),
      ],
    );
  }

  Widget _buildShipmentTracking(BuildContext context, trackData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.backgroundBoxColor
                  : ColorConstantsdarkThemeT2.backgroundBoxColor,
              gradient: ColorConstantsThemeT2.whiteGradient,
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
                                      ? ColorConstantsThemeT2.textColor
                                      : ColorConstantsdarkThemeT2.textColor,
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
                                          ? ColorConstantsThemeT2.textColor
                                          : ColorConstantsdarkThemeT2.textColor,
                                      fontSize: 13.r)),
                        ),
                        trailing: trackData
                                .shipmentTrack![0].currentStatus.isEmpty
                            ? const SizedBox()
                            : Container(
                                margin: EdgeInsets.symmetric(vertical: 7.r),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(25.r),
                                    color: ColorConstantsThemeT2.greenColor,
                                    boxShadow: ColorConstantsThemeT2.boxShadow),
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
                                          ? ColorConstantsThemeT2.textColor
                                          : ColorConstantsdarkThemeT2.textColor,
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
                                        ? ColorConstantsThemeT2.textColor
                                        : ColorConstantsdarkThemeT2.textColor,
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

  Widget customElevatedButtonResponsive({
    required String text,
    required Function onTap,
    String? leadIcon,
    Color? leadIconColor,
    bool isLeadIconEdge = false,
    String? trailIcon,
    Color? trailIconColor,
    Color? textColor,
    Color? backColor,
    bool isRoundedHaf = false,
    bool isRounded = false,
    bool isTextBold = false,
    bool isSmall = false,
  }) {
    return Container(
      height: 50.r,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isRounded ? 10 : 8.r),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: backColor ?? ColorConstantsThemeT2.primaryColor,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 8.r), // Minimal padding
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              isRounded ? 12 : (isRoundedHaf ? 10 : 15),
            ),
          ),
        ),
        onPressed: () => onTap(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculate appropriate font size based on available width
            double fontSize = 14.sp;
            if (constraints.maxWidth < 120) {
              fontSize = 12.sp;
            } else if (constraints.maxWidth < 100) {
              fontSize = 10.sp;
            }

            return FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  letterSpacing: constraints.maxWidth < 120 ? 0.1.r : 0.3.r,
                  fontWeight: FontWeight.bold,
                  color: textColor ??
                      (Theme.of(context).brightness == Brightness.light
                          ? Colors.white
                          : ColorConstantsdarkThemeT2.inputTextcolor),
                  fontSize: fontSize,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
