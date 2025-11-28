import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:new_big_boss/templates/modern/pages/address/widgets/new_address_type.dart';
import 'package:new_big_boss/templates/modern/widgets/app_bar.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/modern/widgets/reactive_textfield.dart';

import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../models/address_model.dart';

class SaveAddressPage extends StatefulWidget {
  final AddressModel? address;
  final BuildContext pageContext;

  const SaveAddressPage({super.key, required this.pageContext, this.address});

  @override
  State<SaveAddressPage> createState() => _SaveAddressPageState();
}

class _SaveAddressPageState extends State<SaveAddressPage> {
  late AddressController controller;
  late TextEditingController mobileController;
  late TextEditingController pincodeController;
  late TextEditingController houseController;
  late TextEditingController addressOne;
  late TextEditingController addressTwo;
  late TextEditingController cityControl;
  late TextEditingController landMark;
  late FormGroup form;

  @override
  void initState() {
    super.initState();

    // Initialize controllers
    mobileController = TextEditingController();
    pincodeController = TextEditingController();
    houseController = TextEditingController();
    addressOne = TextEditingController();
    addressTwo = TextEditingController();
    cityControl = TextEditingController();
    landMark = TextEditingController();

    // Get the AddressController instance
    controller = Get.find<AddressController>();

    // Initialize auto fill
    controller.addAutoFill = AddAutoFillModel(
        city: widget.address?.city ?? "",
        state: widget.address?.state ?? "",
        country: widget.address?.country ?? "");

    // Create form
    form = controller.createAddForm(address: widget.address);
  }

  @override
  void dispose() {
    // Dispose controllers
    mobileController.dispose();
    pincodeController.dispose();
    houseController.dispose();
    addressOne.dispose();
    addressTwo.dispose();
    cityControl.dispose();
    landMark.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                padding: EdgeInsets.symmetric(horizontal: 23.r),
                children: [
                  ReactiveCustomTextField(
                    formControl: houseNo,
                    isReq: true,
                    label: "House no",
                    isLabelBold: true,
                    controller: houseController,
                    hintText: "Enter your house no",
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
                    isLabelBold: true,
                    label: "Address line 1",
                    controller: addressOne,
                    hintText: "Enter your address",
                    validationMsg: {
                      ValidationMessage.required: (_) => "Enter Address line 1",
                    },
                    onChange: (value) {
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
                    isLabelBold: true,
                    controller: addressTwo,
                    label: "Address line 2",
                    hintText: "Enter your address",
                    validationMsg: {
                      ValidationMessage.required: (_) => "Enter Address line 2",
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
                    isLabelBold: true,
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

                        return Column(
                          children: [
                            ReactiveCustomTextField(
                                key: UniqueKey(),
                                formControl: cityForm,
                                isReq: true,
                                label: "City",
                                isLabelBold: true,
                                controller: cityControl,
                                onChange: (v) {
                                  int cP = cityControl.selection.baseOffset;
                                  String addressLine1 =
                                      v.replaceAll(RegExp(r'[^a-zA-Z\s.]'), '');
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
                                isLabelBold: true,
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
                                isLabelBold: true,
                                readOnly: controller.getDisableStateAndCountry,
                                hintText: "Enter country",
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
                    label: "Alternative phone number",
                    hintText: "Enter your phone number",
                    isNumber: true,
                    isLabelBold: true,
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
                    isLabelBold: true,
                    controller: landMark,
                    hintText: "Enter landmark",
                    onChange: (v) {
                      int cP = landMark.selection.baseOffset;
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
                      landMark.selection = TextSelection.fromPosition(
                        TextPosition(offset: cP),
                      );
                      landmark.value = addressLine2;
                    },
                  ),
                  AddressTypeWidget(addressType: addressType),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
         Padding(
            padding: EdgeInsets.symmetric(horizontal: 23.r, vertical: 16.r),
            child: Obx(
              () => controller.isLoading
                  ? customLoading()
                  : ReactiveFormConsumer(
                      builder: (context, form, child) {
                       
                        final isFormValid = form.valid && form.dirty;
                        final isAddressTypeValid = form.control('addressType').value != null && 
                                                 form.control('addressType').value != 0;
                        final isButtonEnabled = isFormValid && isAddressTypeValid;

                        return SizedBox(
                          width: double.infinity,
                          child: customElevatedButton(
                              textColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.backgroundBoxColor
                                  : ColorConstantsTheme.backgroundBoxColor,
                              backColor: ColorConstantsTheme.primaryColor
                                  .withOpacity(isButtonEnabled ? 1 : 0.4),
                              onTap: isButtonEnabled ? () async {
                                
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
                                    "${addressType.value}_${DateTime.now().millisecondsSinceEpoch}";
                                locationID.value = locationId.substring(
                                    0,
                                    locationId.length > 35
                                        ? 35
                                        : locationId.length);
                                final savedAdd =
                                    AddressModel.fromJson(form.value);
                                await controller.saveAddress(
                                    address: savedAdd,
                                    onSuccess: () => overlaySnackBar(
                                        message:
                                            "Address saved Successfully"),
                                    onError: (msg) => overlaySnackBar(
                                        message: msg, error: true));
                              } : (){}, 
                              text: 'Save'),
                        );
                      },
                    ),
            ),
          ),
        ]),
      ),
    );
  }
}
