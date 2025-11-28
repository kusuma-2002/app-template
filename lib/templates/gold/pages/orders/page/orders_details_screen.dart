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

import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/modal_sheets.dart';
import 'request_cancellation_page.dart';

class OrderDetailsScreen extends GetView<OrderController> {
  final OrderHistoryModel order;
  int orderID;
   final int orderStatusCode;
  OrderDetailsScreen({super.key, required this.order, required this.orderID, required this.orderStatusCode});

  @override
  Widget build(BuildContext context) {
    OrderTypes getOrderTypeFromString(String value) {
      final normalizedValue = value.trim().toLowerCase();
      return OrderTypes.values.firstWhere(
        (e) => e.name.toLowerCase() == normalizedValue,
        orElse: () => OrderTypes.Others,
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT4.backgroundColor
          : ColorConstantsdarkThemeT4.backgroundColor,
      appBar: customAppBar(
          leading: customBackButton(context),
          context,
          title: "Order details",
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT4.backgroundColor
              : ColorConstantsdarkThemeT4.backgroundColor,
          centerTitle: true,
          showBackButton: true),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 22.w,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order ID: ${order.orderNo}',
                style: TextStyle(
                  fontFamily: "Montserrat",
                  fontSize: 16.r,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.greyColor
                      : ColorConstantsdarkThemeT4.textPrimary,
                ),
              ),

              // Text(
              //   order.productDescription,
              //   style: TextStyle(
              //     fontFamily: "Montserrat",
              //     fontSize: 16.r,
              //     color: Theme.of(context).brightness == Brightness.light
              //         ? ColorConstantsThemeT4.textPrimary
              //         : ColorConstantsdarkThemeT4.textPrimary,
              //     fontWeight: FontWeight.w900,
              //   ),
              // ),
               Text(
                'Payment mode: ${order.paymentTypeDescription}',
                style: TextStyle(
                  fontFamily: "Montserrat",
                  fontSize: 16.r,
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.greyColor
                      : ColorConstantsdarkThemeT4.textPrimary,
                ),
              ),
              Text(
                '${order.orderStatusDescription} on ${DateFormat("MMM d, y").format(DateTime.parse(order.orderStatus == NumConstants.orderDeclineID ? order.settlementDate : order.orderDate))}',
                style: TextStyle(
                  fontFamily: "Montserrat",
                    fontWeight: FontWeight.w600,
                    fontSize: 16.r,
                    color: controller.getStatusColor(order.orderStatusGroup ,Get.theme),)
              ),
             
              Padding(
                padding: EdgeInsets.only(top: 5.r, bottom: 5.r),
                child: Divider(
                    height: 22.h,
                    thickness: 0.2,
                    color: ColorConstantsTheme.subtextColor),
              ),

          // Items list (only item-specific content) - FIXED VERSION
...order.items.map(
  (item) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      IntrinsicHeight( // This ensures both sides have same height
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image container - Fixed size
            Container(
              width: 104,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              child: item.imageName.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15.r),
                      child: Image.network(
                        item.imageName,
                        width: 104,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.image_not_supported,
                          size: 40, color: Colors.grey),
                    ),
            ),
            
            SizedBox(width: 8.w), // Minimal space between image and text
            
            // Product details - Expanded to take remaining space
            Expanded(
              child: Container(
                height: 120, // Match image height for consistent alignment
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Distribute content evenly
                  children: [
                    // Top section - Product info
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productDescription,
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 12.sp,
                            color: Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT4.textPrimary
                                : ColorConstantsdarkThemeT4.textPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                          maxLines: 2, // Limit lines to prevent overflow
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Size: ${item.size}',
                          style: TextStyle(
                            fontFamily: "Montserrat",
                            color: Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.subtextColor
                                : ColorConstantsdarkThemeT2.subtextColor,
                            fontSize: 12.r,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'QTY: ${item.quantity}',
                          style: TextStyle(
                            fontFamily: "Montserrat",
                            color: Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.subtextColor
                                : ColorConstantsdarkThemeT2.subtextColor,
                            fontSize: 12.r,
                          ),
                        ),
                      ],
                    ),
                    
                    // Bottom section - Price (always at bottom)
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Row(
                        children: [
                          if (item.discountAmount > 0) ...[
                            Text(
                              '₹${item.discountAmount}',
                              style: TextStyle(
                                fontSize: 14.r,
                                color: Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.textColor
                                    : ColorConstantsdarkThemeT2.textColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8.w),
                          ],
                          Text(
                            '₹${item.price}',
                            style: TextStyle(
                              fontFamily: "Montserrat",
                              fontSize: item.discountAmount > 0 ? 10.r : 14.r,
                              decoration: item.discountAmount > 0
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              decorationColor: item.discountAmount > 0
                                  ? ColorConstantsThemeT2.subtextColor
                                  : ColorConstantsThemeT2.textColor,
                              color: Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.textColor
                                  : ColorConstantsdarkThemeT2.textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.only(top: 5.r, bottom: 5.r),
        child: Divider(
          height: 22.h,
          thickness: 0.2,
          color: ColorConstantsThemeT4.subtextColor,
        ),
      ),
    ],
  ),
),

              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shipping address',
                    style: TextStyle(
                      fontSize: 12.r,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.textColor
                          : ColorConstantsdarkThemeT2.textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 3.r, bottom: 15.r),
                    child: Text(
                      "${order.address1} ${order.address2} ${order.city} ${order.state} ${order.zipCode}",
                      style: TextStyle(
                        fontSize: 12.r,
                        fontFamily: "Montserrat",
                        fontWeight: FontWeight.w400,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.textColor
                            : ColorConstantsdarkThemeT2.textColor,
                      ),
                    ),
                  ),
                ],
              ),

            
              if(order.orderStatus == NumConstants.orderPlacedID)
              SizedBox(
                child: customOutlineButton(
                    text: 'Cancel order',
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light? order.canCancel
                            ?  Color(0xFFFAD75B):Color(0xFFFFFFF)
                            : ColorConstantsdarkThemeT4.textPrimary,
                  
                    textColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.text
                        : ColorConstantsdarkThemeT4.textPrimary,
                    bgColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.backgroundColor
                        : ColorConstantsdarkThemeT4.backgroundColor,
                    onTap: () {
                      if(order.canCancel){
                      showPageExitDialog(
                          title: 'Are you sure you want to cancel your order',
                          context: context,
                          onTap: () => Get.to(() => RequestCancellationPage(
                                order: order,
                              )));
  }}),
              ),
              SizedBox(height: 15.r),

              customElevatedButton(
                useGradient: true,
                onTap: () => overlayLoading(controller.showInvoice(
                    orderId: order.orderID,
                   onSuccess: (msg) =>
                          overlaySnackBar(message: msg),
                    onError: (msg) => overlaySnackBar(
                          message: msg,
                        ))),
                text: 'Download invoice',
              ),

              Padding(
                padding: EdgeInsets.only(top: 10.r, bottom: 5.r),
                child: Divider(
                  height: 11.h,
                  thickness: 0.2,
                  color: ColorConstantsTheme.subtextColor,
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Order tracking',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.orderStatusDescription,
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT4.textPrimary
                          : ColorConstantsdarkThemeT4.textPrimary,
                    ),
                  ),
                ],
              ),
             SizedBox(height: 80.0,)
            ],
          ),
        ),
      ),
    );
  }
}
