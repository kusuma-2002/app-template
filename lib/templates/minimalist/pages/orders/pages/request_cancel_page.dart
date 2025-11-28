/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-18
///
/// Description:

/// The `RequestCancelPage` allows users to request an order cancellation, select a reason, and submit it.
///  The page includes order details, a cancellation reason form, and handles the request using GetX.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/orders/pages/cancel_sucess_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/order_controller.dart';
import '../../../utils/modal_sheets.dart';
import '../../../../../models/order_history_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/mini_widgets.dart';
import '../../background_screen.dart';
import '../../cart/widgets/order_items_list.dart';
import 'cancel_sucess_page.dart';

class RequestCancelPage extends StatelessWidget {
  final OrderHistoryModel order;
  const RequestCancelPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final OrderController orderController = Get.find();
    orderController.cancelReason.value = "";
    final formkey = GlobalKey<FormState>();

    Widget cancelReasonWidget() {
      return Padding(
        padding: EdgeInsets.only(bottom: 25.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Mention your reason for cancellation",
                style: TextStyle(fontSize: 18.r, fontWeight: FontWeight.w600)),
            Form(
              key: formkey,
              child: CustomTextField(
                isReq: true,
                radius: 15.r,
                hintText: "Enter your text here... |",
                validator: (String value) {
                  final v = value.trim();
                  if (v.isEmpty) {
                    return "* Please provide a reason for cancellation";
                  }
                  return null;
                },
                onSaved: (v) => orderController.cancelReason.value = v,
                maxLines: 4,
              ),
            )
            // Container(
            //     margin: EdgeInsets.symmetric(vertical: 10.r),
            //       decoration: BoxDecoration(
            //       borderRadius: BorderRadius.circular(14),
            //       boxShadow: ColorConstants.boxShadow
            //     ),
            //   child: Container(
            //      padding: const EdgeInsets.only(top: 5, bottom: 10),
            //         decoration: BoxDecoration(
            //          color: Colors.white,
            //         borderRadius: BorderRadius.circular(14)
            //     ),
            //     child: Semantics(
            //       enabled: true,
            //       focusable: true,
            //       textField: true,
            //       identifier: "Enter your text here",
            //       child: TextField(
            //               cursorColor: ColorConstants.primaryColor,
            //               maxLines: 3,
            //               maxLength:200,
            //               controller: reasonController,
            //               textInputAction: TextInputAction.done,
            //                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold , color: ColorConstants.isDark ? Colors.white : Colors.black , height: 1.1.r ,letterSpacing: 0.23.r ,fontSize: 14.r ),
            //                 decoration: InputDecoration(
            //                   // suffixIcon: Icon(Icons.add , color: ColorConstants.primaryLightColor) ,
            //                   fillColor: ColorConstants.isDark ? ColorConstants.backgroundBoxColor :  Colors.white,
            //                   filled: true,
            //                   contentPadding:  const EdgeInsets.symmetric(horizontal: 10,vertical: 8 ),
            //                   hintText: "Enter your text here",
            //                   hintStyle:  TextStyle(color: ColorConstants.textColor , fontWeight: FontWeight.w400 , fontSize: 13.r ) ,
            //                   border: OutlineInputBorder(
            //                     borderRadius: BorderRadius.circular(14),
            //                     borderSide: BorderSide.none
            //                   )
            //                 ),

            //             ),
            //     ),
            //   ),
            // ),
          ],
        ),
      );
    }

    return Backgroundscreen(
        page: Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(leading: customBackButton(context)),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.r),
        child: Column(
          children: [
            Align(
                alignment: Alignment.centerLeft,
                child: title("Request Cancellation", context)),
            Container(
              margin: EdgeInsets.symmetric(vertical: 20.r),
              decoration: BoxDecoration(
                  border: Border.all(
                      color: ColorConstants.primaryColor, width: 1.r),
                  borderRadius: BorderRadius.circular(10.r)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6.r),
                child: IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                            width: 7.r, color: ColorConstants.primaryColor),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 15.r, vertical: 10.r),
                            child: RichText(
                                softWrap: true,
                                text: TextSpan(
                                    style: TextStyle(
                                        color: ColorConstants.bigTextColor,
                                        // color: Colors.black54,
                                        fontSize: 13.r,
                                        height: 1.15.r,
                                        fontWeight: FontWeight.w500),
                                    text:
                                        "Please refuse the order if Appi-fy’s delivery partner attempts delivery. If you have already paid, we will initiate a ",
                                    children: [
                                      TextSpan(
                                          text:
                                              'refund within 5-7 business days',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              height: 1.2.r))
                                    ])),
                          ),
                        ),
                      ]),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.r),
              decoration: BoxDecoration(
                color: ColorConstants.boxColor,
                // color: Colors.white,
                borderRadius: BorderRadius.circular(10.r),
                boxShadow: ColorConstants.boxShadow,
              ),
              child: OrderItemsList(order: order, showdivider: false),
            ),
            GestureDetector(
              onTap: () => showCancellationList(),
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 20.r),
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: ColorConstants.primaryColor,
                      // color: Colors.blue,
                      width: 1.r),
                  color: const Color.fromRGBO(225, 243, 255, 0.5),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Semantics(
                  identifier: "btn_cancellation_reason",
                  button: true,
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      Expanded(
                          child: Obx(
                        () => Text(
                            orderController.cancelReason.value.isEmpty
                                ? "Cancellation reason"
                                : orderController.cancelReason.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14.r,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87)),
                      )),
                      SvgPicture.asset(
                          "lib/assets/icons/minimalist/chevron-down-outline.svg",
                          width: 18.r,
                          color: Colors.black54)
                    ],
                  ),
                ),
              ),
            ),
            Obx(() => orderController.cancelReason.value == "Other"
                ? cancelReasonWidget()
                : const SizedBox()),
            SizedBox(
              width: 170.r,
              child: Obx(
                () => customElevatedButton(
                    isSmall: true,
                    backColor: orderController.cancelReason.value.isEmpty
                        ? ColorConstants.primaryColor.withOpacity(0.6)
                        : ColorConstants.primaryColor,
                    text: "Request cancellation",
                    onTap: () {
                      if (orderController.cancelReason.value.isEmpty) {
                        return;
                      }
                      if (orderController.cancelReason.value == "Other") {
                        final validRes = formkey.currentState?.validate();
                        if (validRes != true) {
                          return;
                        }
                        formkey.currentState!.save();
                      }

                      overlayLoading(orderController.cancelOrder(
                          orderId: order.orderID,
                          orderHistory: order,
                          onError: (msg) =>
                              overlaySnackBar(message: msg, error: true),
                          onSuccess: () => Get.offUntil(
                              GetPageRoute(
                                  page: () => CancelSuccessPage(order: order)),
                              (route) => route.isFirst)));
                    }),
              ),
            ),
            SizedBox(height: 50.r)
          ],
        ),
      ),
    ));
  }
}
