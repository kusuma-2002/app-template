import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../models/address_model.dart';
import '../../../widgets/app_bar.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../widgets/new_address_type.dart';
import 'pageview.dart';

class SaveAddressPage extends StatefulWidget {
  final isBuyNow;
  final AddressModel? address;
  final BuildContext pageContext;
  const SaveAddressPage(
      {super.key, required this.pageContext, this.address, this.isBuyNow});

  @override
  State<SaveAddressPage> createState() => _SaveAddressPageState();
}

class _SaveAddressPageState extends State<SaveAddressPage> {
  final AddressController controller = Get.find<AddressController>();
  late FormGroup form;
  late TextEditingController pincodeController;

  @override
  void initState() {
    super.initState();

    pincodeController = TextEditingController();
    controller.addAutoFill = AddAutoFillModel(
      city: widget.address?.city ?? "",
      state: widget.address?.state ?? "",
      country: widget.address?.country ?? "",
    );
    form = controller.createAddForm(address: widget.address);
    _initializeFormValues();
  }

  @override
  void dispose() {
    // Dispose controllers

    pincodeController.dispose();

    super.dispose();
  }

  void _initializeFormValues() {
    if (widget.address != null) {
      form.control('houseNo').value = widget.address!.houseNo ?? '';
      form.control('address1').value = widget.address!.address1 ?? '';
      form.control('address2').value = widget.address!.address2 ?? '';
      form.control('zipCode').value = widget.address!.zipCode ?? '';
      form.control('city').value = widget.address!.city ?? '';
      form.control('state').value = widget.address!.state ?? '';
      form.control('country').value = widget.address!.country ?? '';
      form.control('alternateNo').value = widget.address!.alternateNo ?? '';
      form.control('landmark').value = widget.address!.landmark ?? '';
      form.control('addressType').value = widget.address!.addressType ?? 0;
      form.control('locationID').value = widget.address!.locationID ?? '';
    }
  }

