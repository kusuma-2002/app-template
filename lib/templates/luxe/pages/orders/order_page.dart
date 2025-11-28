import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/debouncer_class.dart';
import '../../widgets/app_bar.dart';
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
  final OrderController controller = Get.find();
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
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget searchWidget() {
      return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 16.r),
          child: Column(children: [
            // OrderFilteration(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 10.r,
              children: [
                Expanded(
                  child: Semantics(
                    identifier: 'input_search_by_productname_orderid',
                    child: SizedBox(
                      height: 38.h,
                      child: SearchBar(
                          controller: searchController,
                          hintText: 'Search',
                          hintStyle: WidgetStateProperty.all(
                            TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                        .withOpacity(0.4.r)
                                    : ColorConstantsdarkThemeT3.subtextColor
                                        .withOpacity(0.4.r),
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600),
                          ),
                          onChanged: (v) {
                            onSearchChanged();
                          },
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Semantics(
                                excludeSemantics: true,
                                child: Padding(
                                  padding: EdgeInsets.only(left: 10.w),
                                  child: SvgPicture.asset(
                                    "lib/assets/icons/luxe/search.svg",
                                    width: 16.r,
                                    height: 16.r,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3.subtextColor
                                            .withOpacity(0.4.r)
                                        : ColorConstantsdarkThemeT3.subtextColor
                                            .withOpacity(0.4.r),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                            ],
                          ),
                          elevation: WidgetStateProperty.all(0),
                          backgroundColor: WidgetStateProperty.all(
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.backgroundBoxColor
                                : ColorConstantsdarkThemeT3.backgroundBoxColor,
                          ),
                          shape: WidgetStateProperty.all(
                            RoundedRectangleBorder(
                              side: BorderSide(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                        .withOpacity(0.2.r)
                                    : ColorConstantsdarkThemeT3.subtextColor,
                              ),
                              borderRadius: BorderRadius.circular(13.r),
                            ),
                          )),
                    ),
                  ),
                ),
                Semantics(
                  identifier: 'btn_filter_products',
                  button: true,
                  enabled: true,
                  focusable: true,
                  onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => showFilterBottomSheet(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          "lib/assets/icons/luxe/filter_list.svg",
                          width: 25.r,
                          height: 25.r,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT3.subtextColor
                                  : ColorConstantsdarkThemeT3.subtextColor,
                        ),
                        Obx(() {
                          final count = controller.selectedStatuses.length;
                          return count > 0
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 3),
                                  child: Text(
                                    "($count)",
                                    style: TextStyle(fontSize: 12.r),
                                  ),
                                )
                              : const SizedBox();
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ]));
    }

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? controller.getFilterOrderList.isEmpty
              ? Color.fromRGBO(246, 246, 246, 1)
              : ColorConstantsThemeT3.backgroundBoxColor
          : ColorConstantsdarkThemeT3.backgroundBoxColor,
      resizeToAvoidBottomInset: false,
      appBar: customAppBar(context, title: "Orders"),
      body: RefreshIndicator.adaptive(
          displacement: 100.r,
          edgeOffset: 0.r,
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.primaryColor
              : ColorConstantsdarkThemeT3.primaryColor,
          onRefresh: () async {
            await controller.getPaginatedOrders(pageNo: 1);
            scrollController.jumpTo(0);
          },
          child: GetBuilder<OrderController>(
              id: "order-list",
              builder: (_) {
                final MemberController memberController = Get.find();
                if (memberController == null ||
                    memberController.member == null) {
                  return Center(child: const NoOrdersWidget());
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
                        if (controller.getFilterOrderList.isEmpty) {
                          if (controller.searchQuery.isNotEmpty ||
                              controller.selectedStatuses.isNotEmpty) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 20.w, vertical: 50.h),
                              child: Column(
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    child: SvgPicture.asset(
                                      height: 210.h,
                                      width: 210.w,
                                      Theme.of(context).brightness ==
                                              Brightness.light
                                          ? "lib/assets/images/luxe/empty_orders.svg"
                                          : "lib/assets/images/luxe/empty_orders_dark.svg",
                                    ),
                                  ),
                                  Text(
                                    'Sorry! We couldn’t find any matching results',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontFamily: "Lato Italic",
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT3.primaryColor
                                            : ColorConstantsdarkThemeT3
                                                .primaryColor,
                                        fontSize: 18.r,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            );
                          }
                          if (controller.getFilterOrderList.isEmpty) {
                            return Center(child: NoOrdersWidget());
                          }
                        }
                        return SizedBox(height: 100.r);
                      }
                      return OrderListItem(
                          order: controller.getFilterOrderList[index - 1]);
                    });
              })),
    );
  }

void showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // let child handle background
      shape: const RoundedRectangleBorder(),
      builder: (BuildContext context) {
        return GetBuilder<OrderController>(
          // or just Obx if you already use it
          builder: (_) {
            return Container(
              color: Get.isDarkMode
                  ? ColorConstantsdarkThemeT3.backgroundBoxColor
                  : ColorConstantsThemeT3.backgroundBoxColor,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: const FilterBottomSheet(),
            );
          },
        );
      },
    );
  }

}
