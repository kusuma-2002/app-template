import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';

class AddressTypeWidget extends GetView<AddressController> {
  final AbstractControl<dynamic> addressType;

  const AddressTypeWidget({
    super.key,
    required this.addressType,
  });

  @override
  Widget build(BuildContext context) {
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
            Row(
              children: [
                Text(
                  'Address type',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
                ),
                Text(
                  "\t\t*",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ColorConstantsTheme.redColor),
                )
              ],
            ),
            const SizedBox(height: 8),
            ReactiveDropdownField<dynamic>(
              dropdownColor: Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : Colors.black,
              formControl: addressType as FormControl,
              isExpanded: true,
              decoration: InputDecoration(
                hintText: 'Select',
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 18.0, horizontal: 15.0),
                hintStyle: TextStyle(
                  // fontSize: 16,
                  color:Theme.of(context).brightness==Brightness.light? Colors.black87:Colors.white,
                  // height:2.0, 
                ),
                alignLabelWithHint: true, 
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: ColorConstantsTheme.primaryColor, width: 1.5),
                ),
                suffixIcon: Icon(
                  Icons.keyboard_arrow_down,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                ),
              ),
              icon: const SizedBox.shrink(),
              elevation: 2,
              style: TextStyle(
                  // fontSize: 16,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor),
              items: controller.addressTypes.map((type) {
                return DropdownMenuItem(
                  value: type.lookupID,
                  child: Text(
                    type.lookupDescription,
                    style: const TextStyle(fontSize: 16),
                  ),
                );
              }).toList(),
            ),
         
         
          ],
        );
      },
    );
  }
}


