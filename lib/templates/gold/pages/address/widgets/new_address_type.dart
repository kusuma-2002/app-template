import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import '../../../widgets/custom_snackbar.dart';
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
            RichText(
              text: TextSpan(
                text: 'Address type',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: isLightTheme
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor,
                ),
                children: const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ReactiveValueListenableBuilder<dynamic>(
              formControl: addressType as FormControl,
              builder: (context, control, child) {
                // Get the lookup description based on the selected value
                String? selectedText;
                if (control.value != null) {
                  final selectedType = controller.addressTypes.firstWhereOrNull(
                    (type) => type.lookupID == control.value,
                  );
                  selectedText = selectedType?.lookupDescription;
                }

                return ReactiveDropdownField<dynamic>(
                  dropdownColor: isLightTheme
                      ? ColorConstantsThemeT4.primaryColorBottom
                      : ColorConstantsdarkThemeT4.primaryColorTop,
                  formControl: addressType as FormControl,
                  decoration: InputDecoration(
                    // Only show hint text if nothing is selected
                    hintText: selectedText == null ? 'Select' : null,
                    // Use the selected text as the label if available
                    // labelText: selectedText,
                    labelStyle: TextStyle(
                      fontSize: 16,
                      color: isLightTheme
                          ? ColorConstantsThemeT2.primaryColor
                          : ColorConstantsdarkThemeT2.primaryColor,
                    ),
                    hintStyle: TextStyle(
                      height: 2,
                      fontSize: 16,
                      color: isLightTheme
                          ? ColorConstantsThemeT4.primaryColorBottom
                          : ColorConstantsdarkThemeT4.primaryColorBottom,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isLightTheme
                            ? ColorConstantsThemeT4.primaryColorBottom
                            : ColorConstantsdarkThemeT4.primaryColorBottom,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isLightTheme
                            ? ColorConstantsThemeT4.primaryColorBottom
                            : ColorConstantsdarkThemeT4.primaryColorBottom,
                        style: BorderStyle.solid,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isLightTheme
                            ? ColorConstantsThemeT4.primaryColorBottom
                            : ColorConstantsdarkThemeT4.primaryColorBottom,
                        width: 1.5,
                      ),
                    ),
                    suffixIcon: Icon(
                      Icons.keyboard_arrow_down,
                      color: isLightTheme
                          ? ColorConstantsThemeT4.textPrimary
                          : ColorConstantsdarkThemeT4.textPrimary,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                  icon: const SizedBox.shrink(),
                  elevation: 2,
                  isExpanded: true,
                  style: TextStyle(
                    fontSize: 16,
                    color: isLightTheme
                        ? ColorConstantsThemeT4.primaryColorBottom
                        : ColorConstantsdarkThemeT4.primaryColorBottom,
                  ),
                  items: controller.addressTypes.map((type) {
                    return DropdownMenuItem(
                      value: type.lookupID,
                      child: Text(
                        type.lookupDescription,
                        style: TextStyle(
                          fontSize: 16,
                          color: isLightTheme
                              ? Colors.white
                              : ColorConstantsdarkThemeT4.backgroundColor,
                        ),
                      ),
                    );
                  }).toList(),
                  selectedItemBuilder: (BuildContext context) {
                    return controller.addressTypes.map<Widget>((type) {
                      return Text(
                        type.lookupDescription,
                        style: TextStyle(
                          fontSize: 16,
                          color: isLightTheme
                              ? ColorConstantsThemeT4.textPrimary
                              : ColorConstantsdarkThemeT4.textPrimary,
                        ),
                      );
                    }).toList();
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}
