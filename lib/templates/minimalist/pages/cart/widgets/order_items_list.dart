/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The OrderItemsList widget displays a list of items in an order, including product image, description, price, size, and quantity.
///  If showdivider is true, a divider is added between the items.
///  It uses Semantics for accessibility and also formats the price using getIndRupee.

/// Modifications:
///
///

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../utils/mini_func.dart';
import '../../../../../models/order_history_model.dart';

class OrderItemsList extends StatelessWidget {
  final OrderHistoryModel order;
  final bool showdivider;
  const OrderItemsList(
      {super.key, required this.order, this.showdivider = true});

  @override
  Widget build(BuildContext context) {
    final divider = Divider(color: Colors.black26, height: 2.r);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: order.items
          .map((item) => Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 7.r),
                    child: Row(
                      children: [
                        Container(
                          width: 55.r,
                          height: 55.r,
                          decoration: BoxDecoration(
                              color: Colors.black12,
                              borderRadius: BorderRadius.circular(5.r),
                              image: item.imageName.isNotEmpty
                                  ? DecorationImage(
                                      image: CachedNetworkImageProvider(
                                          item.imageName,
                                          errorListener: (_) {}))
                                  : null),
                        ),
                        SizedBox(width: 10.r),
                        Expanded(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                      child: Semantics(
                                          enabled: true,
                                          identifier:
                                              "txt_${item.productDescription}",
                                          child: Text(item.productDescription,
                                              maxLines: 2,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                      fontSize: 13.r,
                                                      fontWeight:
                                                          FontWeight.bold)))),
                                  SizedBox(width: 7.r),
                                  Semantics(
                                      enabled: true,
                                      identifier: "txt${item.sellingPrice}",
                                      child: Text(
                                          getIndRupee(item.sellingPrice),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                  fontSize: 14.r,
                                                  color:
                                                      ColorConstants.greenColor,
                                                  fontWeight:
                                                      FontWeight.bold))),
                                ],
                              ),
                              SizedBox(height: 5.r),
                              Row(
                                children: [
                                  Expanded(
                                      child: Semantics(
                                          enabled: true,
                                          identifier: "txt_${item.size}",
                                          child: Text("SIZE: ${item.size}",
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    fontSize: 12.r,
                                                    color: Colors.black54,
                                                  )))),
                                  Expanded(
                                      child: Semantics(
                                          enabled: true,
                                          identifier: "txt_${item.quantity}",
                                          child: Text("QTY: ${item.quantity}",
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                      fontSize: 12.r,
                                                      color: Colors.black54)))),
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  if (showdivider) divider
                ],
              ))
          .toList(),
    );
  }
}
