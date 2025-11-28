import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/pages/address/pages/save_address_page.dart';
import 'package:new_big_boss/templates/modern/pages/address/widgets/address_widget.dart';
import 'package:new_big_boss/templates/modern/pages/address/widgets/no_address.dart';
import 'package:new_big_boss/templates/modern/pages/cart/pages/order_confirmation_screen.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/address_controller.dart';
import '../../../../controller/cart_controller.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';

class AddressPage extends GetView<AddressController> {
  final bool isAddChange;
  final bool isBuyNow;
  final VoidCallback? onProceed;
  const AddressPage({
    super.key,
    this.isAddChange = false,
    this.isBuyNow = false,
    this.onProceed,
  });

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();
    return Scaffold(
      appBar: customAppBar(
        context,
        title: "Your address",
        showBackButton: true,
      ),
      bottomNavigationBar: GetBuilder<AddressController>(builder: (controller) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isAddChange)
                customOutlineButton(
                  text: "Add new address",
                  isSmall: true,
                  outlineColor: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.primaryColor
                      : ColorConstantsdarkTheme.primaryColor,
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
                            // isSmall: true,
                            text: "Proceed with this address",
                            textColor: Theme.of(context).brightness ==
                                    Brightness.light
                                ? ColorConstantsTheme.backgroundBoxColor
                                : ColorConstantsdarkTheme.backgroundBoxColor,
                            backColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                            onTap: () {
                              cartController.updateSelectedAdd();
                              Get.to(
                                  () => OrderConfirmPage(isBuyNow: isBuyNow));
                            }))
                    : const SizedBox();
              }),
              if (!isAddChange)
                Padding(
                  padding: EdgeInsets.all(16.r),
                  child: customOutlineButton(
                    text: "Add new address",
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.primaryColor
                            : ColorConstantsdarkTheme.primaryColor,
                    onTap: () =>
                        Get.to(() => SaveAddressPage(pageContext: context)),
                  ),
                ),
            ],
          ),
        );
      }),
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
                            overlaySnackBar(message: msg, error: true),
                        isReset: true),
                    builder: (_, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: customLoading());
                      } else if (snapshot.connectionState ==
                          ConnectionState.done) {
                        if (controller.getAddressList.isEmpty) {
                          return const NoAddressWidget();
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
