import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/widgets/cutom_snackbar.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/order_controller.dart';
import '../../../widgets/mini_widget.dart';

class FilterDialogBox extends StatelessWidget {
  const FilterDialogBox({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderController>();
    // Create a temporary list to hold changes before applying
    final RxList<OrderTypes> _tempSelectedStatuses =
        List<OrderTypes>.from(controller.selectedStatuses).obs;

    // Function to check if there are changes
    bool _hasChanges(List<OrderTypes> initial) {
      if (_tempSelectedStatuses.length != initial.length) return true;
      return !_tempSelectedStatuses.every(initial.contains);
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(15.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filters',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontFamily: "Montserrat",
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10.h),

              // Wrap the filter list in Obx to make it reactive
              Obx(() {
                return Column(
                  children: OrderTypes.values.map((status) {
                    return Column(
                      children: [
                        _buildFilterOption(status, status.name, context,
                            _tempSelectedStatuses),
                        const Divider(),
                      ],
                    );
                  }).toList(),
                );
              }),

              SizedBox(height: 20.h),

              // Action Buttons
              Obx(() {
                final hasChanges = _hasChanges(controller.selectedStatuses);
                final backgroundColor = hasChanges
                    ? (Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.primaryColorTop
                        : ColorConstantsdarkThemeT4.primaryColorTop)
                    : (Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.primaryColorTop.withOpacity(0.5)
                        : ColorConstantsdarkThemeT4.primaryColorTop
                            .withOpacity(0.5));
                final textColor = Colors.white;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: customOutlineButton(
                        text: 'Reset',
                        isSmall: true,
                        outlineColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT4.primaryColorBottom
                                : ColorConstantsdarkThemeT4.primaryColorBottom,
                        onTap: () {
                          // _tempSelectedStatuses.clear();
                          controller.resetOrderFilters();
                          overlayLoading(controller.getPaginatedOrders(
                              pageNo: 1, isReset: true));
                          Get.back();
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: customElevatedButton(
                        useGradient: true,
                        text: 'Apply',
                        isSmall: true,
                        textColor: textColor,
                        backColor: backgroundColor,
                        onTap: () {
                          if (hasChanges) {
                            controller.resetOrderFilters();
                            controller
                                .updateSelectedStatus(_tempSelectedStatuses);
                            overlayLoading(controller.getPaginatedOrders(
                                pageNo: 1, isReset: true));
                            final count = _tempSelectedStatuses.length;
                            final message = count == 0
                                ? 'All filters cleared. Showing all orders.'
                                : count == 1
                                    ? '$count filter applied successfully!'
                                    : '$count filters applied successfully!';
                            overlaySnackBar(message: message, error: false);
                            Get.back(); // Close dialog
                          }
                        },
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(
    OrderTypes status,
    String label,
    BuildContext context,
    RxList<OrderTypes> tempSelectedStatuses,
  ) {
    final isSelected = tempSelectedStatuses.contains(status);
    return InkWell(
      onTap: () {
        if (isSelected) {
          tempSelectedStatuses.remove(status);
        } else {
          tempSelectedStatuses.add(status);
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.r),
        child: Row(
          children: [
            Container(
              width: 24.r,
              height: 24.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? ColorConstantsdarkThemeT4.primaryColorBottom
                        : ColorConstantsThemeT4.primaryColorBottom)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? (Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkThemeT4.primaryColorBottom
                          : ColorConstantsThemeT4.primaryColorBottom)
                      : (Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkThemeT2.textColor
                          : ColorConstantsThemeT2.subtextColor),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 18.r,
                    )
                  : null,
            ),
            SizedBox(width: 16.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: "Montserrat",
                fontWeight: FontWeight.w500,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.textPrimary
                    : ColorConstantsdarkThemeT4.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
