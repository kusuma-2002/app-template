import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/professional/pages/address/pages/order_flow_page.dart';
import 'package:new_big_boss/templates/professional/pages/address/widgets/new_address_type.dart';
import 'package:new_big_boss/templates/professional/widgets/custom_snackbar.dart';
import 'package:new_big_boss/utils/custom_logger.dart';

import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';

import '../../../../../models/address_model.dart';
import '../../../widgets/app_bar.dart';

// import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/reactive_textfield.dart';

class SaveAddressPage extends StatefulWidget {
  final AddressModel? address;
  final BuildContext pageContext;
  final bool isBuyNow;
  // final bool? isbuy;
  // final bool? edit;

  const SaveAddressPage(
      {super.key, required this.pageContext, this.address, this.isBuyNow = false
      // this.isbuy = false,
      // this.edit = false,
      });

  @override
  State<SaveAddressPage> createState() => _SaveAddressPageState();
}

class _SaveAddressPageState extends State<SaveAddressPage> {
  late AddressController controller;

  // Form and Controllers
  late FormGroup form;
  final mobileController = TextEditingController();
  final pincodeController = TextEditingController();
  final houseController = TextEditingController();
  final addressOne = TextEditingController();
  final addressTwo = TextEditingController();
  final cityControl = TextEditingController();
  final landMark = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.find<AddressController>();

    controller.addAutoFill = AddAutoFillModel(
      city: widget.address?.city ?? "",
      state: widget.address?.state ?? "",
      country: widget.address?.country ?? "",
    );
    form = controller.createAddForm(address: widget.address);
    _initializeFormValues();
    _initializeForm();
  }

  String city = "";
  String state = "";
  String country = "";
  bool disableStateAndCountry = false;

  void _initializeForm() {
    city = widget.address?.city ?? "";
    state = widget.address?.state ?? "";
    country = widget.address?.country ?? "";

    form = controller.createAddForm(address: widget.address);
  }

  void _initializeFormValues() {
    if (widget.address != null) {
      form.control('houseNo').value = widget.address!.houseNo;
      form.control('address1').value = widget.address!.address1;
      form.control('address2').value = widget.address!.address2;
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: customAppBar(context,
          // title: widget.isbuy == true
          //     ? "Order confirmation"
          //     : (widget.edit == false
          //         ? "Save new address"
          //         : "Update Your Address"),
          title: "Save new address",
          showBackButton: true),
      body: ReactiveForm(
        formGroup: form,
        child: Column(children: [
          //  if (widget.isbuy == true) _buildOrderProgressIndicator(context),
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
                    label: "House No",
                    isLabelBold: true,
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
                    isLabelBold: true,
                    label: "Address line 1",
                    controller: addressOne,
                    hintText: "Enter your address",
                    validationMsg: {
                      ValidationMessage.required: (_) => "Enter Address Line 1",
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
                    isLabelBold: true,
                    maxLength: 6,
                    hintText: "Enter your pincode",
                    isNumber: true,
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
                  // City, State, Country fields
                  GetBuilder<AddressController>(
                      id: 'update-add-info',
                      builder: (context) {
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
                                hintText: "Enter your city",
                                validationMsg: {
                                  ValidationMessage.required: (_) =>
                                      "Enter your city",
                                }),
                            ReactiveCustomTextField(
                                formControl: stateForm,
                                key: UniqueKey(),
                                isReq: true,
                                label: "State",
                                isLabelBold: true,
                                hintText: "Enter your state",
                                readOnly: controller.getDisableStateAndCountry,
                                validationMsg: {
                                  ValidationMessage.required: (_) =>
                                      "Enter your state",
                                }),
                            ReactiveCustomTextField(
                                formControl: countryForm,
                                key: UniqueKey(),
                                isReq: true,
                                label: "Country",
                                isLabelBold: true,
                                readOnly: controller.getDisableStateAndCountry,
                                hintText: "Enter your country",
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
                    isLabelBold: true,
                    label: "Alternative phone number",
                    hintText: "Enter your phone number",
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
                    isLabelBold: true,
                    controller: landMark,
                    hintText: "Add landmark",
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
          Container(
            decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.backgroundBoxColor
                    : ColorConstantsdarkThemeT2.backgroundBoxColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    offset: const Offset(0, 4),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.r),
                    topRight: Radius.circular(20.r))),
            padding: EdgeInsets.symmetric(horizontal: 23.r, vertical: 20.r),
            child: ReactiveFormConsumer(
              builder: (context, form, child) {
                final isFormValid = form.valid && form.dirty;
                final isAddressTypeValid =
                    form.control('addressType').value != null &&
                        form.control('addressType').value != 0;
                final isButtonEnabled = isFormValid && isAddressTypeValid;
                return SizedBox(
                  width: double.infinity,
                  child: customElevatedButton(
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.primaryColor
                            .withOpacity(isButtonEnabled ? 1 : 0.5)
                        : ColorConstantsdarkThemeT2.primaryColor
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

                            final savedAdd = AddressModel.fromJson(formData);

                            overlayLoading(controller.saveAddress(
                              address: savedAdd,
                              onSuccess: () {
                                // Navigator.of(widget.pageContext)
                                //     .pop(); // Close SaveAddressPage
                                // Get.to(() => const OrderFlowPage());
                               overlaySnackBar(message:  "Address saved Successfully");

                                // Get.back();
                                if (widget.isBuyNow) {
                                  Get.to(() => const OrderFlowPage(
                                        isBuyNow: true,
                                      ));
                                }
                              },
                              
                              onError: (msg) => overlaySnackBar(
                                  message: 'Address saved  successfully',
                                  error: true),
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
