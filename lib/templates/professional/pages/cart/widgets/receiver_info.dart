import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import 'customtextfield.dart';

class RecieverInfo extends StatefulWidget {
  const RecieverInfo({super.key});

  @override
  State<RecieverInfo> createState() => _RecieverInfoState();
}

class _RecieverInfoState extends State<RecieverInfo> {
  final CartController controller = Get.find<CartController>();

  late final TextEditingController nameController;
  late final TextEditingController mobileController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: controller.recieverName);
    mobileController = TextEditingController(text: controller.recieverPhone);

    nameController.addListener(() {
      controller.recieverName = nameController.text;
    });

    mobileController.addListener(() {
      controller.recieverPhone = mobileController.text;
    });
  }

  @override
  void dispose() {
    controller.recieverName = '';
    controller.recieverPhone = '';
    nameController.dispose();
    mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          enabled: true,
          child: Text(
            "Receiver Information",
            style: TextStyle(
              fontSize: 16.r,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor,
            ),
          ),
        ),
        SizedBox(height: 8.r),
        CustomTextField(
          isReq: false,
          label: "Full name",
          controller: nameController,
          hintText: "Enter name",
          onChange: (String v) {
            int cursorPosition = nameController.selection.baseOffset;
            String filtered = v
                .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                .replaceAll(RegExp(r'\s+'), ' ');

            if (filtered.length > 50) {
              filtered = filtered.substring(0, 50);
            }

            if (filtered != nameController.text) {
              nameController.text = filtered;
              if (cursorPosition > filtered.length) {
                cursorPosition = filtered.length;
              }
              nameController.selection = TextSelection.fromPosition(
                TextPosition(offset: cursorPosition),
              );
            }

            // Sync to controller
            controller.recieverName = nameController.text;
          },
          validator: (_) {},
          onSaved: (_) {},
          autofocus: false,
        ),
        CustomTextField(
          isReq: false,
          label: "Phone Number",
          hintText: "Enter phone number",
          controller: mobileController,
          autofocus: false,
          isNumber: true,
          validator: (_) {},
          onSaved: (_) {},
          onChange: (v) {
            int cursorPosition = mobileController.selection.baseOffset;
            String value = v.replaceAll(RegExp(r'[^0-9]'), '');

            if (value.length > 10) {
              value = value.substring(0, 10);
            }

            if (value != mobileController.text) {
              mobileController.text = value;
              if (cursorPosition > value.length) {
                cursorPosition = value.length;
              }
              mobileController.selection = TextSelection.fromPosition(
                TextPosition(offset: cursorPosition),
              );
            }

            controller.recieverPhone = mobileController.text;
          },
        ),
      ],
    );
  }
}
