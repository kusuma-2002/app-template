/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The AddressPage allows users to view, add, or select a default address.
///It uses GetX to manage state and displays saved addresses with options to add or proceed with a selected address.
/// The page includes a footer button for navigation to the SaveAddressPage.

/// Modifications:

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/professional/background_screen.dart';
import 'package:new_big_boss/templates/professional/pages/address/pages/save_address_page.dart';
import 'package:new_big_boss/templates/professional/pages/address/widgets/address_widget.dart';
import 'package:new_big_boss/templates/professional/pages/address/widgets/no_address_widget.dart';
import 'package:new_big_boss/templates/professional/pages/cart/pages/order_confirmation_screen.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/address_controller.dart';
import '../../../../controller/cart_controller.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';

class AddressPage extends StatefulWidget {
  final bool isAddChange;
  final bool isBuyNow;
  final VoidCallback? onProceed;
  final bool showtitle;

  const AddressPage({
    super.key,
    this.isAddChange = false,
    this.onProceed,
    this.isBuyNow = false,
    this.showtitle = false,
  });

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  final AddressController controller = Get.find();
  final CartController cartController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Theme(
        data: Theme.of(context).copyWith(
          dividerTheme: const DividerThemeData(
            color: Colors.transparent,
          ),
        ),
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: widget.showtitle
              ? customAppBar(
                  context,
                  title: "Address",
                  showBackButton: true,
                )
              : null,
          bottomNavigationBar:
              GetBuilder<AddressController>(builder: (controller) {
            return Container(
              padding: const EdgeInsets.only(
                  top: 16, right: 20, left: 20, bottom: 35),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isAddChange)
                    customOutlineButton(
                      text: "Add new address",
                      isSmall: true,
                      outlineColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT2.primaryColor
                              : ColorConstantsdarkThemeT2.primaryColor,
                      onTap: () => Get.to(() => SaveAddressPage(
                            isBuyNow: widget.isBuyNow,
                            pageContext: context,
                          )),
                    ),
                  GetBuilder<CartController>(
                    id: 'selected-add',
                    builder: (cartController) {
                      final selectedAddress = cartController.changedAddress ??
                          controller.getAddressList
                              .firstWhereOrNull((add) => add.isDefault);

                      return widget.isAddChange && selectedAddress != null
                          ? Padding(
                              padding: EdgeInsets.only(top: 12.r),
                              child: customElevatedButton(
                                text: "Proceed with this address",
                                backColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT2.primaryColor
                                    : ColorConstantsdarkThemeT2.primaryColor,
                                onTap: () {
                                  if (widget.isBuyNow) {}
                                  cartController.selectedAddress =
                                      selectedAddress;
                                  cartController.update(['selected-add']);

                                  if (widget.onProceed != null) {
                                    widget.onProceed!();
                                  }
                                },
                              ),
                            )
                          : const SizedBox();
                    },
                  ),
                  if (!widget.isAddChange)
                    Padding(
                      padding: EdgeInsets.all(16.r),
                      child: customOutlineButton(
                        text: "Add new address",
                        outlineColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.primaryColor
                                : ColorConstantsdarkThemeT2.primaryColor,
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
                return Column(
                  children: [
                    Expanded(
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
                                return NoAddressWidget();
                              }

                              return Obx(() => ListView.builder(
                                    scrollDirection: Axis.vertical,
                                    itemCount: controller.getAddressList.length,
                                    itemBuilder: (_, index) {
                                      if (controller
                                          .getAddressList.isNotEmpty) {
                                        return Column(
                                          children: [
                                            AddressWidget(
                                              isAddChange: widget.isAddChange,
                                              pageContext: context,
                                              index: index,
                                              address: controller
                                                  .getAddressList[index],
                                            ),
                                          ],
                                        );
                                      } else {
                                        return const SizedBox();
                                      }
                                    },
                                  ));
                            } else if (snapshot.hasError) {
                              return Center(
                                  child: Text(snapshot.error.toString()));
                            }
                            return Center(child: customLoading());
                          },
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
