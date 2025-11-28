import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/models/debouncer_class.dart';
import 'package:shimmer/main.dart';
// import 'package:new_big_boss/templates/base/pages/orders/pages/order_detail_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/enum.dart';
import '../../../../controller/order_controller.dart';
import '../../../../models/order_preview_model.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import '../background_screen.dart';
import 'pages/order_detail_page.dart';
import 'widgets/no_orders_widget.dart';
import 'widgets/order_card_widget.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // OrderController controller = Get.find();
  late OrderController controller;
  late TextEditingController searchController;
  late ScrollController scrollController;
  final _debouncer = DebouncerService(delay: const Duration(milliseconds: 800));

  Future onSearchChanged() async {
    _debouncer.run((currentText) async {
      controller.resetSearchState();
      final trimmed = currentText;
      controller.searchQuery.value = trimmed;
      controller.pageNo.value = 1;
      overlayLoading(controller.getPaginatedOrders(
          pageNo: controller.pageNo.value, isReset: true));
    }, searchController.text);
  }

  @override
  void initState() {
    super.initState();
    controller = Get.find<OrderController>();
    controller.resetOrderState();
    scrollController = ScrollController();
    searchController = TextEditingController();
    controller.getPaginatedOrders(pageNo: 1);
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
              scrollController.offset &&
          controller.hasMoreOrders) {
        controller.pageNo.value = controller.pageNo.value + 1;
        controller.getPaginatedOrders(pageNo: controller.pageNo.value);
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Widget searchWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Semantics(
            identifier: 'input_search_by_productname_orderid',
            child: SizedBox(
              width: 250.w,
              child: SearchBar(
                  controller: searchController,
                  hintText: 'Search by product or order#',
                  side: WidgetStateProperty.all(
                    BorderSide(
                      color: ColorConstants.ordersBorderColor,
                      width: 1.r,
                    ),
                  ),
                  hintStyle: WidgetStateProperty.all(
                    TextStyle(
                      color: const Color.fromRGBO(158, 173, 183, 1),
                      fontSize: 14.sp,
                    ),
                  ),
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        excludeSemantics: true,
                        child: SvgPicture.asset(
                          "lib/assets/icons/minimalist/Left Icons - Container.svg",
                          width: 24.r,
                          height: 24.r,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  elevation: WidgetStateProperty.all(0),
                  // backgroundColor: WidgetStateProperty.all(
                  //   const Color.fromRGBO(255, 255, 255, 1),
                  // ),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onChanged: (v) {
                    // controller.filterOrders(v);
                    onSearchChanged();
                  }),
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
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: ColorConstants.boxColor,
                border: Border.all(color: ColorConstants.ordersBorderColor),
              ),
              child: PopupMenuButton<OrderTypes>(
                color: ColorConstants.boxColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    color: ColorConstants.ordersBorderColor,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                offset: Offset(0, 38.r),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  // mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SvgPicture.asset(
                      "lib/assets/icons/Filter-1.svg",
                      width: 16.r,
                      height: 16.r,
                    ),
                    Obx(() {
                      final count = controller.selectedStatuses.length;
                      return count > 0
                          ? Text(
                              "($count)",
                              style: TextStyle(fontSize: 15.r),
                            )
                          : const SizedBox.shrink();
                    }),
                  ],
                ),
                itemBuilder: (context) => OrderTypes.values.map((status) {
                  return PopupMenuItem<OrderTypes>(
                    enabled: false,
                    child: Obx(() {
                      final isSelected =
                          controller.selectedStatuses.contains(status);
                      return Row(
                        children: [
                          Transform.scale(
                            scale: 1.1.r,
                            child: Checkbox(
                              activeColor: ColorConstants.primaryTextColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              side: BorderSide(
                                width: 1.r,
                                color: const Color.fromRGBO(0, 0, 0, 0.75),
                              ),
                              value: isSelected,
                              onChanged: (bool? value) {
                                if (value == true) {
                                  controller.selectedStatuses.add(status);
                                } else {
                                  controller.selectedStatuses.remove(status);
                                }
                                onSearchChanged();
                                // controller.filterOrderStatus();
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
                    }),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Future<void> onOrderClick(OrderPreviewModel orderInfo) async {
      final order = await controller.getOrderInfo(
          orderId: orderInfo.orderID,
          onError: (msg) => overlaySnackBar(message: msg, error: true));
      if (order != null) {
        Future.delayed(
            const Duration(milliseconds: 200),
            () => Get.to(() => OrderDetailsPage(
                orderID: orderInfo.orderID,
                orderStatusCode: order.orderStatus,
                order: order)));
      }
    }

    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          toolbarHeight: 50.h,
          backgroundColor: ColorConstants.scaffoldBgColor,
          // backgroundColor: Colors.white,
          titleSpacing: 25.w,
          title: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Orders',
              style: TextStyle(
                  color: ColorConstants.bigTextColor,
                  // color: const Color.fromRGBO(0, 18, 30, 1),
                  fontSize: 32.r,
                  fontWeight: FontWeight.w300),
            ),
          ),
          elevation: 0,
        ),
        body: RefreshIndicator.adaptive(
            displacement: 50.r,
            edgeOffset: 0.r,
            color: ColorConstants.primaryColor,
            onRefresh: () async {
              await controller.getAllOrderList(
                  onError: (msg) => overlaySnackBar(message: msg, error: true));
            },
            child: GetBuilder<OrderController>(
                // id: 'reload-orders',
                id: "order-list",
                builder: (_) {
                  final MemberController memberController = Get.find();
                  if (memberController == null ||
                      memberController.member == null) {
                    return const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [Center(child: NoOrdersWidget())],
                    );
                  }
                  // return FutureBuilder(
                  //     future: controller.getAllOrderList(
                  //         onError: (msg) =>
                  //             overlaySnackBar(message: msg, error: true)),
                  //     builder: (context, snapshot) {
                  //       if (snapshot.connectionState ==
                  //           ConnectionState.waiting) {
                  //         return Center(
                  //           child: customLoading(),
                  //         );
                  //       }
                  //       return Padding(
                  //         padding: EdgeInsets.symmetric(
                  //           horizontal: 16.r,
                  //         ),
                  //         child: Column(
                  //           children: [
                  //             // OrderFilteration(),

                  //             Expanded(
                  //               child: Container(
                  //                 constraints: BoxConstraints(maxWidth: 600.r),
                  //                 child: Obx(() {
                  //                   if (controller.isLoading) {
                  //                     return const SizedBox();
                  //                   }
                  //                   if (controller.getAllOrdersList.isEmpty) {
                  //                     return const Center(
                  //                       child: NoOrdersWidget(),
                  //                     );
                  //                   }
                  //                   if (controller.getFilterOrderList.isEmpty) {
                  //                     return Center(
                  //                       child: Text(
                  //                           'Sorry! We couldn’t find any matching results',
                  //                           textAlign: TextAlign.center,
                  //                           style: TextStyle(
                  //                               color:
                  //                                   ColorConstants.primaryColor,
                  //                               fontSize: 19.r,
                  //                               height: 1.09.r)),
                  //                     );
                  //                   }

                  //                   return ListView.builder(
                  //                       itemCount: controller
                  //                           .getFilterOrderList.length,
                  //                       itemBuilder: (context, index) {
                  //                         final orderInfo =
                  //                             OrderPreviewModel.fromJson(
                  //                                 controller
                  //                                     .getFilterOrderList[index]
                  //                                     .toJson());
                  //                         return GestureDetector(
                  //                             onTap: () => overlayLoading(
                  //                                 onOrderClick(orderInfo)),
                  //                             child:
                  //                                 OrderCard(order: orderInfo));
                  //                       });
                  //                 }),
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       );
                  //     });
                  return ListView.builder(
                    controller: scrollController,
                    itemCount: controller.getFilterOrderList.length + 2,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return searchWidget();
                      }

                      if (index == controller.getFilterOrderList.length + 1) {
                        if (controller.hasMoreOrders) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: 60.r, bottom: 70.r),
                              child: customLoading(),
                            ),
                          );
                        }
                        if (controller.getFilterOrderList.isEmpty) {
                          if (controller.searchQuery.isNotEmpty ||
                              controller.selectedStatuses.isNotEmpty) {
                            return SizedBox(
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: Center(
                                child: Text(
                                  'Sorry! We couldn’t find any matching results',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ColorConstants.primaryColor,
                                    fontSize: 19.r,
                                    height: 1.09.r,
                                  ),
                                ),
                              ),
                            );
                          }
                        }
                        if (controller.getFilterOrderList.isEmpty) {
                          return const Center(child: NoOrdersWidget());
                        }
                        return SizedBox(height: 100.r);
                      }

                      final orderInfo = OrderPreviewModel.fromJson(
                        controller.getFilterOrderList[index - 1].toJson(),
                      );

                      return GestureDetector(
                        onTap: () => overlayLoading(onOrderClick(orderInfo)),
                        child: OrderCard(
                            order: controller.getFilterOrderList[index - 1]),
                      );
                    },
                  );
                })),
      ),
    );
  }
}
