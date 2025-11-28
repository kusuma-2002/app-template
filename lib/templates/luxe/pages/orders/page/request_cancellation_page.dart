import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/models/order_history_model.dart';
import 'package:new_big_boss/templates/luxe/pages/home/home_page.dart';
import 'package:new_big_boss/templates/luxe/widgets/app_bar.dart';
import 'package:new_big_boss/templates/luxe/widgets/reactive_textfield.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/order_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';

class RequestCancellationPage extends StatefulWidget {
  final OrderHistoryModel order;

  const RequestCancellationPage({super.key, required this.order});

  @override
  State<RequestCancellationPage> createState() =>
      _RequestCancellationPageState();
}

class _RequestCancellationPageState extends State<RequestCancellationPage> {
  late OrderController controller;
  late MainPageController mainPageController;

  @override
  void initState() {
    super.initState();
    // Get the controllers
    controller = Get.find<OrderController>();
    mainPageController = Get.find<MainPageController>();

    // Initialize the form
    controller.initCancellationForm();
  }

  bool _isFormValid(FormGroup form) {
    final selectedReason = form.control('selectedReason').value as String?;

    if (selectedReason == null || selectedReason.isEmpty) {
      return false;
    }

    if (selectedReason == 'Others') {
      final otherReason = form.control('otherReason').value as String?;
      return otherReason != null && otherReason.trim().isNotEmpty;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    const reasonList = [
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

    return Scaffold(
      appBar: customAppBar(context, title: "Reasons", showBackButton: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ReactiveForm(
          formGroup: controller.cancellationForm,
          child: SingleChildScrollView(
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
                            // checkboxScaleFactor: 1.1.r,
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
                                fontFamily: "Lato",
                                fontSize: 14.r,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                              ),
                            ),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            checkboxShape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            activeColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.primaryColor
                                    : ColorConstantsdarkThemeT3.primaryColor,
                            checkColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsdarkThemeT3.textColor
                                    : ColorConstantsThemeT3.textColor,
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
                Row(
                  children: [
                    Expanded(
                      child: customOutlineButton(
                        text: "No",
                        onTap: () => Get.back(),
                        outlineColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.primaryColor
                                : ColorConstantsdarkThemeT3.primaryColor,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    ReactiveFormConsumer(
                      builder: (context, form, child) {
                        final isValid = _isFormValid(form);
                        return Expanded(
                          child: customElevatedButton(
                              backColor: isValid
                                  ? (Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? ColorConstantsdarkThemeT3.primaryColor
                                      : ColorConstantsThemeT3.primaryColor)
                                  : ColorConstantsThemeT3.primaryColor
                                      .withOpacity(0.5),
                              text: "Yes",
                              onTap: () {
                                if (isValid) {
                                  final selectedReason = controller
                                      .cancellationForm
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
                                      onSuccess: () async {
                                       // Get.back();
                                        mainPageController.setCurrentIndex = 1;
                                        await controller.getAllOrderList(
                                            onError: () {});
                                        Get.offAll(() => HomePage());
                                      }));
                                }
                              }),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