  InputDecoration getInputDecoration(String label) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.subtextColor
              : ColorConstantsdarkThemeT3.subtextColor,
        ),
        floatingLabelStyle: TextStyle(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.primaryColor
              : ColorConstantsdarkThemeT3.primaryColor,
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.disabledColor.withOpacity(0.4)
                : ColorConstantsdarkThemeT3.subtextColor,
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.disabledColor.withOpacity(0.4)
                : ColorConstantsdarkThemeT3.subtextColor,
          ),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(
            color: Colors.red,
            width: 1.0,
          ),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(
            color: Colors.red,
            width: 2.0,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: customAppBar(context,
          title: "Save new address", showBackButton: true),
      body: ReactiveForm(
        formGroup: form,
        child: Column(children: [
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ListView(
                cacheExtent: 1500.spMax,
                padding: EdgeInsets.symmetric(horizontal: 23.w),
                children: [
                  ReactiveTextField<String>(
                    formControlName: 'houseNo',
                    decoration: getInputDecoration("House No"),
                    validationMessages: {
                      ValidationMessage.required: (_) => "Enter House No",
                    },
                    onChanged: (control) {
                      if (control.value != null) {
                        String cleanedValue =
                            control.value!.replaceAll('.', '');
                        String houseName =
                            cleanedValue.replaceAll(RegExp(r'\s{2,}'), ' ');
                        if (houseName.length > 50) {
                          houseName = houseName.substring(0, 50);
                          control.value = houseName;
                        }
                      }
                    },
                  ),
                  SizedBox(height: 16.h),
                  ReactiveTextField<String>(
                    formControlName: 'address1',
                    decoration: getInputDecoration("Address Line 1"),
                    validationMessages: {
                      ValidationMessage.required: (_) => "Enter Address Line 1",
                    },
                    onChanged: (control) {
                      if (control.value != null) {
                        String cleanedValue =
                            control.value!.replaceAll('.', '');
                        String addressLine =
                            cleanedValue.replaceAll(RegExp(r'\s{2,}'), ' ');
                        if (addressLine.length > 50) {
                          addressLine = addressLine.substring(0, 50);
                          control.value = addressLine;
                        }
                      }
                    },
                  ),
                  SizedBox(height: 16.h),
                  ReactiveTextField<String>(
                    formControlName: 'address2',
                    decoration: getInputDecoration("Address Line 2"),
                    validationMessages: {
                      ValidationMessage.required: (_) => "Enter Address Line 2",
                    },
                    onChanged: (control) {
                      if (control.value != null) {
                        String cleanedValue =
                            control.value!.replaceAll('.', '');
                        String addressLine =
                            cleanedValue.replaceAll(RegExp(r'\s{2,}'), ' ');
                        if (addressLine.length > 50) {
                          addressLine = addressLine.substring(0, 50);
                          control.value = addressLine;
                        }
                      }
                    },
                  ),
                  SizedBox(height: 16.h),
                  ReactiveTextField<String>(
                    formControlName: 'zipCode',
                    keyboardType: TextInputType.number,
                    decoration: getInputDecoration("Pincode"),
                    controller: pincodeController,
                    maxLength: 6,
                    validationMessages: {
                      ValidationMessage.required: (_) => "Enter valid pincode",
                      ValidationMessage.pattern: (_) => "Enter valid pincode",
                    },
                    onChanged: (control) {
                      if (control.value == null) return;
                      final String newValue =
                          control.value!.replaceAll(RegExp(r'\s'), '');
                      final String updatedValue = newValue.length > 6
                          ? newValue.substring(0, 6)
                          : newValue;

                      // Update controller text without losing cursor position
                      pincodeController.value = TextEditingValue(
                        text: updatedValue,
                        selection:
                            updatedValue.length <= pincodeController.text.length
                                ? pincodeController.selection
                                : TextSelection.collapsed(
                                    offset: updatedValue.length),
                      );

                      // Update form control value
                      form.control('zipCode').value = updatedValue;

                      if (updatedValue.length == 6) {
                        controller.fetchLocationDetails(
                          pincode: updatedValue,
                          onError: (msg) =>
                              overlaySnackBar(message: msg, error: true),
                        );
                      }
                    },
                  ),
                  SizedBox(height: 16.h),
                  GetBuilder<AddressController>(
                    id: 'update-add-info',
                    builder: (_) {
                      if (controller.addAutoFill != null) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (form.control('city').value !=
                              controller.addAutoFill!.city) {
                            form.control('city').value =
                                controller.addAutoFill!.city ?? "";
                          }
                          if (form.control('state').value !=
                              controller.addAutoFill!.state) {
                            form.control('state').value =
                                controller.addAutoFill!.state ?? "";
                          }
                          if (form.control('country').value !=
                              controller.addAutoFill!.country) {
                            form.control('country').value =
                                controller.addAutoFill!.country ?? "";
                          }
                        });
                      }

                      return Column(
                        children: [
                          ReactiveTextField<String>(
                            formControlName: 'city',
                            decoration: getInputDecoration("City"),
                            validationMessages: {
                              ValidationMessage.required: (_) =>
                                  "Enter your city",
                            },
                            onChanged: (control) {
                              if (control.value != null) {
                                String cityValue = control.value!
                                    .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                                    .replaceAll(RegExp(r'\s+'), ' ');
                                if (cityValue.length > 100) {
                                  cityValue = cityValue.substring(0, 100);
                                }
                                if (cityValue != control.value) {
                                  control.value = cityValue;
                                }
                              }
                            },
                          ),
                          SizedBox(height: 16.h),
                          ReactiveTextField<String>(
                            formControlName: 'state',
                            readOnly: controller.getDisableStateAndCountry,
                            decoration: getInputDecoration("State"),
                            validationMessages: {
                              ValidationMessage.required: (_) =>
                                  "Enter your state",
                            },
                          ),
                          SizedBox(height: 16.h),
                          ReactiveTextField<String>(
                            formControlName: 'country',
                            readOnly: controller.getDisableStateAndCountry,
                            decoration: getInputDecoration("Country"),
                            validationMessages: {
                              ValidationMessage.required: (_) =>
                                  "Enter Country",
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 16.h),
                  ReactiveTextField<String>(
                    formControlName: 'alternateNo',
                    keyboardType: TextInputType.phone,
                    decoration: getInputDecoration("Alternative Phone Number"),
                    onChanged: (control) {
                      if (control.value != null) {
                        final value =
                            control.value!.replaceAll(RegExp(r'\D'), '');
                        if (value.length > 10) {
                          control.value = value.substring(0, 10);
                        } else {
                          control.value = value;
                        }
                      }
                    },
                  ),
                  SizedBox(height: 16.h),
                  ReactiveTextField<String>(
                    formControlName: 'landmark',
                    decoration: getInputDecoration("Landmark"),
                    onChanged: (control) {
                      if (control.value != null) {
                        String landmarkValue = control.value!
                            .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '')
                            .replaceAll(RegExp(r'\s+'), ' ');
                        if (landmarkValue.length > 100) {
                          landmarkValue = landmarkValue.substring(0, 100);
                        }
                        if (landmarkValue != control.value) {
                          control.value = landmarkValue;
                        }
                      }
                    },
                  ),
                  SizedBox(height: 16.h),
                  AddressTypeWidget(addressType: form.control('addressType')),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 23.w, vertical: 30.h),
            child: ReactiveFormConsumer(
              builder: (context, form, child) {
                final isFormValid = form.valid && form.dirty;
                print('------------------${isFormValid}');
                final isAddressTypeValid =
                    form.control('addressType').value != null &&
                        form.control('addressType').value != 0;
                final String pincode =
                    form.control('zipCode').value?.toString().trim() ?? '';
                final bool isPincodeValid =
                    pincode.length == 6 && RegExp(r'^\d{6}$').hasMatch(pincode);

                final isButtonEnabled =
                    isFormValid && isAddressTypeValid && isPincodeValid;
                print('------------------${isButtonEnabled}');
                return SizedBox(
                  width: double.infinity,
                  child: customElevatedButton(
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryColor
                            .withOpacity(isButtonEnabled ? 1 : 0.5)
                        : ColorConstantsdarkThemeT3.primaryColor
                            .withOpacity(isButtonEnabled ? 1 : 0.5),
                    onTap: isButtonEnabled
                        ? () async {
                            if (form.invalid) {
                              overlaySnackBar(
                                message: "Please fill all required fields",
                                error: true,
                              );
                              return;
                            }

                            if (form.control('addressType').value == null ||
                                form.control('addressType').value == 0) {
                              overlaySnackBar(
                                message: "Please select the address type",
                                error: true,
                              );
                              return;
                            }

                            final locationId =
                                "${form.control('addressType').value}_${DateTime.now().millisecondsSinceEpoch}";
                            form.control('locationID').value =
                                locationId.length > 35
                                    ? locationId.substring(0, 35)
                                    : locationId;

                            final formData =
                                Map<String, dynamic>.from(form.value);
                            print("Form data before saving: $formData");

                            final savedAdd = AddressModel.fromJson(formData);

                            overlayLoading(controller.saveAddress(
                              address: savedAdd,
                              onSuccess: () {
                                // Navigator.of(widget.pageContext)
                                //     .pop(); // Close SaveAddressPage
                                // Get.to(() =>
                                //     const OrderFlowPage()); // Go to OrderFlowPage
                                if (widget.isBuyNow) {
                                  Get.to(() => const OrderFlowPage(
                                        isBuyNow: true,
                                      ));
                                }
                              },
                              onError: (msg) =>
                                  overlaySnackBar(message: msg, error: true),
                            ));
                          }
                        : () {},
                    text: 'Save address',
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
