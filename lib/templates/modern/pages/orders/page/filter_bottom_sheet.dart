import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/order_controller.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  final RxList<OrderTypes> _tempSelectedStatuses = <OrderTypes>[].obs;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<OrderController>();

    _tempSelectedStatuses.value = List.from(controller.selectedStatuses);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderController>();

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final controller = Get.find<OrderController>();
                      controller.resetOrderFilters();
                      // overlayLoading(controller.getPaginatedOrders(
                      //     pageNo: 1, isReset: true));
                      controller.getPaginatedOrders(pageNo: 1, isReset: true);
                      Get.back();
                    },
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Theme.of(context).brightness == Brightness.light
                            ? Colors.red
                            : Colors.redAccent,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              ...OrderTypes.values.map((status) => Column(
                    children: [
                      Obx(() =>
                          _buildFilterOption(status, status.name, context)),
                      const Divider(),
                    ],
                  )),
              Obx(() {
                final hasSelection = _tempSelectedStatuses.isNotEmpty;
                final backgroundColor = hasSelection
                    ? (Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.primaryColor
                        : ColorConstantsdarkTheme.primaryColor)
                    : (Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.primaryColor.withOpacity(0.4)
                        : ColorConstantsdarkTheme.primaryColor
                            .withOpacity(0.4));

                final textColor = hasSelection
                    ? (Theme.of(context).brightness == Brightness.light
                        ? Colors.white
                        : ColorConstantsdarkTheme.textColor)
                    : (Theme.of(context).brightness == Brightness.light
                        ? Colors.white
                        : ColorConstantsdarkTheme.textColor);

                return customElevatedButton(
                    text: 'Apply',
                    onTap: () {
                      // TODO : NEED TO LOOK INTO THE FILTERING
                      if (hasSelection) {
                        controller.resetOrderFilters();
                        controller.updateSelectedStatus(_tempSelectedStatuses);
                        // overlayLoading(controller.getPaginatedOrders(
                        //     pageNo: 1, isReset: true));
                        controller.getPaginatedOrders(pageNo: 1, isReset: true);
                        final filterCount = _tempSelectedStatuses.length;
                        final message = filterCount == 1
                            ? '$filterCount filter has been successfully applied!'
                            : '$filterCount filters have been successfully applied!';

                        overlaySnackBar(
                          message: message,
                          error: false,
                        );

                        Get.back();
                      }
                    },
                    textColor: textColor,
                    backColor: backgroundColor);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(
      OrderTypes status, String label, BuildContext context) {
    final isSelected = _tempSelectedStatuses.contains(status);

    return InkWell(
      onTap: () {
        if (isSelected) {
          _tempSelectedStatuses.remove(status);
        } else {
          _tempSelectedStatuses.add(status);
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
        child: Row(
          children: [
            Container(
              width: 22.r,
              height: 22.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? ColorConstantsdarkTheme.primaryColor
                        : ColorConstantsTheme.primaryColor)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? (Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkTheme.primaryColor
                          : ColorConstantsTheme.primaryColor)
                      : (Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkTheme.textColor
                          : ColorConstantsTheme.subtextColor),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: isSelected
                  ? Icon(Icons.check,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsdarkTheme.textColor
                          : ColorConstantsTheme.textColor,
                      size: 18)
                  : null,
            ),
            SizedBox(width: 16.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.textColor
                    : ColorConstantsdarkTheme.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
