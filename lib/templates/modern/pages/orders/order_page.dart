import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/debouncer_class.dart';
import 'package:new_big_boss/models/order_preview_model.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../../widgets/no_orders_widget.dart';
import 'page/filter_bottom_sheet.dart';
import 'page/orders_list_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late ScrollController scrollController;
  late TextEditingController searchController;
  late OrderController controller;
  final _debouncer = DebouncerService(delay: Duration(milliseconds: 800));

  Future<void> onSearchChanged() async {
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
    controller = Get.find<OrderController>();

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

    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // Build the search bar (same as your original design)
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.r, vertical: 8.r),
      child: Container(
        height: 56.r,
        decoration: BoxDecoration(
          border: Border.all(
            color: ColorConstantsTheme.inputTextBoxBorderColor,
          ),
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Row(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.r),
              child: SvgPicture.asset(
                'lib/assets/icons/modern/search_dark.svg',
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.subtextColor
                    : ColorConstantsdarkTheme.subtextColor,
              ),
            ),
            Expanded(
              child: TextField(
                controller: searchController,
                cursorColor: ColorConstantsTheme.primaryColor,
                decoration: const InputDecoration(
                  hintText: 'Search',
                  border: InputBorder.none,
                ),
                onChanged: (v) => onSearchChanged(),
              ),
            ),
            _buildFilterButton(context),
          ],
        ),
      ),
    );
  }

  // Build the filter button (same as original)
  Widget _buildFilterButton(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: SvgPicture.asset(
            "lib/assets/icons/modern/filter.svg",
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor
                : ColorConstantsdarkTheme.textColor,
          ),
          onPressed: () => _showFilterBottomSheet(context),
        ),
        Obx(() {
          return controller.selectedStatuses.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text(
                    '(${controller.selectedStatuses.length})',
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                    ),
                  ),
                )
              : Container();
        })
      ],
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    FocusScope.of(context).unfocus();

    Get.bottomSheet(
      const FilterBottomSheet(),
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsTheme.backgroundBoxColor
          : ColorConstantsdarkTheme.backgroundBoxColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(left: 5),
          child: Text(
            'My Orders',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.textColor
                  : ColorConstantsdarkTheme.textColor,
            ),
          ),
        ),
      ),
      body: RefreshIndicator.adaptive(
        displacement: 100.r,
        edgeOffset: 0.r,
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsTheme.primaryColor
            : ColorConstantsdarkTheme.primaryColor,
        onRefresh: () async {
          controller.pageNo.value = 1;
          await controller.getPaginatedOrders(
            pageNo: 1,
          );
          if (scrollController.hasClients) {
            scrollController.jumpTo(0);
          }
        },
        child: GetBuilder<OrderController>(
          id: "order-list",
          builder: (_) {
            final MemberController memberController = Get.find();
            if (memberController == null || memberController.member == null) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(child: const NoOrdersWidget()),
                ],
              );
            }
            return ListView.builder(
              controller: scrollController,
              itemCount: controller.getFilterOrderList.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildSearchBar(context);
                }

                if (index == controller.getFilterOrderList.length + 1) {
                  if (controller.hasMoreOrders) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 60.r),
                      child: customLoading(),
                    );
                  }

                  if (controller.getFilterOrderList.isEmpty) {
                    if (controller.searchQuery.isNotEmpty ||
                        controller.selectedStatuses.isNotEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 210.h,
                              width: 210.w,
                              child: SvgPicture.asset(
                                Theme.of(context).brightness == Brightness.light
                                    ? "lib/assets/images/modern/orders.svg"
                                    : "lib/assets/images/modern/orders.svg",
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Sorry! We couldn’t find any matching results',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: "Lato Italic",
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  }

                  if (controller.getFilterOrderList.isEmpty) {
                    return Center(child: NoOrdersWidget());
                  }

                  return SizedBox(height: 100.h);
                }

                if (controller.getFilterOrderList.isEmpty ||
                    index - 1 >= controller.getFilterOrderList.length) {
                  return const SizedBox();
                }

                final orderInfo = OrderPreviewModel.fromJson(
                  controller.getFilterOrderList[index - 1].toJson(),
                );
                return OrderListItem(order: orderInfo);
              },
            );
          },
        ),
      ),
    );
  }
}
