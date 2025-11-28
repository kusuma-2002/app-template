import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/models/order_history_model.dart';
import 'package:new_big_boss/templates/gold/pages/home/home_page.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/order_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/reactive_textfield.dart';

class RequestCancellationPage extends StatefulWidget {
  final OrderHistoryModel order;

  const RequestCancellationPage({super.key, required this.order});

  @override
  State<RequestCancellationPage> createState() =>
      _RequestCancellationPageState();
}

class _RequestCancellationPageState extends State<RequestCancellationPage> {
  late OrderController orderController;
  late MainPageController mainPageController;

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
    orderController = Get.find<OrderController>();
    mainPageController = Get.find<MainPageController>();
    orderController.initCancellationForm();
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Reason',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.textColor
                : ColorConstantsdarkThemeT2.textColor,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom +
                  20, // Add extra space for keyboard
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ReactiveForm(
                    formGroup: orderController.cancellationForm,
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
                                        orderController.cancellationForm
                                            .control('otherReason')
                                            .reset();
                                      }
                                    },
                                    title: Text(
                                      reason,
                                      style: TextStyle(
                                        fontSize: 14.r,
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT4.textPrimary
                                            : ColorConstantsdarkThemeT4
                                                .textPrimary,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.zero,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    checkboxShape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    activeColor: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsdarkThemeT4
                                            .primaryColorBottom
                                        : ColorConstantsThemeT4
                                            .primaryColorBottom,
                                    checkColor:
                                        ColorConstantsThemeT4.backgroundColor,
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
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                                left: 48.0),
                                            child: ReactiveCustomTextField(
                                              formControl: orderController
                                                      .cancellationForm
                                                      .control('otherReason')
                                                  as FormControl<String>,
                                              hintText: 'Enter your reason',
                                            ),
                                          )
                                        : const SizedBox.shrink();
                                  },
                                ),
                            ],
                          );
                        }).toList(),
                        SizedBox(height: 20.r),
                        Row(
                          children: [
                            Expanded(
                              child: customOutlineButton(
                                text: "Back",
                                isSmall: true,
                                onTap: () => Navigator.of(context).pop(),
                                outlineColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT4.primaryColorBottom
                                    : ColorConstantsdarkThemeT4
                                        .primaryColorBottom,
                              ),
                            ),
                            SizedBox(width: 10.r),
                            ReactiveFormConsumer(
                              builder: (context, form, child) {
                                final isValid = _isFormValid(form);
                                return Expanded(
                                  child: customElevatedButton(
                                    useGradient: true,
                                    isSmall: true,
                                    text: "Submit",
                                    isDisabled: !isValid,
                                    backColor: isValid
                                        ? (Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? ColorConstantsdarkThemeT4
                                                .primaryColorTop
                                            : ColorConstantsThemeT4
                                                .primaryColorTop)
                                        : ColorConstantsThemeT4.primaryColorTop
                                            .withOpacity(0.5),
                                    onTap: () {
                                      if (isValid) {
                                        final selectedReason = orderController
                                            .cancellationForm
                                            .control('selectedReason')
                                            .value as String;

                                        final reason = selectedReason ==
                                                "Others"
                                            ? orderController.cancellationForm
                                                .control('otherReason')
                                                .value as String
                                            : selectedReason;
                                        overlayLoading(
                                            orderController.cancelOrder(
                                                orderId: widget.order.orderID,
                                                orderHistory: widget.order,
                                                onError: (msg) =>
                                                    overlaySnackBar(
                                                        message: msg,
                                                        error: true),
                                                onSuccess: () async {
                                                  Navigator.of(context)
                                                      .pushAndRemoveUntil(
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            HomePage()),
                                                    (route) => false,
                                                  );
                                                }));
                                      }
                                    },
                                  ),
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
            ),
          );
        },
      ),
    );
  }
}
