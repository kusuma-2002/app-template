import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/order_controller.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/cutom_snackbar.dart';

class FilterDialogBox extends StatefulWidget {
  const FilterDialogBox({super.key});

  @override
  State<FilterDialogBox> createState() => _FilterDialogBoxState();
}

class _FilterDialogBoxState extends State<FilterDialogBox> {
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
        child: Container(
          width: 480,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.backgroundBoxColor ?? Colors.white
                : ColorConstantsdarkThemeT2.backgroundBoxColor ??
                    Colors.grey[900],
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...OrderTypes.values.map((status) => Column(
                    children: [
                      Obx(() =>
                          _buildFilterOption(status, status.name, context)),
                      const Divider(),
                    ],
                  )),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: customOutlineButton(
                        text: 'Reset',
                        outlineColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.primaryColor
                                : ColorConstantsdarkThemeT2.primaryColor,
                        onTap: () {
                          final controller = Get.find<OrderController>();
                          controller.resetOrderFilters();
                         controller.getPaginatedOrders(
                              pageNo: 1, isReset: true);
                          Get.back();
                        }),
                  ),
                  SizedBox(
                    width: 10.r,
                  ),
                  Expanded(
                    child: Obx(() {
                      final hasSelection = _tempSelectedStatuses.isNotEmpty;

                      final backgroundColor = hasSelection
                          ? (Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT2.primaryColor
                              : ColorConstantsdarkThemeT2.primaryColor)
                          : (Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT2.primaryColor
                                  .withOpacity(0.4)
                              : ColorConstantsdarkThemeT2.primaryColor
                                  .withOpacity(0.4));

                      final textColor = hasSelection
                          ? (Theme.of(context).brightness == Brightness.light
                              ? Colors.white
                              : ColorConstantsdarkThemeT2.textColor)
                          : (Theme.of(context).brightness == Brightness.light
                              ? Colors.white
                              : ColorConstantsdarkThemeT2.textColor);

                      return customElevatedButton(
                          backColor: backgroundColor,
                          textColor: textColor,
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
                          });
                    }),
                  )
                ],
              )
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
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? ColorConstantsdarkThemeT2.primaryColor
                        : ColorConstantsThemeT2.primaryColor)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? (Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkThemeT2.primaryColor
                          : ColorConstantsThemeT2.primaryColor)
                      : (Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkThemeT2.textColor
                          : ColorConstantsThemeT2.subtextColor),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: isSelected
                  ? Icon(Icons.check,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsdarkThemeT2.textColor
                          : ColorConstantsThemeT2.textColor,
                      size: 18)
                  : null,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.textColor
                    : ColorConstantsdarkThemeT2.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
