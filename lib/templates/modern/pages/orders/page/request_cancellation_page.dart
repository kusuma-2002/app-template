import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/order_history_model.dart';
import 'package:new_big_boss/templates/modern/pages/home/home_page.dart';
import 'package:new_big_boss/templates/modern/widgets/reactive_textfield.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../controller/order_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/miniwidgets.dart';

class RequestCancellationPage extends StatefulWidget {
  final OrderHistoryModel order;
  const RequestCancellationPage({super.key, required this.order});

  @override
  State<RequestCancellationPage> createState() =>
      _RequestCancellationPageState();
}

class _RequestCancellationPageState extends State<RequestCancellationPage> {
  final OrderController controller = Get.find<OrderController>();
  final MainPageController mainPageController = Get.find<MainPageController>();

  final reasonList = const [
    "Ordered by mistake",
    'Item (s) would not arrive on time',
    'Shipping cost is too high',
    'Item price is too high',
    'Found cheaper somewhere else',
    'Need to change shipping address',
    'Need to change billing address',
    'Need to change payment method',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    controller.initCancellationForm();
  }

  bool _isFormValid() {
    final selectedReason =
        controller.cancellationForm.control('selectedReason').value as String?;

    if (selectedReason == null || selectedReason.isEmpty) {
      return false;
    }

    if (selectedReason == 'Others') {
      final otherReason =
          controller.cancellationForm.control('otherReason').value as String?;
      return otherReason != null && otherReason.trim().isNotEmpty;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Reason',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor
                : ColorConstantsdarkTheme.textColor,
          ),
        ),
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: ReactiveForm(
              formGroup: controller.cancellationForm,
              child: Column(
                children: [
                  ...reasonList.map((reason) {
                    final isOthers = reason == 'Others';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ReactiveFormField(
                          formControlName: 'selectedReason',
                          builder: (field) {
                            final isSelected = field.value == reason;
                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (_) {
                                field.control.value = reason;
                                if (reason != 'Others') {
                                  controller.cancellationForm
                                      .control('otherReason')
                                      .reset();
                                }
                              },
                              title: Text(
                                reason,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsTheme.textColor
                                      : ColorConstantsdarkTheme.textColor,
                                ),
                              ),
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              checkboxShape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              activeColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.primaryColor
                                  : ColorConstantsdarkTheme.primaryColor,
                              checkColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsdarkTheme.textColor
                                  : ColorConstantsTheme.textColor,
                              tileColor: isSelected
                                  ? (Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsTheme.primaryColor
                                          .withOpacity(0.1)
                                      : ColorConstantsdarkTheme.primaryColor
                                          .withOpacity(0.1))
                                  : null,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            );
                          },
                        ),
                        if (isOthers)
                          ReactiveValueListenableBuilder<String>(
                            formControlName: 'selectedReason',
                            builder: (context, control, child) {
                              return control.value == 'Others'
                                  ? ReactiveCustomTextField(
                                      formControl: controller.cancellationForm
                                              .control('otherReason')
                                          as FormControl<String>,
                                      hintText: 'Enter your reason',
                                    )
                                  : const SizedBox.shrink();
                            },
                          ),
                      ],
                    );
                  }).toList(),
                  SizedBox(height: 20.h),
                  ReactiveFormConsumer(
                    builder: (context, form, child) {
                      final isValid = _isFormValid();
                      return customElevatedButton(
                          backColor: isValid
                              ? (Theme.of(context).brightness == Brightness.dark
                                  ? ColorConstantsdarkTheme.primaryColor
                                  : ColorConstantsTheme.primaryColor)
                              : (Theme.of(context).brightness == Brightness.dark
                                      ? ColorConstantsdarkTheme.primaryColor
                                      : ColorConstantsTheme.primaryColor)
                                  .withOpacity(0.5),
                          text: "Yes",
                          onTap: () {
                            if (isValid) {
                              final selectedReason = controller.cancellationForm
                                  .control('selectedReason')
                                  .value as String;

                              final reason = selectedReason == "Others"
                                  ? controller.cancellationForm
                                      .control('otherReason')
                                      .value as String
                                  : selectedReason;
                              overlayLoading(controller.cancelOrder(
                                  orderId: widget.order.orderID,
                                  orderHistory: widget.order,
                                  onError: (msg) => overlaySnackBar(
                                      message: msg, error: true),
                                  onSuccess: () {
                                    overlaySnackBar(
                                        message:
                                            "Your order has been successfully cancelled",
                                        error: false);
                                    Get.back();
                                    mainPageController.setCurrentIndex = 3;
                                    Get.offAll(() => HomePage());
                                  }));
                            }
                          });
                    },
                  ),
                  SizedBox(height: 10.h),
                  customOutlineButton(
                    text: "No",
                    onTap: () => Get.back(),
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.primaryColor
                            : ColorConstantsdarkTheme.primaryColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
