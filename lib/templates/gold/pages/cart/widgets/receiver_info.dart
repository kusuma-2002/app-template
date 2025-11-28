///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import 'customtextfield.dart';
// import '../../../controller/member_controller.dart';

class RecieverInfo extends GetView<CartController> {
  const RecieverInfo({super.key});

  @override
  Widget build(BuildContext context) {
    // final MemberController memberController = Get.find();

    // controller.recieverName = memberController.member!.firstName;
    // controller.recieverPhone = memberController.member!.mobileNo;
    controller.recieverName = "";
    controller.recieverPhone = "";
    final mobileController =
        TextEditingController(text: controller.recieverPhone);
    final nameController = TextEditingController(text: controller.recieverName);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          enabled: true,
          child: Text("Receiver Information",
              style: TextStyle(
                  fontSize: 16.r,
                  fontWeight: FontWeight.w500,
                  fontFamily: "Montserrat",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.textPrimary
                      : ColorConstantsdarkThemeT4.textPrimary)),
        ),
        SizedBox(height: 8.r),
        CustomTextField(
          isReq: false,
          label: "Full name",
          controller: nameController,
          hintText: "Enter name",
          onChange: (String v) {
            int cP = nameController.selection.baseOffset;
            nameController.text = v
                .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                .replaceAll(RegExp(r'\s+'), ' ');
            if (nameController.text.length > 50) {
              nameController.text = v.substring(0, v.length - 1);
            }
            if (cP > nameController.text.length) {
              cP = nameController.text.length;
            }
            nameController.selection = TextSelection.fromPosition(
              TextPosition(offset: cP),
            );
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
              int cP = mobileController.selection.baseOffset;
              final value = v.trim();
              mobileController.text = value;
              if (int.tryParse(mobileController.text) == null) {
                mobileController.text = value.substring(
                    0, value.length - 1 != -1 ? value.length - 1 : 0);
              }

              if (mobileController.text.length > 10) {
                mobileController.text = value.substring(0, value.length - 1);
              }
              if (cP > mobileController.text.length) {
                cP = mobileController.text.length;
              }
              mobileController.selection = TextSelection.fromPosition(
                TextPosition(offset: cP),
              );
              controller.recieverPhone = mobileController.text;
            }),
      ],
    );
  }
}
