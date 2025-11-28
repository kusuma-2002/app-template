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
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/address_controller.dart';
import '../../../../controller/cart_controller.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import '../background_screen.dart';
import 'pages/save_address_page.dart';
import 'widgets/address_widget.dart';

class AddressPage extends GetView<AddressController> {
  final bool isAddChange;
  const AddressPage({super.key, this.isAddChange = false});

  @override
  Widget build(BuildContext context) {
    // final _getList = controller.getWarehouseList();
    final CartController cartController = Get.find();
    return Backgroundscreen(
      page: Theme(
        data: Theme.of(context).copyWith(
          dividerTheme: const DividerThemeData(
            color: Colors.transparent,
          ),
        ),
        child: Scaffold(
          appBar: customAppBar(context),
          persistentFooterButtons: [
            GetBuilder<AddressController>(builder: (controller) {
              return Padding(
                padding: EdgeInsets.only(left: 18.r, right: 18.r, bottom: 12.r),
                child: Column(
                  children: [
                    if (isAddChange)
                      customOutlineButton(
                        text: "Add Address",
                        isSmall: true,
                        outlineColor: ColorConstants.primaryColor,
                        isRounded: true,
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
                                  isSmall: true,
                                  text: "Proceed with this address",
                                  leadIconColor: ColorConstants.buttonTextcolor,
                                  //  Colors.white,
                                  isRounded: true,
                                  backColor: ColorConstants.primaryColor,
                                  onTap: () {
                                    cartController.updateSelectedAdd();
                                    Get.back();
                                  }))
                          : const SizedBox();
                    }),
                    if (!isAddChange)
                      customElevatedButton(
                        text: "Add Address",
                        leadIcon: "lib/assets/icons/minimalist/Location.svg",
                        isRounded: true,
                        leadIconColor: ColorConstants.buttonTextcolor,
                        //  Colors.white,
                        backColor: ColorConstants.primaryColor,
                        onTap: () =>
                            Get.to(() => SaveAddressPage(pageContext: context)),
                      ),
                  ],
                ),
              );
            })
          ],
          body: SafeArea(
              bottom: false,
              minimum: EdgeInsets.symmetric(horizontal: 2.5.r),
              child: GetBuilder<AddressController>(
                  id: 'reload-data',
                  builder: (_) {
                    return Scrollbar(
                      interactive: true,
                      thickness: 4.r,
                      radius: const Radius.circular(20),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 15.r),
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
                                  return Padding(
                                    padding:
                                        EdgeInsets.only(bottom: 20, left: 6.r),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        titleText("Your Address", context),
                                        SizedBox(height: 10.r),
                                        Center(
                                          child: Text(
                                            "There are no addresses saved. Please add an address to place your order.",
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                    fontWeight: FontWeight.w500,
                                                    // color: Colors.black54,
                                                    color: ColorConstants
                                                        .bigTextColor,
                                                    height: 1.3.r,
                                                    fontSize: 15.r,
                                                    letterSpacing: 0.35.r),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }

                                return Obx(
                                  () => ListView.builder(
                                      scrollDirection: Axis.vertical,
                                      itemBuilder: (_, index) {
                                        if (controller
                                            .getAddressList.isNotEmpty) {
                                          if (index == 0) {
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 15),
                                              child: titleText(
                                                  "Your Address", context),
                                            );
                                          } else if (index ==
                                              controller.getAddressList.length +
                                                  1) {
                                            return SizedBox(height: 20.r);
                                          }
                                          return AddressWidget(
                                              isAddChange: isAddChange,
                                              pageContext: context,
                                              address: controller
                                                  .getAddressList[index - 1]);
                                        } else {
                                          return const SizedBox();
                                        }
                                      },
                                      itemCount:
                                          controller.getAddressList.length + 2),
                                );
                              } else if (snapshot.hasError) {
                                return Center(
                                    child: Text(snapshot.error.toString()));
                              }
                              return Center(child: customLoading());
                            }),
                      ),
                    );
                  })),
        ),
      ),
    );
  }
}
