import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/models/debouncer_class.dart';
import 'package:new_big_boss/templates/gold/pages/orders/page/filter_bottom_sheet.dart';
import 'package:new_big_boss/templates/gold/pages/orders/page/orders_list_page.dart';
import 'package:new_big_boss/templates/gold/widgets/app_bar.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/gold/widgets/no_orders_widget.dart';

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
    // controller.resetOrderState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetOrderState();
    });
    scrollController = ScrollController();
    searchController = TextEditingController();
    controller.getPaginatedOrders(pageNo: 1, isReset: true);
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
        padding:
            EdgeInsets.only(top: 16.r, bottom: 16.r, right: 30.r, left: 20.r),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(22.r)),
                  gradient: LinearGradient(
                    begin: const Alignment(-0.999, -0.017),
                    end: const Alignment(0.999, 0.017),
                    stops: const [0.2224, 0.9977],
                    colors: [
                      Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkThemeT4.outlinePrimary
                          : ColorConstantsdarkThemeT4.outlineSecondary,
                      Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsThemeT4.outlinePrimary
                          : ColorConstantsThemeT4.outlineSecondary,
                    ],
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.all(0.6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22.r),
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.backgroundColor
                        : ColorConstantsdarkThemeT4.backgroundColor,
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: SvgPicture.asset(
                            color: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.primaryColor:ColorConstantsdarkThemeT4.primaryColor,
                          'lib/assets/icons/gold/search.svg',
                          width: 24.r,
                          height: 24.r,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          cursorColor: ColorConstantsThemeT4.primaryColorTop,
                          decoration: const InputDecoration(
                            hintText: 'Search',
                            border: InputBorder.none,
                            isDense: true,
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
            ),
            const SizedBox(
              width: 4.0,
            ),
            Semantics(
              identifier: 'btn_filter_products',
              button: true,
              enabled: true,
              focusable: true,
              onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => showFilterDialogBox(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      "lib/assets/icons/gold/instant_mix.svg",
                      width: 25.r,
                      height: 25.r,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT4.textPrimary
                          : ColorConstantsdarkThemeT4.textPrimary,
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
      );
    }

    return GetBuilder<OrderController>(
        id: "order-list",
        builder: (_) {
          final MemberController memberController = Get.find();
          if (memberController.member == null) {
            return Center(
                child: Scaffold(
              appBar: customAppBar(context, title: "Orders", centerTitle: true),
              body: Container(
                width: double.infinity,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.primaryColorBottom
                    : ColorConstantsdarkThemeT4.primaryColorBottom,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: SvgPicture.asset(
                        fit: BoxFit.cover,
                        Theme.of(context).brightness == Brightness.light
                            ? "lib/assets/icons/gold/order.svg"
                            : "lib/assets/icons/gold/orderdark.svg",
                      ),
                    ),
                    SizedBox(height: 25.r),
                    Text(
                      "No orders yet? Let’s fix that!",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 18.r,
                            fontStyle: FontStyle.italic,
                            color: ColorConstantsThemeT4.backgroundColor,
                            fontFamily: "Montserrat",
                          ),
                    ),
                    Text(
                      "Shop Now And Get The Best Deals\nDelivered To Your Doorstep!",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 18.r,
                          color: ColorConstantsThemeT4.backgroundColor,
                          fontStyle: FontStyle.italic,
                          fontFamily: "Montserrat",
                          fontWeight: FontWeight.bold),
                    )
                  ],
                ),
              ),
            ));
          }

          // If member exists but no orders and no search/filter applied, show NoOrdersWidget
          if (controller.getFilterOrderList.isEmpty &&
              controller.searchQuery.isEmpty &&
              controller.selectedStatuses.isEmpty &&
              !controller.hasMoreOrders) {
            return Scaffold(
              backgroundColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT4.backgroundColor
                  : ColorConstantsdarkThemeT4.backgroundColor,
              resizeToAvoidBottomInset: false,
              appBar: customAppBar(context, title: "Orders", centerTitle: true),
              body: const Center(child: NoOrdersWidget()),
            );
          }

          final bool isEmptyAndSearching =
              controller.getFilterOrderList.isEmpty &&
                  (controller.searchQuery.isNotEmpty ||
                      controller.selectedStatuses.isNotEmpty);

          return Scaffold(
            backgroundColor: isEmptyAndSearching
                ? (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.darkGold
                    : ColorConstantsdarkThemeT4.darkGold)
                : (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.backgroundColor
                    : ColorConstantsdarkThemeT4.backgroundColor),
            resizeToAvoidBottomInset: false,
            appBar: customAppBar(context, title: "Orders", centerTitle: true),
            body: RefreshIndicator.adaptive(
              displacement: 100.r,
              edgeOffset: 0.r,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT4.primaryColorBottom
                  : ColorConstantsdarkThemeT4.primaryColorBottom,
              onRefresh: () async {
                controller.resetOrderState();
                await controller.getPaginatedOrders(pageNo: 1);
                scrollController.jumpTo(0);
              },
              child: ListView.builder(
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
                        return Container(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: SvgPicture.asset(
                                  height: 210.h,
                                  width: 210.w,
                                  Theme.of(context).brightness ==
                                          Brightness.light
                                      ? "lib/assets/icons/gold/order.svg"
                                      : "lib/assets/icons/gold/orderdark.svg",
                                ),
                              ),
                              const SizedBox(
                                height: 50,
                              ),
                              Text(
                                'Sorry! We couldn\'t find any matching results',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: "Lato Italic",
                                  color: ColorConstantsThemeT4.backgroundColor,
                                  fontSize: 18.r,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    }
                    return SizedBox(height: 100.r);
                  }
                  return Column(
                    children: [
                      OrderListItem(
                          order: controller.getFilterOrderList[index - 1]),
                      const SizedBox(height: 5),
                    ],
                  );
                },
              ),
            ),
          );
        });
  }

  void showFilterDialogBox(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT4.backgroundColor
              : ColorConstantsdarkThemeT4.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: const FilterDialogBox(),
        );
      },
    );
  }
}
