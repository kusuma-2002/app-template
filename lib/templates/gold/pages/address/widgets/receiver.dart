import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/pages/address/address_page.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../utils/custom_logger.dart';

class OrderAddress extends StatelessWidget {
  const OrderAddress({super.key});

  @override
  Widget build(BuildContext context) {
    final AddressController addressController = Get.find();
    final CartController cartController = Get.find();

    return GetBuilder<CartController>(
        id: 'selected-add',
        builder: (controller) {
          CustomLogger.info(">>>>>> selected address <<<<<");
          CustomLogger.debug(controller.selectedAddress!.toJson());

          final address = controller.selectedAddress!;
          final addType = addressController.addressTypes
              .firstWhereOrNull((add) =>
                  add.lookupID == cartController.selectedAddress!.addressType)
              ?.lookupCode;

          return Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          decoration: BoxDecoration(
              gradient:  LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  ColorConstantsThemeT4.borderOne, 
                  ColorConstantsThemeT4.borderTwo,
                ],
                stops: [0.0, 1.0],
              )
            
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Semantics(
                  enabled: true,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10.0),
                    child: Text(
                      "${addType?.toUpperCase() ?? ''} ${address.isDefault ? '(Default Address)' : ''}",
                      style: TextStyle(
                        color: ColorConstantsThemeT4.textBody , // Dark gold text
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                        fontFamily: "Montserrat",
                      ),
                    ),
                  ),
                ),
               GestureDetector(
                  onTap: () {
                    
                   
                    FocusScope.of(context).unfocus();
                    Navigator.of(context, rootNavigator: true).pop();
                    
                   
                    Future.delayed(const Duration(milliseconds: 50), () {
                      controller.changedAddress = controller.selectedAddress;
                    
                      Get.to(() => AddressPage(isAddChange: true));
                    });
                  },
                  child: Semantics(
                    button: true,
                    enabled: true,
                    identifier: "btn_change_address",
                    excludeSemantics: true,
                    child: Text(
                      "Change",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontFamily: "Montserrat",
                        decoration: TextDecoration.underline,
                        color: ColorConstantsThemeT4.textBody , // Dark gold text
                        decorationColor: ColorConstantsThemeT4.textBody,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        });
  }
}