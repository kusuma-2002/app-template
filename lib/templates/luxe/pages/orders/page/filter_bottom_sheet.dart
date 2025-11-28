import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/order_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';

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
              Text(
                'Filters',
                style: TextStyle(
                  fontFamily: "Lato",
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10.h),
              ...OrderTypes.values.map((status) => Column(
                    children: [
                      Obx(() =>
                          _buildFilterOption(status, status.name, context)),
                      const Divider(),
                    ],
                  )),
              SizedBox(
                height: 13.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: customOutlineButton(
                      onTap: () {
                        final controller = Get.find<OrderController>();
                        controller.resetOrderFilters();
                        overlayLoading(controller.getPaginatedOrders(
                            pageNo: 1, isReset: true));
                        Get.back();
                      },
                      text: 'Reset',
                      outlineColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.primaryColor
                              : ColorConstantsdarkThemeT3.primaryColor,
                    ),
                  ),
                  SizedBox(
                    width: 15.w,
                  ),
                  Expanded(
                    child: Obx(() {
                      final hasSelection = _tempSelectedStatuses.isNotEmpty;
                      final backgroundColor = hasSelection
                          ? (Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.primaryColor
                              : ColorConstantsdarkThemeT3.primaryColor)
                          : (Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.primaryColor
                                  .withOpacity(0.4)
                              : ColorConstantsdarkThemeT3.primaryColor
                                  .withOpacity(0.4));

                      final textColor = hasSelection
                          ? (Theme.of(context).brightness == Brightness.light
                              ? Colors.white
                              : ColorConstantsdarkThemeT3.textColor)
                          : (Theme.of(context).brightness == Brightness.light
                              ? Colors.white
                              : ColorConstantsdarkThemeT3.textColor);

                      return customElevatedButton(
                          text: 'Apply',
                          onTap: () {
                            if (hasSelection) {
                              controller.resetOrderFilters();
                              controller
                                  .updateSelectedStatus(_tempSelectedStatuses);
                              overlayLoading(controller.getPaginatedOrders(
                                  pageNo: 1, isReset: true));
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
                  ),
                ],
              ),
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
              width: 24.r,
              height: 24.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? ColorConstantsdarkThemeT3.primaryColor
                        : ColorConstantsThemeT3.primaryColor)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? (Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkThemeT3.primaryColor
                          : ColorConstantsThemeT3.primaryColor)
                      : (Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkThemeT3.textColor
                          : ColorConstantsThemeT3.disabledColor),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: isSelected
                  ? Icon(Icons.check,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsdarkThemeT3.textColor
                          : ColorConstantsThemeT3.textColor,
                      size: 18)
                  : null,
            ),
            SizedBox(width: 16.w),
            Text(
              label,
              style: TextStyle(
                fontFamily: "Lato",
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.textColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
