import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/templates/professional/widgets/app_bar.dart';
import 'package:new_big_boss/templates/professional/widgets/no_orders_widget.dart';
import '../../../../models/debouncer_class.dart';
import '../../../../models/order_preview_model.dart';
import '../../widgets/mini_widget.dart';
import 'page/filter_bottom_sheet.dart';
import 'page/orders_list_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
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
    // controller.resetOrderState();

    controller.resetOrderState();

    scrollController = ScrollController();
    searchController = TextEditingController();
    controller.getPaginatedOrders(
      pageNo: 1,
    );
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
    // _debouncer.dispose();

    super.dispose();
  }

  Widget searchWidget() {
    return Padding(
        padding:
            EdgeInsets.only(top: 16.0.r, bottom: 16.r, right: 16.r, left: 20.r),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border:
                        Border.all(color: ColorConstantsThemeT2.borderColor)),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: SvgPicture.asset(
                        'lib/assets/icons/professional/searcht2.svg',
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.subtextColor
                            : ColorConstantsdarkThemeT2.subtextColor,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search',
                          border: InputBorder.none,
                        ),
                        onChanged: (value) {
                          onSearchChanged();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Stack(
              children: [
                IconButton(
                  icon: SvgPicture.asset(
                    width: 20.r,
                    height: 16.r,
                    "lib/assets/icons/professional/filter_alt.svg",
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.subtextColor
                        : ColorConstantsdarkThemeT2.subtextColor,
                  ),
                  onPressed: () {
                    _showFilterDialogBox(context);
                  },
                ),
                Obx(() {
                  return controller.selectedStatuses.isNotEmpty
                      ? Positioned(
                          top: 0,
                          bottom: 20.r,
                          right: 8.r,
                          child: CircleAvatar(
                              radius: 5.r,
                              backgroundColor:
                                  const Color.fromRGBO(179, 38, 30, 1)),
                        )
                      : const SizedBox();
                })
              ],
            ),
          ],
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: customAppBar(context, title: "Orders"),
      body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: RefreshIndicator.adaptive(
              displacement: 100.r,
              edgeOffset: 0.r,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.primaryColor
                  : ColorConstantsdarkThemeT2.primaryColor,
              onRefresh: () async {
                controller.pageNo.value = 1;
                await controller.getPaginatedOrders(pageNo: 1, isReset: true);
                if (scrollController.hasClients) {
                  scrollController.jumpTo(0);
                }
                // scrollController.jumpTo(0);
              },
              child: GetBuilder<OrderController>(
                id: "order-list",
                builder: (controller) {
                  final MemberController memberController = Get.find();
                  if (memberController == null ||
                      memberController.member == null) {
                    return const NoOrdersWidget();
                  }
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
                                  padding:
                                      EdgeInsets.only(top: 60.r, bottom: 70.r),
                                  child: customLoading()));
                        }
                        if (controller.getFilterOrderList.isEmpty &&
                            memberController.member == null) {
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  height: 382.r,
                                  child: SvgPicture.asset(
                                    fit: BoxFit.cover,
                                    Theme.of(context).brightness ==
                                            Brightness.light
                                        ? "lib/assets/icons/professional/no_orders.svg"
                                        : "lib/assets/icons/professional/no_orders_dark.svg",
                                  ),
                                ),
                                SizedBox(height: 5.r),
                                Text(
                                  'Sorry! We couldn’t find any matching results',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        fontSize: 18,
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.textColor
                                            : ColorConstantsdarkThemeT2
                                                .textColor,
                                        fontFamily: "Plus Jakarta Sans italic",
                                      ),
                                ),
                              ],
                            ),
                          );
                        }
                        if (controller.getFilterOrderList.isEmpty) {
                          return NoOrdersWidget();
                        }
                        return SizedBox(height: 12.r);
                      }
                      final orderInfo = OrderPreviewModel.fromJson(
                        controller.getFilterOrderList[index - 1].toJson(),
                      );
                      return OrderListItem(order: orderInfo);
                    },
                  );
                },
              ))),
    );
  }

  void _showFilterDialogBox(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT2.backgroundBoxColor
              : ColorConstantsdarkThemeT2.backgroundBoxColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.all(20),
          child: const FilterDialogBox(),
        );
      },
    );
  }
}
