/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The SaveAddressPage lets users add or edit an address with fields like house number, city, state, and pincode.
/// It uses ReactiveForms for validation and autofills city, state, and country based on the pincode.
/// The page includes a "Save Address" button to submit the form after validation.

/// Modifications:

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../../../models/address_model.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../../widgets/reactive_text_field.dart';
import '../../background_screen.dart';
import '../widgets/address_type_widget.dart';

class SaveAddressPage extends GetView<AddressController> {
  final AddressModel? address;
  final BuildContext pageContext;
  const SaveAddressPage({super.key, required this.pageContext, this.address});

  @override
  Widget build(BuildContext context) {
    final mobileController = TextEditingController();
    final pincodeController = TextEditingController();
    final houseController = TextEditingController();
    final addressOne = TextEditingController();
    final addressTwo = TextEditingController();
    final cityControl = TextEditingController();
    final landMark = TextEditingController();

    controller.addAutoFill = AddAutoFillModel(
        city: address?.city ?? "",
        state: address?.state ?? "",
        country: address?.country ?? "");

    final form = controller.createAddForm(address: address);

    final houseNo = form.control('houseNo');
    final address1 = form.control('address1');
    final address2 = form.control('address2');
    final zipCode = form.control('zipCode');
    final cityForm = form.control('city');
    final stateForm = form.control('state');
    final countryForm = form.control('country');
    final alternateNo = form.control('alternateNo');
    final landmark = form.control('landmark');
    final addressType = form.control('addressType');
    final locationID = form.control('locationID');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Backgroundscreen(
        page: Scaffold(
          // backgroundColor: ColorConstants.scaffoldBgColor, //{kusuma}
          appBar: customAppBar(context),
          body: Align(
            alignment: Alignment.topCenter,
            child: ReactiveForm(
              formGroup: form,
              child: ListView(
                cacheExtent: 1500.spMax,
                padding: EdgeInsets.symmetric(horizontal: 23.r),
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 12.r, bottom: 20.r),
                    child: titleText(
                        address != null ? "Your Address" : "Save New Address",
                        context),
                  ),
                  ReactiveCustomTextField(
                    formControl: houseNo,
                    isReq: true,
                    label: "House No",
                    controller: houseController,
                    hintText: "Enter House No / Flat No",
                    validationMsg: {
                      ValidationMessage.required: (_) => "Enter House No",
                    },
                    onChange: (value) {
                      String cleanedValue = value.replaceAll('.', '');

                      int cP = houseController.selection.baseOffset;

                      int periodsRemoved = value.length - cleanedValue.length;
                      if (periodsRemoved > 0) {
                        cP = cP - periodsRemoved;
                        if (cP < 0) cP = 0;
                      }

                      String houseName =
                          cleanedValue.replaceAll(RegExp(r'\s{2,}'), ' ');

                      if (houseName.length > 50) {
                        houseName = houseName.substring(0, 50);
                      }

                      if (cP > houseName.length) {
                        cP = houseName.length;
                      }

                      houseController.text = houseName;
                      houseController.selection = TextSelection.fromPosition(
                        TextPosition(offset: cP),
                      );
                      houseNo.value = houseName;
                    },
                  ),

                  ReactiveCustomTextField(
                    formControl: address1,
                    isReq: true,
                    label: "Address Line 1",
                    controller: addressOne,
                    hintText: "Enter Address Line 1",
                    validationMsg: {
                      ValidationMessage.required: (_) => "Enter Address Line 1",
                    },
                    onChange: (value) {
                      // int cP = addressOne.selection.baseOffset;

                      // String addressLine1 =
                      //     v.replaceAll(RegExp);

                      // addressLine1 = addressLine1.replaceAll(RegExp(r'\s+'), ' ');

                      // if (addressLine1.length > 100) {
                      //   addressLine1 = addressLine1.substring(0, 100);
                      // }

                      // int lengthDifference = v.length - addressLine1.length;
                      // cP = cP - lengthDifference;

                      // if (cP < 0) {
                      //   cP = 0;
                      // } else if (cP > addressLine1.length) {
                      //   cP = addressLine1.length;
                      // }

                      // addressOne.selection = TextSelection.fromPosition(
                      //   TextPosition(offset: cP),
                      // );
                      // address1.value = addressLine1;
                      String cleanedValue = value.replaceAll('.', '');

                      int cP = addressOne.selection.baseOffset;

                      int periodsRemoved = value.length - cleanedValue.length;
                      if (periodsRemoved > 0) {
                        cP = cP - periodsRemoved;
                        if (cP < 0) cP = 0;
                      }

                      String houseName =
                          cleanedValue.replaceAll(RegExp(r'\s{2,}'), ' ');

                      if (houseName.length > 50) {
                        houseName = houseName.substring(0, 50);
                      }

                      if (cP > houseName.length) {
                        cP = houseName.length;
                      }

                      addressOne.text = houseName;
                      addressOne.selection = TextSelection.fromPosition(
                        TextPosition(offset: cP),
                      );
                      address1.value = houseName;
                    },
                  ),
                  ReactiveCustomTextField(
                    formControl: address2,
                    isReq: true,
                    controller: addressTwo,
                    label: "Address Line 2",
                    hintText: "Enter your Flat Details",
                    validationMsg: {
                      ValidationMessage.required: (_) => "Enter Address Line 2",
                    },
                    onChange: (value) {
                      String cleanedValue = value.replaceAll('.', '');

                      int cP = addressTwo.selection.baseOffset;

                      int periodsRemoved = value.length - cleanedValue.length;
                      if (periodsRemoved > 0) {
                        cP = cP - periodsRemoved;
                        if (cP < 0) cP = 0;
                      }

                      String houseName =
                          cleanedValue.replaceAll(RegExp(r'\s{2,}'), ' ');

                      if (houseName.length > 50) {
                        houseName = houseName.substring(0, 50);
                      }

                      if (cP > houseName.length) {
                        cP = houseName.length;
                      }

                      addressTwo.text = houseName;
                      addressTwo.selection = TextSelection.fromPosition(
                        TextPosition(offset: cP),
                      );
                      address2.value = houseName;
                    },
                  ),
                  ReactiveCustomTextField(
                    formControl: zipCode,
                    isReq: true,
                    label: "Pincode",
                    hintText: "Enter your pincode",
                    isNumber: true,
                    maxLength: 6,
                    controller: pincodeController,
                    validationMsg: {
                      ValidationMessage.required: (_) => "Enter valid pincode",
                      ValidationMessage.pattern: (_) => "Enter valid pincode",
                    },
                    onChange: (v) {
                      final value = v.replaceAll(RegExp(r'\s'), '');
                      int cP = pincodeController.selection.baseOffset;

                      pincodeController.text = value;
                      if (int.tryParse(pincodeController.text) == null) {
                        pincodeController.text = value.substring(
                            0, value.length - 1 != -1 ? value.length - 1 : 0);
                      }

                      if (pincodeController.text.length > 6) {
                        pincodeController.text = value.substring(0, 6);
                      }
                      if (cP > value.length) {
                        cP = value.length;
                      }
                      pincodeController.selection = TextSelection.fromPosition(
                        TextPosition(offset: cP),
                      );

                      zipCode.value = pincodeController.text;

                      if (zipCode.value.length == 6) {
                        controller.fetchLocationDetails(
                            pincode: zipCode.value,
                            onError: (msg) =>
                                overlaySnackBar(message: msg, error: true));
                      }
                    },
                  ),
                  GetBuilder<AddressController>(
                      id: 'update-add-info',
                      builder: (_) {
                        cityForm.value = controller.addAutoFill?.city ?? "";
                        stateForm.value = controller.addAutoFill?.state ?? "";
                        countryForm.value =
                            controller.addAutoFill?.country ?? "";

                        CustomLogger.debug(countryForm.value);
                        CustomLogger.debug(cityForm.value);
                        CustomLogger.debug(stateForm.value);

                        return Column(
                          children: [
                            ReactiveCustomTextField(
                                key: UniqueKey(),
                                formControl: cityForm,
                                isReq: true,
                                label: "City",
                                controller: cityControl,
                                onChange: (v) {
                                  int cP = cityControl.selection.baseOffset;

                                  String addressLine1 =
                                      v.replaceAll(RegExp(r'[^a-zA-Z\s]'), '');
                                  addressLine1 = addressLine1.replaceAll(
                                      RegExp(r'\s+'), ' ');
                                  if (addressLine1.length > 100) {
                                    addressLine1 =
                                        addressLine1.substring(0, 100);
                                  }
                                  int lengthDifference =
                                      v.length - addressLine1.length;
                                  cP = cP - lengthDifference;

                                  if (cP < 0) {
                                    cP = 0;
                                  } else if (cP > addressLine1.length) {
                                    cP = addressLine1.length;
                                  }
                                  cityControl.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(offset: cP),
                                  );
                                  cityForm.value = addressLine1;
                                },
                                hintText: "Enter city",
                                validationMsg: {
                                  ValidationMessage.required: (_) =>
                                      "Enter city",
                                }),
                            ReactiveCustomTextField(
                                formControl: stateForm,
                                key: UniqueKey(),
                                isReq: true,
                                label: "State",
                                hintText: "Enter state",
                                readOnly: controller.getDisableStateAndCountry,
                                validationMsg: {
                                  ValidationMessage.required: (_) =>
                                      "Enter state",
                                }),
                            ReactiveCustomTextField(
                                formControl: countryForm,
                                key: UniqueKey(),
                                isReq: true,
                                label: "Country",
                                readOnly: controller.getDisableStateAndCountry,
                                hintText: "Enter Country",
                                validationMsg: {
                                  ValidationMessage.required: (_) =>
                                      "Enter Country",
                                }),
                          ],
                        );
                      }),
                  ReactiveCustomTextField(
                    formControl: alternateNo,
                    isReq: false,
                    label: "Alternative Phone Number",
                    hintText: "Enter your Phone Number",
                    isNumber: true,
                    controller: mobileController,
                    onChange: (v) {
                      int cP = mobileController.selection.baseOffset;
                      final value = v.replaceAll(RegExp(r'\D'), '').trim();
                      mobileController.text = value;
                      if (int.tryParse(mobileController.text) == null) {
                        mobileController.text = value.substring(
                            0, value.length - 1 != -1 ? value.length - 1 : 0);
                      }

                      if (mobileController.text.length > 10) {
                        mobileController.text =
                            value.substring(0, value.length - 1);
                      }
                      int lengthDifference =
                          v.length - mobileController.text.length;
                      cP = cP - lengthDifference;

                      if (cP < 0) {
                        cP = 0;
                      } else if (cP > mobileController.text.length) {
                        cP = mobileController.text.length;
                      }
                      mobileController.selection = TextSelection.fromPosition(
                        TextPosition(offset: cP),
                      );
                      alternateNo.value = mobileController.text;
                    },
                  ),
                  ReactiveCustomTextField(
                    formControl: landmark,
                    isReq: false,
                    label: "Landmark",
                    controller: landMark,
                    hintText: "Enter Landmark",
                    onChange: (v) {
                      int cP = addressTwo.selection.baseOffset;
                      String addressLine2 =
                          v.replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '');
                      addressLine2 =
                          addressLine2.replaceAll(RegExp(r'\s+'), ' ');
                      if (addressLine2.length > 100) {
                        addressLine2 = addressLine2.substring(0, 100);
                      }
                      if (cP > addressLine2.length) {
                        cP = addressLine2.length;
                      }
                      addressTwo.selection = TextSelection.fromPosition(
                        TextPosition(offset: cP),
                      );
                      landmark.value = addressLine2;
                    },
                  ),
                  AddressTypeWidget(addressType: addressType),
                  // ListTile(
                  //   dense: true,
                  //   minLeadingWidth: 0,
                  //   horizontalTitleGap: 0,
                  //   contentPadding: const EdgeInsets.all(0),
                  //   title: Text("Make this address as default",
                  //       style: Theme.of(context)
                  //           .textTheme
                  //           .bodyMedium
                  //           ?.copyWith(color: Colors.black, fontSize: 13.r)),
                  //   leading:  ReactiveValueListenableBuilder(
                  //  formControl:isDefault ,
                  //  builder: (context , control , _) {
                  //       return Checkbox(
                  //           checkColor: Colors.white,
                  //           shape: RoundedRectangleBorder(
                  //               borderRadius: BorderRadius.circular(3)),
                  //           activeColor: ColorConstants.primaryColor,
                  //           value: isDefault.value,
                  //           onChanged: (value) {
                  //             isDefault.value = value ?? false;
                  //              control.markAsDirty();
                  //             control.markAsTouched();
                  //             control.updateValueAndValidity();
                  //           }
                  //           );
                  //     }
                  //   ),
                  // ),
                  const SizedBox(height: 30),
                  Obx(
                    () => controller.isLoading
                        ? customLoading()
                        : ReactiveFormConsumer(builder: (context, _, child) {
                            final isFormValid = form.valid && form.dirty;
                            final isAddressTypeValid =
                                form.control('addressType').value != null &&
                                    form.control('addressType').value != 0;
                            final isButtonEnabled =
                                isFormValid && isAddressTypeValid;
                            return customElevatedButton(
                                text: "Save Address",
                                textColor: ColorConstants.buttonTextcolor,
                                backColor: ColorConstants.buttonBackColor
                                    //  ColorConstants.primaryColor{kusuma}
                                    .withOpacity((isButtonEnabled) ? 1 : 0.4),
                                onTap: isButtonEnabled
                                    ? () async {
                                        CustomLogger.debug(form.value);
                                        if (form.invalid) {
                                          form.controls.forEach((key, control) {
                                            control.markAsDirty();
                                            control.markAsTouched();
                                            control.updateValueAndValidity();
                                          });
                                          return;
                                        }

                                        if (!form.dirty) {
                                          return;
                                        }

                                        if (addressType.value == 0) {
                                          // customSnackBar(
                                          //     title: "Address Type Required",
                                          //     message: "Please select the address type",
                                          //     error: true);
                                          overlaySnackBar(
                                              message:
                                                  "Please select the address type",
                                              error: true);
                                          return;
                                        }

                                        final locationId =
                                            "${addressType.value}_${DateTime.now().millisecondsSinceEpoch}";
                                        locationID.value = locationId.substring(
                                            0,
                                            locationId.length > 35
                                                ? 35
                                                : locationId.length);
                                        CustomLogger.debug(form.value);
                                        final savedAdd =
                                            AddressModel.fromJson(form.value);

                                        CustomLogger.debug(savedAdd.toJson());

                                        await controller.saveAddress(
                                            address: savedAdd,
                                            onError: (msg) => overlaySnackBar(
                                                message: msg, error: true));
                                      }
                                    : () {});
                          }),
                  ),
                  const SizedBox(height: 100)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
