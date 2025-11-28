import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/models/order_history_model.dart';
import 'package:new_big_boss/templates/professional/pages/home/home_page.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/order_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/reactive_textfield.dart';

// class RequestCancellationPage extends StatefulWidget {
//   final OrderHistoryModel order;
//   const RequestCancellationPage({super.key, required this.order});

//   @override
//   State<RequestCancellationPage> createState() =>
//       _RequestCancellationPageState();
// }

// class _RequestCancellationPageState extends State<RequestCancellationPage> {
//   final controller = Get.find<OrderController>();
//   final mainPageController = Get.find<MainPageController>();

//   final reasonList = const [
//     "Ordered by mistake",
//     'Item (s) would not arrive on time',
//     'Shipping cost is too high',
//     'Item price is too high',
//     'Found cheaper somewhere else',
//     'Need to change shipping address',
//     'Need to change billing address',
//     'Need to change payment method',
//     'Others',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     controller.initCancellationForm();
//   }

//   Future<void> overLoading(Future<dynamic> future) async {
//     await Get.showOverlay(
//       opacity: 0.3,
//       loadingWidget: customLoading(),
//       asyncFunction: () async {
//         await future;
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Reason',
//           style: TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.w500,
//             color: Theme.of(context).brightness == Brightness.light
//                 ? ColorConstantsThemeT2.textColor
//                 : ColorConstantsdarkThemeT2.textColor,
//           ),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: ReactiveForm(
//           formGroup: controller.cancellationForm,
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 ...reasonList.map((reason) {
//                   final isOthers = reason == 'Others';
//                   return Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       ReactiveFormField(
//                         formControlName: 'selectedReason',
//                         builder: (field) {
//                           final isSelected = field.value == reason;
//                           return CheckboxListTile(
//                             value: isSelected,
//                             onChanged: (_) {
//                               field.control.value = reason;
//                               if (reason != 'Others') {
//                                 controller.cancellationForm
//                                     .control('otherReason')
//                                     .reset();
//                               }
//                             },
//                             title: Text(
//                               reason,
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w500,
//                                 color: Theme.of(context).brightness ==
//                                         Brightness.light
//                                     ? ColorConstantsThemeT2.textColor
//                                     : ColorConstantsdarkThemeT2.textColor,
//                               ),
//                             ),
//                             contentPadding: EdgeInsets.zero,
//                             controlAffinity: ListTileControlAffinity.leading,
//                             checkboxShape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(4),
//                             ),
//                             activeColor:
//                                 Theme.of(context).brightness == Brightness.light
//                                     ? ColorConstantsThemeT2.primaryColor
//                                     : ColorConstantsdarkThemeT2.primaryColor,
//                             checkColor:
//                                 Theme.of(context).brightness == Brightness.light
//                                     ? ColorConstantsdarkThemeT2.textColor
//                                     : ColorConstantsThemeT2.textColor,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           );
//                         },
//                       ),
//                       if (isOthers)
//                         ReactiveValueListenableBuilder<String>(
//                           formControlName: 'selectedReason',
//                           builder: (context, control, child) {
//                             return control.value == 'Others'
//                                 ? ReactiveCustomTextField(
//                                     formControl: controller.cancellationForm
//                                             .control('otherReason')
//                                         as FormControl<String>,
//                                     hintText: 'Enter your reason',
//                                   )
//                                 : const SizedBox.shrink();
//                           },
//                         ),
//                     ],
//                   );
//                 }).toList(),
//                 const SizedBox(height: 20),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: customOutlineButton(
//                         text: "No",
//                         onTap: () => Get.back(),
//                         outlineColor:
//                             Theme.of(context).brightness == Brightness.light
//                                 ? ColorConstantsThemeT2.primaryColor
//                                 : ColorConstantsdarkThemeT2.primaryColor,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     ReactiveFormConsumer(
//                       builder: (context, form, child) {
//                         final isValid = form.valid;
//                         return Expanded(
//                           child: customElevatedButton(
//                             backColor: isValid
//                                 ? (Theme.of(context).brightness ==
//                                         Brightness.dark
//                                     ? ColorConstantsdarkThemeT2.primaryColor
//                                     : ColorConstantsThemeT2.primaryColor)
//                                 : ColorConstantsThemeT2.primaryColor
//                                     .withOpacity(0.5),
//                             text: "Yes",
//                             onTap: () async {
//                               if (isValid) {
//                                 final selectedReason = controller
//                                     .cancellationForm
//                                     .control('selectedReason')
//                                     .value as String;

//                                 final reasonToSend = selectedReason == "Others"
//                                     ? controller.cancellationForm
//                                         .control('otherReason')
//                                         .value as String
//                                     : selectedReason;
//                                 await overLoading(
//                                   controller.cancelOrder(
//                                     orderId: widget.order.orderID,
//                                     orderHistory: widget.order,
//                                     onError: (msg) => overlaySnackBar(
//                                         message: msg, error: true),
//                                     onSuccess: () async {
//                                       // Get.back();

//                                       mainPageController.setCurrentIndex = 1;
//                                       await controller.getAllOrderList(
//                                           onError: () {});
//                                       Get.offAll(() => HomePage());
//                                     },
//                                   ),
//                                 );
//                               }
//                             },
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class RequestCancellationPage extends StatefulWidget {
  final OrderHistoryModel order;
  const RequestCancellationPage({super.key, required this.order});

  @override
  State<RequestCancellationPage> createState() =>
      _RequestCancellationPageState();
}

class _RequestCancellationPageState extends State<RequestCancellationPage> {
  final controller = Get.find<OrderController>();
  final mainPageController = Get.find<MainPageController>();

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

  Future<void> overLoading(Future<dynamic> future) async {
    await Get.showOverlay(
      opacity: 0.3,
      loadingWidget: customLoading(),
      asyncFunction: () async {
        await future;
      },
    );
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
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT2.textColor
                                    : ColorConstantsdarkThemeT2.textColor,
                              ),
                            ),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            checkboxShape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            activeColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.primaryColor
                                    : ColorConstantsdarkThemeT2.primaryColor,
                            checkColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsdarkThemeT2.textColor
                                    : ColorConstantsThemeT2.textColor,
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: customOutlineButton(
                        text: "No",
                        onTap: () => Get.back(),
                        outlineColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.primaryColor
                                : ColorConstantsdarkThemeT2.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    ReactiveFormConsumer(
                      builder: (context, form, child) {
                        final isValid = _isFormValid(form);
                        return Expanded(
                          child: customElevatedButton(
                            backColor: isValid
                                ? (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? ColorConstantsdarkThemeT2.primaryColor
                                    : ColorConstantsThemeT2.primaryColor)
                                : ColorConstantsThemeT2.primaryColor
                                    .withOpacity(0.5),
                            text: "Yes",
                            onTap: () async {
                              if (isValid) {
                                final selectedReason = controller
                                    .cancellationForm
                                    .control('selectedReason')
                                    .value as String;

                                final reasonToSend = selectedReason == "Others"
                                    ? controller.cancellationForm
                                        .control('otherReason')
                                        .value as String
                                    : selectedReason;
                                await overLoading(
                                  controller.cancelOrder(
                                    orderId: widget.order.orderID,
                                    orderHistory: widget.order,
                                    onError: (msg) => overlaySnackBar(
                                        message: msg, error: true),
                                    onSuccess: () async {
                                       Get.back();

                                      mainPageController.setCurrentIndex = 1;
                                      await controller.getAllOrderList(
                                          onError: () {});
                                      Get.offAll(() => HomePage());
                                    },
                                  ),
                                );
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
    );
  }
}
