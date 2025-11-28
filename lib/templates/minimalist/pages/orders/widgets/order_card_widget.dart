import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../controller/order_controller.dart';
import '../../../../../models/order_preview_model.dart';

class OrderCard extends StatefulWidget {
  final OrderPreviewModel order;

  const OrderCard({Key? key, required this.order}) : super(key: key);

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  final OrderController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: EdgeInsets.symmetric(vertical: 4.r),
        child: Container(
          width: 343.w,
          height: 96.h,
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(8.r)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        enabled: true,
                        identifier: 'img_product',
                        child: Container(
                          width: 80.w,
                          height: 80.h,
                          margin: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6.r),
                            image: DecorationImage(
                              fit: BoxFit.cover,
                              image: CachedNetworkImageProvider(
                                widget.order.imageName,
                                errorListener: (_) {},
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Padding(
                        padding: EdgeInsets.only(top: 10.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              enabled: true,
                              child: SizedBox(
                                width: 200.w,
                                child: Text(
                                  '${widget.order.orderStatusDescription} on  ${DateFormat("MMM d, y").format(DateTime.parse(widget.order.orderDate))}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.sp,
                                    color: controller.getStatusColor(
                                        widget.order.orderStatusGroup,
                                        Get.theme),
                                  ),
                                  // overflow: TextOverflow.ellipsis,
                                ),

                                //     Text.rich(
                                //   TextSpan(
                                //     children: [
                                //       TextSpan(
                                //         text:
                                //             '${widget.order.orderStatusDescription} ',
                                //         style: TextStyle(
                                //           fontWeight: FontWeight.w700,
                                //           fontSize: 16.sp,
                                //           color: widget.controller
                                //               .getStatusColor(
                                //                   widget.order.orderStatus),
                                //         ),
                                //       ),
                                //       TextSpan(
                                //         text:
                                //             'on ${DateFormat("MMM d, y").format(DateTime.parse(widget.order.orderDate))}',
                                //         style: TextStyle(
                                //           fontWeight: FontWeight.w700,
                                //           fontSize: 12.sp,
                                //           color: widget.controller
                                //               .getStatusColor(
                                //                   widget.order.orderStatus),
                                //         ),
                                //       ),
                                //     ],
                                //   ),
                                // ),
                              ),
                            ),
                            SizedBox(
                              height: 6.h,
                            ),
                            SizedBox(
                              width: 200.w,
                              child: Semantics(
                                enabled: true,
                                child: Text(
                                  widget.order.productDescription,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: const Color.fromRGBO(0, 18, 30, 1),
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ),
                            ),
                            Semantics(
                              enabled: true,
                              child: Text(
                                'Order#: ${widget.order.orderNo}',
                                style: TextStyle(
                                  color: const Color.fromRGBO(53, 70, 81, 1),
                                  fontSize: 10.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Transform.translate(
                    offset: Offset(0, -4.h),
                    child: Semantics(
                      button: true,
                      onTap: () =>
                          FocusScope.of(context).requestFocus(FocusNode()),
                      enabled: true,
                      identifier: 'btn_chevron',
                      child: Icon(
                        Icons.chevron_right,
                        color: const Color.fromRGBO(171, 171, 171, 1),
                        size: 24.sp,
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      )
    ]);
  }
}
