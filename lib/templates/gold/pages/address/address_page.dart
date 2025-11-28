import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/address_model.dart';
import 'package:new_big_boss/templates/gold/pages/address/pages/save_address_page.dart';
import 'package:new_big_boss/templates/gold/pages/address/widgets/address_widget.dart';
import 'package:new_big_boss/templates/gold/pages/address/widgets/no_address_widget.dart';
import 'package:new_big_boss/templates/gold/pages/cart/pages/order_confirmation_screen.dart';

import '../../../../constants/color_constants.dart';
import '../../../../controller/address_controller.dart';
import '../../../../controller/cart_controller.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';

class AddressPage extends GetView<AddressController> {
  final bool isAddChange;
  final bool fromCartPage;
  final bool isBuyNow;

  const AddressPage(
      {super.key, this.isAddChange = false, this.fromCartPage = false, this.isBuyNow = false});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT4.backgroundColor
          : ColorConstantsdarkThemeT4.backgroundColor,
      appBar: customAppBar(context,
          centerTitle: true,
          title: "Your address",
          showBackButton: true,
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT4.backgroundColor
              : ColorConstantsdarkThemeT4.backgroundColor),
      // Only show bottom navigation bar when there are addresses
      bottomNavigationBar: GetBuilder<AddressController>(
        id: 'reload-data',
        builder: (controller) {
          // Hide bottom navigation bar when there are no addresses
          if (controller.getAddressList.isEmpty) {
            return SizedBox.shrink();
          }
          
          return SafeArea(
            child: GetBuilder<AddressController>(builder: (controller) {
              final defaultAddress = controller.getAddressList
                  .firstWhereOrNull((add) => add.isDefault == true);

              return Material(
                elevation: 10,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.backgroundColor
                    : ColorConstantsdarkThemeT4.backgroundColor,
                child: Padding(
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isAddChange)
                        customOutlineButton(
                          text: "Add new address",
                          outlineColor:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT4.text
                                  : ColorConstantsdarkThemeT4.backgroundColor,
                          onTap: () =>
                              Get.to(() => SaveAddressPage(pageContext: context)),
                        ),
                     Obx(() {
                final defaultAddress = controller.getAddressList
                    .firstWhereOrNull((add) => add.isDefault == true);
                return isAddChange && defaultAddress != null
                    ? Padding(
                        padding: EdgeInsets.only(top: 12.r),
                        child: customElevatedButton(
                          useGradient: true,
                            // isSmall: true,
                            text: "Proceed with this address",
                            isTextBold: true,
                            textColor:
                               
                                     ColorConstantsThemeT4.text,
                                  
                          
                            onTap: () {
                              cartController.updateSelectedAdd();
                              Get.to(() => OrderConfirmPage(isBuyNow: isBuyNow));
                            }))
                    : const SizedBox();
              }),
                      if (!isAddChange)
                        Padding(
                          padding: EdgeInsets.only(top: 12.r),
                          child: customOutlineButton(
                            text: "Add new address",
                            outlineColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT4.primaryColorBottom
                                    : ColorConstantsdarkThemeT4.primaryColorBottom,
                            onTap: () =>
                                Get.to(() => SaveAddressPage(pageContext: context)),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          );
        }
      ),
      body: SafeArea(
        child: GetBuilder<AddressController>(
            id: 'reload-data',
            builder: (_) {
              return Scrollbar(
                interactive: true,
                thickness: 4.r,
                radius: const Radius.circular(20),
                child: FutureBuilder(
                    future: controller.getWarehouseList(
                        onError: (msg) =>
                            overlaySnackBar(message: msg, error: true),isReset: true),
                    builder: (_, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: customLoading());
                      } else if (snapshot.connectionState ==
                          ConnectionState.done) {
                        if (controller.getAddressList.isEmpty) {
                          return NoAddressWidget();
                        }

                        return Obx(
                          () => ListView.builder(
                              scrollDirection: Axis.vertical,
                              itemBuilder: (_, index) {
                                if (controller.getAddressList.isNotEmpty) {
                                  return AddressWidget(
                                      isAddChange: isAddChange,
                                      pageContext: context,
                                      index: index,
                                      address:
                                          controller.getAddressList[index]);
                                } else {
                                  return const SizedBox();
                                }
                              },
                              itemCount: controller.getAddressList.length),
                        );
                      } else if (snapshot.hasError) {
                        return Center(child: Text(snapshot.error.toString()));
                      }
                      return Center(child: customLoading());
                    }),
              );
            }),
      ),
    );
  }
}