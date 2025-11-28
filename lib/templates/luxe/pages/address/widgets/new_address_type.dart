import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';

class AddressTypeWidget extends GetView<AddressController> {
  final AbstractControl<dynamic> addressType;

  const AddressTypeWidget({
    super.key,
    required this.addressType,
  });

  @override
  Widget build(BuildContext context) {
    bool isLightTheme = Theme.of(context).brightness == Brightness.light;

    return FutureBuilder(
      future: controller.getAddressType(
        onError: (err) => overlaySnackBar(message: err),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return customLoading();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Address type',
              style: TextStyle(
                fontFamily: "Lato",
                fontWeight: FontWeight.w500,
                fontSize: 16,
                color: isLightTheme
                    ? ColorConstantsThemeT3.textColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ),
            const SizedBox(height: 8),
            ReactiveDropdownField<dynamic>(
              dropdownColor: isLightTheme
                  ? ColorConstantsThemeT3.backgroundBoxColor
                  : ColorConstantsdarkThemeT3.backgroundBoxColor,
              formControl: addressType as FormControl,
              decoration: InputDecoration(
                hintText: 'Select address type',
                hintStyle: TextStyle(
                  fontFamily: "Lato",
                  fontSize: 16,
                  color: isLightTheme ? Colors.grey[600] : Colors.grey[400],
                ),
                filled: false,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                border: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey,
                    width: 1.0,
                  ),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: isLightTheme ? Colors.grey[400]! : Colors.grey[500]!,
                    width: 1.0,
                  ),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: isLightTheme
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    width: 2.0,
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
                suffixIcon: Icon(
                  Icons.keyboard_arrow_down,
                  color: isLightTheme ? Colors.grey[600] : Colors.grey[400],
                ),
              ),
              icon: const SizedBox.shrink(),
              elevation: 8,
              style: TextStyle(
                fontSize: 16,
                fontFamily: "Lato",
                color: isLightTheme
                    ? ColorConstantsThemeT3.textColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
              items: controller.addressTypes.map((type) {
                return DropdownMenuItem(
                  value: type.lookupID,
                  child: Text(
                    type.lookupDescription,
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontSize: 16,
                      color: isLightTheme
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                    ),
                  ),
                );
              }).toList(),
              validationMessages: {
                ValidationMessage.required: (_) => "Please select address type",
              },
            ),
          ],
        );
      },
    );
  }
}
