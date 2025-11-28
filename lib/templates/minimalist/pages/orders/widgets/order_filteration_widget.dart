import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../constants/enum.dart';
import '../../../../../controller/order_controller.dart';

class OrderFilteration extends StatelessWidget {
  OrderController orderController = Get.find();

  OrderFilteration({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: IntrinsicHeight(
            child: Row(children: [
              Container(
                padding: EdgeInsets.symmetric(vertical: 8.r, horizontal: 8.r),
                width: 80.w,
                height: 35.h,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(255, 255, 255, 1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                  border:
                      Border.all(color: const Color.fromRGBO(211, 225, 234, 1)),
                ),
                child: Text(
                  "Search by",
                  style:
                      TextStyle(color: const Color(0xFF697984), fontSize: 14.r),
                ),
              ),
              const VerticalDivider(
                width: 0.5,
                color: Color.fromRGBO(211, 225, 234, 1),
                thickness: 1,
              ),
              // Semantics(
              //   identifier: 'btn_search_by_pro_orderid',
              //   button: true,
              //   enabled: true,
              //   focusable: true,
              //   onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
              //   excludeSemantics: true,
              //   child: Container(
              //     width: 150.w,
              //     height: 35.h,
              //     decoration: BoxDecoration(
              //       color: const Color.fromRGBO(255, 255, 255, 1),
              //       borderRadius: const BorderRadius.only(
              //         topRight: Radius.circular(12),
              //         bottomRight: Radius.circular(12),
              //       ),
              //       border: Border.all(
              //         color: const Color.fromRGBO(211, 225, 234, 1),
              //       ),
              //     ),
              //     child: Obx(
              //       () => PopupMenuButton<OrderSearchBy>(
              //         color: Colors.white,
              //         elevation: 0,
              //         shape: RoundedRectangleBorder(
              //             side: const BorderSide(
              //               color: Color.fromRGBO(211, 225, 234, 1),
              //             ),
              //             borderRadius: BorderRadius.only(
              //                 topRight: Radius.circular(12.r),
              //                 bottomLeft: Radius.circular(12.r),
              //                 bottomRight: Radius.circular(12.r))),
              //         offset: Offset(0, 38.r),
              //         icon: Row(
              //           mainAxisAlignment: MainAxisAlignment.spaceAround,
              //           children: [
              //             Text(
              //               orderController.searchByType ==
              //                       OrderSearchBy.orderNumber
              //                   ? 'Order Number'
              //                   : 'Product Name',
              //               style: const TextStyle(
              //                   color: Color(0xFF697984), fontSize: 15),
              //             ),
              //             SvgPicture.asset(
              //               "lib/assets/icons/minimalist/RightIcon.svg",
              //               width: 16.r,
              //               height: 16.r,
              //             ),
              //           ],
              //         ),
              //         onSelected: (OrderSearchBy value) {
              //           orderController.updateSearchType(value);
              //         },
              //         itemBuilder: (context) => [
              //           const PopupMenuItem(
              //             value: OrderSearchBy.orderNumber,
              //             child: Text(
              //               'Order number',
              //               style: TextStyle(fontSize: 16),
              //             ),
              //           ),
              //           const PopupMenuItem(
              //             value: OrderSearchBy.productName,
              //             child: Text(
              //               'Product name',
              //               style: TextStyle(
              //                 fontSize: 16,
              //               ),
              //             ),
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
            ]),
          ),
        ),
        Semantics(
          identifier: 'btn_filter_products',
          button: true,
          enabled: true,
          focusable: true,
          onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
          excludeSemantics: true,
          child: Container(
            width: orderController.selectedStatuses.isNotEmpty ? 70.w : 55.w,
            height: 35.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
              border: Border.all(color: const Color.fromRGBO(211, 225, 234, 1)),
            ),
            child: Obx(() => PopupMenuButton<OrderTypes>(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(
                        color: Color.fromRGBO(211, 225, 234, 1)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  offset: Offset(0, 38.r),
                  icon: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      SvgPicture.asset(
                        "lib/assets/icons/Filter-1.svg",
                        width: 16.r,
                        height: 16.r,
                      ),
                      if (orderController.selectedStatuses.isNotEmpty)
                        Text(
                          "(${orderController.selectedStatuses.length.toString()})",
                          style: TextStyle(fontSize: 15.r),
                        )
                    ],
                  ),
                  itemBuilder: (context) => OrderTypes.values.map((status) {
                    return PopupMenuItem<OrderTypes>(
                      enabled: false,
                      child: StatefulBuilder(
                        builder: (context, setState) {
                          return Row(
                            children: [
                              Transform.scale(
                                scale: 1.1.r,
                                child: Checkbox(
                                  activeColor:
                                      const Color.fromRGBO(9, 59, 91, 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  side: BorderSide(
                                    width: 1.r,
                                    color: const Color.fromRGBO(0, 0, 0, 0.75),
                                  ),
                                  value: orderController.selectedStatuses
                                      .contains(status),
                                  onChanged: (bool? value) {
                                    if (orderController.selectedStatuses
                                        .contains(status)) {
                                      orderController.selectedStatuses
                                          .remove(status);
                                    }
                                    if (value == true) {
                                      orderController.selectedStatuses
                                          .add(status);
                                    } else {
                                      orderController.selectedStatuses
                                          .remove(status);
                                    }

                                    orderController.filterOrderStatus();
                                    setState(() {});
                                  },
                                ),
                              ),
                              Text(
                                status.name,
                                style: TextStyle(
                                  fontSize: 15.r,
                                  color: const Color.fromRGBO(105, 121, 132, 1),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    );
                  }).toList(),
                )),
          ),
        ),
      ],
    );
  }
}
