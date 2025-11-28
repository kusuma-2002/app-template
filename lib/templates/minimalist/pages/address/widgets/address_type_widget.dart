/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The AddressTypeWidget displays selectable address types using FilterChip widgets, with each option reflecting a different address type.
///It uses ReactiveForms for form control and GetX for state management.
/// The widget fetches the address types asynchronously and updates the form control when a selection is made.

/// Modifications:

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';

class AddressTypeWidget extends GetView<AddressController> {
  final AbstractControl<dynamic> addressType;
  const AddressTypeWidget({super.key, required this.addressType});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: FutureBuilder(
          future: controller.getAddressType(
              onError: (msg) => overlaySnackBar(message: msg, error: true)),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return customLoading();
            } else if (snapshot.connectionState == ConnectionState.done) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                          text: "Address Type",
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  // color: Colors.black87 ,
                                  color: ColorConstants.bigTextColor,
                                  fontSize: 15.r),
                          children: [
                            TextSpan(
                                text: "\t\t*",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: ColorConstants.redColor))
                          ])),
                  SizedBox(height: 7.r),
                  ReactiveValueListenableBuilder(
                      formControl: addressType,
                      builder: (context, control, _) {
                        return Wrap(
                          spacing: 7.r,
                          alignment: WrapAlignment.start,
                          children: controller.addressTypes
                              .map((e) => FilterChip(
                                  selectedColor: ColorConstants.primaryColor,
                                  selectedShadowColor: ColorConstants
                                      .primaryColor
                                      .withOpacity(0.4),
                                  elevation:
                                      addressType.value == e.lookupID ? 8.r : 0,
                                  showCheckmark: false,
                                  selected: addressType.value == e.lookupID,
                                  onSelected: (_) {
                                    addressType.value = e.lookupID;
                                    control.markAsDirty();
                                    control.markAsTouched();
                                    control.updateValueAndValidity();
                                  },
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                  label: Text(
                                    e.lookupDescription,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: addressType.value ==
                                                    e.lookupID
                                                ? ColorConstants.buttonTextcolor
                                                //  Colors.white
                                                : ColorConstants.textNeutral
                                            //  Colors.black
                                            ),
                                  )))
                              .toList(),
                        );
                      }),
                ],
              );
            }
            return const SizedBox();
          }),
    );
  }
}
