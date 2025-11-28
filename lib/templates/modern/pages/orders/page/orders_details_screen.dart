import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/constants/num_constants.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/order_history_model.dart';
import 'package:new_big_boss/models/order_preview_model.dart';
import 'package:new_big_boss/templates/modern/pages/orders/page/order_track.dart';
import 'package:new_big_boss/templates/modern/pages/orders/page/request_cancellation_page.dart';
import 'package:new_big_boss/templates/modern/widgets/app_bar.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';

class OrderDetailsScreen extends GetView<OrderController> {
  final OrderHistoryModel order;
  final int orderStatusCode;

  final int orderID;

  const OrderDetailsScreen({
    super.key,
    required this.order,
    required this.orderID,
    required this.orderStatusCode,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsTheme.backgroundBoxColor
          : ColorConstantsdarkTheme.backgroundBoxColor,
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
                    _buildOrderHeader(context),

                    Padding(
                      padding: EdgeInsets.only(top: 5.r, bottom: 5.r),
                      child: Divider(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.greyColor.withOpacity(0.1)
                            : ColorConstantsdarkTheme.subtextColor,
                      ),
                    ),

                    ..._buildOrderItems(context),

                    _buildShippingAddress(context),

                    _buildActionButtons(context),

                    Padding(
                      padding: EdgeInsets.only(top: 10.r, bottom: 5.r),
                      child: Divider(
                        thickness: 1,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsdarkTheme.greyColor
                            : ColorConstantsdarkTheme.textColor,
                      ),
                    ),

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

//     Widget _buildOrderHeader(BuildContext context) {
//   final statusCode = order.orderStatus ?? 0;
//   debugPrint('📊 Raw status code from API: $statusCode');

//   final orderType = controller.getOrderTypeFromInt(statusCode);
//   final statusColor = controller.getStatusColor(orderType);

//   return Column(
//     children: [
//       Text(
//         'Status: ${order.orderStatusDescription}',
//         style: TextStyle(
//           color: statusColor,
//           fontWeight: FontWeight.bold,
//         ),
//       ),

//       Text(
//         'Debug: Code:$statusCode → ${orderType.toString().split('.').last}',
//         style: TextStyle(color: Colors.grey),
//       ),
//     ],
//   );
// }

  Widget _buildOrderHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order #: ${order.orderNo}',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor
                : ColorConstantsdarkTheme.textColor,
          ),
        ),
        SizedBox(
          height: 5.h,
        ),
        // Text(
        //   order.productDescription,
        //   style: TextStyle(
        //     fontSize: 16.sp,
        //     color: Theme.of(context).brightness == Brightness.light
        //         ? ColorConstantsTheme.textColor
        //         : ColorConstantsdarkTheme.textColor,
        //     fontWeight: FontWeight.w600,
        //   ),
        // ),
        // SizedBox(height: 5.h,),
        Text(
          '${order.orderStatusDescription} on ${DateFormat("MMM d, y").format(DateTime.parse(order.orderStatus == NumConstants.orderDeclineID ? order.settlementDate : order.orderDate))}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12.sp,
            color: controller.getStatusColor(order.orderStatusGroup, Get.theme),
          ),
        ),
        SizedBox(
          height: 5.h,
        ),
        // Text(
        //               'Order #: ${order.orderNo}',
        //               style: TextStyle(
        //                 fontSize: 16.sp,
        //                 fontWeight: FontWeight.w600,
        //                 color: Theme.of(context).brightness == Brightness.light
        //                     ? ColorConstantsTheme.textColor
        //                     : ColorConstantsdarkTheme.textColor,
        //               ),
        //             ),
        //             SizedBox(height: 5.h,),
        Text(
          'Mode of payment: ${order.paymentTypeDescription}',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor
                : ColorConstantsdarkTheme.textColor,
          ),
        ),
        SizedBox(
          height: 5.h,
        ),
      ],
    );
  }

  List<Widget> _buildOrderItems(BuildContext context) {
    bool isOrderNoDisplayed = false;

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
                SizedBox(width: 16.r),
                Expanded(
                  child: SizedBox(
                    height: 120.h,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productDescription,
                          style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.subtextColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Size: ${item.size}',
                          style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.subtextColor
                                  : ColorConstantsdarkTheme.subtextColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400),
                        ),
                        Text(
                          'QTY: ${item.quantity}',
                          style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.subtextColor
                                  : ColorConstantsdarkTheme.subtextColor,
                              fontSize: 14.r),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Text(
                              '₹${item.sellingPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (item.sellingPrice < item.price) ...[
                              SizedBox(width: 4.w),
                              Text(
                                '₹ ${item.price.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor:
                                      ColorConstantsTheme.subtextColor,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsTheme.subtextColor
                                      : ColorConstantsdarkTheme.subtextColor,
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
                    ? ColorConstantsTheme.greyColor.withOpacity(0.1)
                    : ColorConstantsdarkTheme.subtextColor,
              ),
            ),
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
            fontSize: 14.sp,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor
                : ColorConstantsdarkTheme.textColor,
            fontWeight: FontWeight.w800,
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
                  ? ColorConstantsTheme.textColor
                  : ColorConstantsdarkTheme.textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 35.h,
          width: double.infinity,
          child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.primaryColor
                          : ColorConstantsdarkTheme.primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r))),
              onPressed: () => overlayLoading(controller.showInvoice(
                  onSuccess: (msg) => overlaySnackBar(message: msg),
                  orderId: order.orderID,
                  onError: (msg) => overlaySnackBar(
                        message: msg,
                      ))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                      'lib/assets/icons/modern/download_invoice.svg',
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.backgroundBoxColor
                          : ColorConstantsdarkTheme.backgroundBoxColor),
                  SizedBox(
                    width: 10.w,
                  ),
                  Text(
                    'Download invoice',
                    style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsdarkTheme.textColor
                            : ColorConstantsTheme.textColor,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              )),
        ),
        SizedBox(height: 12.h),
        if (order.orderStatus == NumConstants.orderPlacedID)
          customOutlineButton(
              showsmall: true,
              text: 'Cancel order',
              outlineColor: Theme.of(context).brightness == Brightness.light
                  ? order.canCancel
                      ? ColorConstantsTheme.primaryColor
                      : ColorConstantsTheme.primaryColor.withOpacity(0.5)
                  : ColorConstantsdarkTheme.primaryColor,
              onTap: () {
                if (order.canCancel) {
                  showPageExitBottomSheet(
                      context: context,
                      onTap: () => Get.to(() => RequestCancellationPage(
                            order: order,
                          )));
                }
              })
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
                  ? ColorConstantsTheme.backgroundBoxColor
                  : ColorConstantsdarkTheme.backgroundBoxColor,
              gradient: ColorConstantsTheme.whiteGradient,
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
                                      ? ColorConstantsTheme.textColor
                                      : ColorConstantsdarkTheme.textColor,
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
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
                                      fontSize: 13.r)),
                        ),
                        trailing: trackData
                                .shipmentTrack![0].currentStatus.isEmpty
                            ? const SizedBox()
                            : Container(
                                margin: EdgeInsets.symmetric(vertical: 7.r),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(25.r),
                                    color: ColorConstantsTheme.greenColor,
                                    boxShadow: ColorConstantsTheme.boxShadow),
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
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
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
                                        ? ColorConstantsTheme.textColor
                                        : ColorConstantsdarkTheme.textColor,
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
