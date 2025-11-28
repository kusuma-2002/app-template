import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/address_controller.dart';
import '../../../../controller/cart_controller.dart';
import '../../background_screen.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import 'pages/save_address_page.dart';
import 'widgets/address_widget.dart';
import 'widgets/no_address_widget.dart';

class AddressPage extends GetView<AddressController> {
  final bool isAddChange;
  final bool isBuyNow;
  final bool showtitle;
  final VoidCallback? onProceed;

  const AddressPage({
    super.key,
    this.isAddChange = false,
    this.showtitle = false,
    this.isBuyNow = false,
    this.onProceed,
  });

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();
    return Backgroundscreen(
      page: Theme(
        data: Theme.of(context).copyWith(
          dividerTheme: const DividerThemeData(color: Colors.transparent),
        ),
        child: Scaffold(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
          appBar: showtitle
              ? customAppBar(
                  context,
                  title: "Address",
                  showBackButton: true,
                )
              : null,
          bottomNavigationBar:
              GetBuilder<AddressController>(builder: (controller) {
            return Container(
              padding: EdgeInsets.all(16.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isAddChange)
                    customOutlineButton(
                      text: "Add new address",
                      isSmall: true,
                      outlineColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.primaryColor
                              : ColorConstantsdarkThemeT3.primaryColor,
                      onTap: () => Get.to(() => SaveAddressPage(
                            pageContext: context,
                            isBuyNow: isBuyNow,
                          )),
                    ),
                  GetBuilder<CartController>(
                    id: 'selected-add',
                    builder: (cartController) {
                      final selectedAddress = cartController.changedAddress ??
                          controller.getAddressList
                              .firstWhereOrNull((add) => add.isDefault);

                      return isAddChange && selectedAddress != null
                          ? Padding(
                              padding: EdgeInsets.only(top: 12.h),
                              child: customElevatedButton(
                                text: "Continue with this address",
                                backColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.primaryColor
                                    : ColorConstantsdarkThemeT3.primaryColor,
                                onTap: () {
                                  if (isBuyNow) {}
                                  cartController.selectedAddress =
                                      selectedAddress;
                                  cartController.update(['selected-add']);
                                  if (onProceed != null) {
                                    onProceed!();
                                  }
                                },
                              ),
                            )
                          : const SizedBox();
                    },
                  ),
                  if (!isAddChange)
                    Padding(
                      padding: EdgeInsets.all(10.r),
                      child: customElevatedButton(
                        text: "Add new address",
                        backColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.primaryColor
                                : ColorConstantsdarkThemeT3.primaryColor,
                        onTap: () =>
                            Get.to(() => SaveAddressPage(pageContext: context)),
                      ),
                    ),
                  SizedBox(height: 20.h),
                ],
              ),
            );
          }),
          body: SafeArea(
            child: GetBuilder<AddressController>(
              id: 'reload-data',
              builder: (controller) {
                return Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 20.h),
                        child: Scrollbar(
                          interactive: true,
                          thickness: 4.r,
                          radius: const Radius.circular(20),
                          child: FutureBuilder(
                            future: controller.getWarehouseList(
                                onError: (msg) =>
                                    overlaySnackBar(message: msg, error: true),
                                isReset: true),
                            builder: (_, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return Center(child: customLoading());
                              } else if (snapshot.connectionState ==
                                  ConnectionState.done) {
                                if (controller.getAddressList.isEmpty) {
                                  return const NoAddressWidget();
                                }
                                // if (isAddChange) {
                                //   cartController.changedAddress =
                                //       controller.getAddressList.firstWhere(
                                //           (address) => address.isDefault);
                                // }
                                return Obx(
                                  () => ListView.builder(
                                    scrollDirection: Axis.vertical,
                                    itemBuilder: (_, index) {
                                      return Padding(
                                        padding: EdgeInsets.only(bottom: 12.h),
                                        child: AddressWidget(
                                          isAddChange: isAddChange,
                                          pageContext: context,
                                          index: index,
                                          address:
                                              controller.getAddressList[index],
                                        ),
                                      );
                                    },
                                    itemCount: controller.getAddressList.length,
                                  ),
                                );
                              } else if (snapshot.hasError) {
                                return Center(
                                  child: Text(snapshot.error.toString()),
                                );
                              }
                              return const Center();
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
