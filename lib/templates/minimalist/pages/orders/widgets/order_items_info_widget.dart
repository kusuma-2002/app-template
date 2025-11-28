/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `OrderInfoWidget` displays order details, including items, shipping address, and buttons for canceling the order or downloading the invoice.
/// It uses `GetX` for state management, handles custom actions like navigation and PDF generation, and styles elements with `ScreenUtil`.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/orders/pages/request_cancel_page.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/num_constants.dart';
import '../../../../../controller/order_controller.dart';
import '../../../utils/modal_sheets.dart';
import '../../../../../models/order_history_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../cart/widgets/order_items_list.dart';
import '../pages/request_cancel_page.dart';

class OrderInfoWidget extends GetView<OrderController> {
  final int orderId;
  final int orderStatusCode;
  final OrderHistoryModel order;

  const OrderInfoWidget(
      {super.key,
      required this.orderId,
      required this.orderStatusCode,
      required this.order});

  @override
  Widget build(BuildContext context) {
    headline(String text) => Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13.r,
              fontWeight: FontWeight.w600,
              color: ColorConstants.textNeutral,
              // color: Colors.black54,
              height: 1.4.r),
        );
    infoText(String text) => Text(
          text,
          softWrap: true,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(fontSize: 13.r, fontWeight: FontWeight.w400),
        );

    // Future<void> showInvoice() async {
    //   try {
    //     final cartRepo = CartRepository();
    //     final getInvoiceSnap = await cartRepo.getInvoice(
    //         module: Routes.successPage, orderID: orderId);
    //     final invoiceData = InvoiceDataModel.fromJson(
    //         Map<String, dynamic>.from(getInvoiceSnap.data as Map));
    //     Future.delayed(
    //         const Duration(milliseconds: 200), () => openPdf(invoiceData));
    //   } catch (e) {
    //     CustomLogger.error(e);
    //     Future.delayed(Duration.zero,
    //         () => overlaySnackBar(message: e.toString(), error: true)
    //         //  customSnackBar(
    //         //     title: "Something went wrong",
    //         //     message: e.toString(),
    //         //     error: true)
    //         );
    //   }
    // }

    // void cancelOrder (){
    //       showDialog(
    //           context: context, builder: (context){
    //               return AlertDialog(
    //                 actionsPadding: EdgeInsets.only(right: 10.r ,bottom: 15.r),
    //                 shape: RoundedRectangleBorder(
    //                   borderRadius: BorderRadius.circular(15.r),

    //                 ),
    //                 backgroundColor: ColorConstants.scaffoldBgColor,
    //                 title:Text( "Cancel Order", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20.r ,color: ColorConstants.redColor) ),
    //                 content: Text("Are you sure you want to cancel the order ?" , style: Theme.of(context).textTheme.bodyLarge),
    //                 actions: [
    //                     GestureDetector(
    //                       onTap: () async{
    //                         Get.back();
    //                         // showContactSupport(context);
    //                         Get.showOverlay(
    //                           opacity: 0.3,
    //                           loadingWidget: customLoading(),
    //                           asyncFunction: ()async{
    //                              await controller.cancelOrder(orderId: orderId);
    //                           });

    //                       },
    //                       child: Text("Yes" , style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13.r ,color: ColorConstants.redColor),)
    //                     ),
    //                     SizedBox(width: 15.r),
    //                     GestureDetector(
    //                       onTap: () => Get.back(),
    //                       child: Text("No" , style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 14.r ,color: Colors.black , fontWeight: FontWeight.w900),)
    //                     ),

    //                 ],
    //               );
    //           });
    //     }

    return controller.orderInfo == null
        ? const SizedBox()
        : Container(
            decoration: BoxDecoration(
              color: ColorConstants.boxColor,
              // color: Colors.white,
              // gradient: ColorConstants.whiteGradient,
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: ColorConstants.boxShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 18.r, vertical: 10.r),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Column(
                          // crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Semantics(
                            //   enabled: true,
                            //   child: Text("Order No: ${order.orderNo}",
                            //       maxLines: 1,
                            //       style: Theme.of(context)
                            //           .textTheme
                            //           .bodyMedium
                            //           ?.copyWith(
                            //               fontWeight: FontWeight.bold,
                            //               fontSize: 13.r)),
                            // ),
                            // Padding(
                            //     padding: EdgeInsets.symmetric(vertical: 1.r),
                            //     child: Semantics(
                            //       enabled: true,
                            //       child: Text(
                            //         ""
                            //         "Date : ${DateFormat('dd-MM-yyyy').format(DateTime.parse(order.orderDate))}",
                            //       ),
                            //     )),

                            // Text(
                            //   ""
                            //   "Time : ${DateFormat('hh:mm a').format(DateTime.parse(order.orderDate))}",
                            // )
                            // if (!(isCompleted || isReturned))
                            //   Padding(
                            //     padding: EdgeInsets.only(top: 12.r),
                            //     child: viewDetailsBtn(),
                            //   )
                          ],
                        ),
                        Semantics(
                          enabled: true,
                          identifier: "txt_order_details",
                          child: RichText(
                              text: TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                  text: "Order Details\t\t",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          // color: Colors.black54,
                                          fontSize: 15.r,
                                          fontWeight: FontWeight.bold),
                                  children: [
                                    TextSpan(
                                        text:
                                            "(${controller.orderInfo!.paymentMethod})",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                color:
                                                    ColorConstants.greenColor,
                                                fontSize: 13.r,
                                                fontWeight: FontWeight.w900))
                                  ]),
                            ],
                          )),
                        ),
                        Semantics(
                          enabled: true,
                          child: Text("Order No: ${order.orderNo}",
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      // fontWeight: FontWeight.bold,
                                      // color: Colors.black54,
                                      color: ColorConstants.textNeutral
                                          .withOpacity(0.54),
                                      fontSize: 13.r)),
                        ),
                        SizedBox(height: 12.r),
                        OrderItemsList(order: order),
                        SizedBox(height: 12.r),
                        Semantics(
                            enabled: true,
                            identifier: "txt_shipping_address",
                            child: headline("Shipping address")),
                        Semantics(
                            enabled: true,
                            identifier: "txt_info",
                            child: infoText(
                                "${order.address1} ${order.address2} ${order.city} ${order.state} ${order.zipCode}")),
                        SizedBox(height: 12.r),
                        Row(
                          children: [
                            // if ( )
                            //  if(NumConstants.currentStatusList.contains(orderStatusCode) ||   NumConstants.completeStatusList.contains(orderStatusCode)  )
                            if (order.orderStatus == NumConstants.orderPlacedID)
                              customElevatedButton(
                                  text: "Cancel Order",
                                  textColor: ColorConstants.boxColor,
                                  // text:  NumConstants.completeStatusList.contains(orderStatusCode) ? "Return Order" : "Cancel Order",
                                  onTap: () => {
                                        if (order.canCancel)
                                          {
                                            overlayLoading(
                                                controller.cancelOrderFunction(
                                                    order: order,
                                                    onError: (msg) =>
                                                        overlaySnackBar(
                                                            message: msg,
                                                            error: true),
                                                    onSuccess: () => Get.to(
                                                        () => RequestCancelPage(
                                                            order: order))))
                                          }
                                      }, //cancelOrder(),

                                  // onPrimary:Colors.white10 ,
                                  isTextBold: true,
                                  backColor: order.canCancel
                                      ? ColorConstants.redColor
                                      : ColorConstants.redColor
                                          .withOpacity(0.5)),
                            const Spacer(),
                            customElevatedButton(
                                isSmall: true,
                                text: "Download Invoice",
                                borderColor: ColorConstants.primaryTextColor,
                                onTap: () => pageLoading(
                                    context,
                                    controller.showInvoice(
                                        // onSuccess: (_) {},
                                        onSuccess: (msg) =>
                                            overlaySnackBar(message: msg),
                                        orderId: orderId,
                                        onError: (msg) => overlaySnackBar(
                                              message: msg,
                                            ))))
                          ],
                        )
                      ]),
                ),
              ],
            ));
  }
}
