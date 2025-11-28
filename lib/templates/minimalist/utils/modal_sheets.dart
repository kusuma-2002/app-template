// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The class handles displaying product sizes, confirming order cancellations, and asking for user confirmation before taking actions like deleting items.
// It uses custom UI components for a smooth user experience.
// The logic updates the cart and shows alerts when necessary.

// Modifications:

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/new_login_page.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/string_constants.dart';
import '../../../controller/cart_controller.dart';
import '../../../controller/member_controller.dart';
import '../../../controller/order_controller.dart';
import '../../../utils/custom_logger.dart';
import '../../../data/api/push_notifcations_api.dart';
import '../../../models/product_model.dart';
import '../pages/login/pages/new_login_page.dart';
import '../widgets/custom_snackbar.dart';
import '../widgets/mini_widgets.dart';

void openMedia(BuildContext context, Function onTap) {
  Widget customMediaIcon(
      String icon, String name, bool isGallery, Function onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Semantics(
          button: true,
          identifier: "btn$name",
          excludeSemantics: true,
          onTap: () {
            onTap(isGallery: isGallery, context: context);
          },
          child: GestureDetector(
              onTap: () {
                onTap(isGallery: isGallery, context: context);
              },
              child: SvgPicture.asset(icon,
                  width: 35.r, color: ColorConstants.primaryColor)),
        ),
        SizedBox(height: 5.r),
        Text(name,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: ColorConstants.bigTextColor,
                // color: Colors.black,
                fontSize: 12.r,
                letterSpacing: 0.2.r))
      ],
    );
  }

  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }

  showModalBottomSheet(
      context: context,
      backgroundColor: ColorConstants.scaffoldBgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      builder: (context) {
        return Container(
          height: 90,
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Text("Select from" ,  textAlign: TextAlign.start, style: Theme.of(context).textTheme.b),
              // const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (!kIsWeb)
                    customMediaIcon("lib/assets/icons/minimalist/Camera.svg",
                        "Camera", false, onTap),
                  customMediaIcon("lib/assets/icons/minimalist/Gallery.svg",
                      "Gallery", true, onTap),
                ],
              ),
            ],
          ),
        );
      });
}

void pageLoading(BuildContext context, Future function) {
  showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return FutureBuilder(
            future: function,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: customLoading());
              } else if (snapshot.connectionState == ConnectionState.done) {
                Future.delayed(
                    const Duration(milliseconds: 100), () => Get.back());
                return const SizedBox();
              } else {
                Future.delayed(
                    const Duration(milliseconds: 100), () => Get.back());
                return const SizedBox();
              }
            });
      });
}

void showDeleteAccount(BuildContext context) {
  final MemberController controller = Get.find();
  showModalBottomSheet(
      backgroundColor: ColorConstants.scaffoldBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15), topRight: Radius.circular(15)),
      ),
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 0.30.sh,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            // color: ColorConstants.scaffoldBgColor
          ),
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              children: [
                Text("Delete Account ?",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstants.bigTextColor,
                        fontSize: 17.r)),
                Padding(
                    padding: EdgeInsets.symmetric(vertical: 11.r),
                    child: Text(
                        "Are you sure you want to delete your account? This action is irreversible. All your data will be permanently deleted and if you have an order in progress, it cannot be tracked and might affect delivery.",
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.r,
                            height: 1.25.r,
                            letterSpacing: 0.2,
                            color: ColorConstants.bigTextColor,
                            // color: Colors.black,
                            fontWeight: FontWeight.w500))),
                const Spacer(
                  flex: 2,
                ),
                Row(
                  children: [
                    Expanded(
                      child: customOutlineButton(
                          text: "Confirm Delete",
                          isRounded: true,
                          isSmall: true,
                          outlineColor: ColorConstants.bigTextColor,
                          onTap: () {
                            Get.back();
                            pageLoading(
                                context,
                                controller.deleteMember(
                                    onError: (msg) => overlaySnackBar(
                                        message: msg, error: true),
                                    onSuccess: () => Get.offAll(
                                        () => const NewLoginPage())));
                          }),
                    ),
                    SizedBox(width: 9.r),
                    Expanded(
                        child: customElevatedButton(
                            text: "Cancel",
                            isSmall: true,
                            onTap: () => Get.back(),
                            textColor: ColorConstants.bigTextColor,
                            backColor: ColorConstants.redColor,
                            isRounded: true,
                            isTextBold: true)),
                  ],
                ),
                const Spacer(
                  flex: 1,
                ),
              ],
            ),
          ),
        );
      });
}

void showContactSupport(BuildContext context) {
  showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15), topRight: Radius.circular(15)),
      ),
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 0.30.sh,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              color: ColorConstants.scaffoldBgColor),
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Contact US",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstants.primaryColor,
                        fontSize: 20.r)),
                Padding(
                    padding: EdgeInsets.symmetric(vertical: 11.r),
                    child: Text("Reach out to us via the following channels",
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 13.r,
                            height: 1.25.r,
                            letterSpacing: 0.2,
                            color: Colors.black,
                            fontWeight: FontWeight.w500))),
                SizedBox(height: 10.r),
                Column(
                  children: [
                    customElevatedButton(
                        leadIcon: "lib/assets/icons/minimalist/Calling.svg",
                        text: "+91 ${StringConstants.supportNumber}",
                        isLeadIconEdge: true,
                        leadIconColor: Colors.white,
                        isSmall: true,
                        onTap: () async {
                          Get.back();
                          final Uri phoneLaunchUri = Uri(
                            scheme: 'tel',
                            path: StringConstants
                                .supportNumber, // replace with your phone number
                          );
                          if (await canLaunch(phoneLaunchUri.toString())) {
                            await launch(phoneLaunchUri.toString());
                          } else {
                            overlaySnackBar(
                                message:
                                    "Please use ${StringConstants.supportNumber} to contact Us",
                                error: false);
                          }
                        },
                        backColor: ColorConstants.redColor,
                        isRounded: true,
                        isTextBold: true),
                    SizedBox(height: 10.r),
                    customElevatedButton(
                        text: StringConstants.supportEmail,
                        isRounded: true,
                        isSmall: true,
                        leadIconColor: Colors.white,
                        isLeadIconEdge: true,
                        leadIcon: "lib/assets/icons/minimalist/Message.svg",
                        onTap: () async {
                          Get.back();
                          final Uri emailLaunchUri = Uri(
                            scheme: 'mailto',
                            path: StringConstants.supportEmail,
                            // query: 'subject=Hello&body=Dear%20recipient,', // replace with your subject and body
                          );
                          if (await canLaunch(emailLaunchUri.toString())) {
                            await launch(emailLaunchUri.toString());
                          } else {
                            overlaySnackBar(
                                message:
                                    "Please use ${StringConstants.supportEmail} to contact Us",
                                error: false);
                          }
                        }),
                  ],
                ),
                const Spacer(
                  flex: 1,
                ),
              ],
            ),
          ),
        );
      });
}

void notificationPrefernce(BuildContext context) {
  void getNotifcationPermission() {
    try {
      Get.back();
      final PushNotificationsApi notificationsApi = Get.find();
      notificationsApi.initNotifications();
      Future.delayed(
          const Duration(milliseconds: 100),
          () => overlaySnackBar(
                message: "Notification Permissions updated",
                error: false,
              ));
    } catch (e) {
      CustomLogger.error("Error in getting permission $e");
    }
  }

  Future<void> denyNotifications() async {
    try {
      //   PermissionStatus status = await Permission.notification.request();
      //       openAppSettings();
      //   if(status.isGranted){
      //   }

      // final PushNotificationsApi notificationsApi = Get.find();
      // await notificationsApi.initNotifications();
      Get.back();
      Future.delayed(
          const Duration(milliseconds: 100),
          () => overlaySnackBar(
                message: "Notification Permissions updated",
                error: false,
              ));
    } catch (e) {
      CustomLogger.error("Error in getting permission $e");
    }
  }

  showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor:
              ColorConstants.isDark ? Colors.black87 : Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          title: Text("Do you want to receive Notifications ?",
              style: Theme.of(context).textTheme.titleLarge),
          actions: [
            TextButton(
                onPressed: () => pageLoading(context, denyNotifications()),
                child: Text("No",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: ColorConstants.redColor))),
            TextButton(
                onPressed: getNotifcationPermission,
                child: Text("Yes",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: ColorConstants.primaryTextColor,
                        fontWeight: FontWeight.bold))),
          ],
        );
      });
}

void showChangeMobileNo(BuildContext context) {
  showModalBottomSheet(
      backgroundColor: ColorConstants.scaffoldBgColor,
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      builder: (context) {
        return SizedBox(
          // height: 40.h,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Change Mobile Number",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 15),
                  // const AddMobileNumber()
                ],
              ),
            ),
          ),
        );
      });
}

void showAvailableSizes(
    BuildContext context, ProductModel product, int priceId) {
  final CartController cartController = Get.find();

  CustomLogger.debug(
      "<<<< prodcuts price length : ${product.prices.length} >>");
  // final priceId = cartController.getCartProduct
  //     .firstWhere(
  //         (pro) => pro.productData.productID == product.productData.productID)
  //     .prices[0]
  //     .priceID;
  final selectedSizePrice =
      product.prices.firstWhere((proPrice) => proPrice.priceID == priceId);

  CustomLogger.debug("<< before : ${product.prices.length} ");
  final proDetails = ProductModel.fromJson(product.toJson());

  CustomLogger.debug("<< after : ${product.prices.length} ");

  CustomLogger.debug("<< proDetails : ${proDetails.prices.length} ");
  proDetails.prices = [selectedSizePrice];
  cartController.updateProSize(proDetails);

  CustomLogger.debug("<< AFTER : ${proDetails.prices.length} ");

  showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15), topRight: Radius.circular(15)),
      ),
      context: context,
      builder: (BuildContext context) {
        return Stack(
          children: [
            Positioned(
              right: -50,
              bottom: -50,
              child: Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      spreadRadius: 40,
                      blurRadius: 150,
                      color: Color.fromRGBO(16, 98, 151, 0.18),
                    ),
                  ],
                  color: Color.fromRGBO(16, 98, 151, 0),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              child: Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      spreadRadius: 40,
                      blurRadius: 150,
                      color: Color.fromRGBO(143, 110, 212, 0.1),
                    ),
                  ],
                  color: Color.fromRGBO(143, 110, 212, 0),
                ),
              ),
            ),
            Container(
              height: 165.r,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.only(
                    top: 25, left: 15, right: 15, bottom: 10),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text("Size:",
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: ColorConstants.textNeutral,
                                    // color: Colors.black,
                                    fontSize: 18)),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 12.r),
                        child: SizedBox(
                          height: 50.r,
                          child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: product.prices.length,
                              itemBuilder: (context, index) {
                                CustomLogger.debug(
                                    "<<< price length --> ${product.prices.length}");
                                final price = product.prices[index];
                                return GetBuilder<CartController>(
                                    id: 'change-cart-size',
                                    builder: (controller) {
                                      final isSelected = controller
                                              .selectedProductSize!
                                              .prices[0]
                                              .priceID ==
                                          price.priceID;
                                      return GestureDetector(
                                        onTap: () {
                                          if (priceId == price.priceID) {
                                            return;
                                          }
                                          final qty = cartController
                                                  .getCartItems
                                                  .firstWhereOrNull((item) =>
                                                      item.priceId == priceId)
                                                  ?.stock ??
                                              0;

                                          final itemQty = cartController
                                                  .getCartItems
                                                  .firstWhereOrNull((item) =>
                                                      item.priceId ==
                                                      price.priceID)
                                                  ?.stock ??
                                              0;

                                          final totalQty = qty + itemQty;
                                          CustomLogger.debug(
                                              "current qty = $qty --- item  Qty $itemQty --- total qty : $totalQty");
                                          if (totalQty > price.stock) {
                                            overlaySnackBar(
                                                message:
                                                    "Size ${price.size} have only ${price.stock} items in stock",
                                                error: true);
                                            return;
                                          }

                                          final changedPro =
                                              ProductModel.fromJson(
                                                  product.toJson());
                                          changedPro.prices = [price];
                                          cartController
                                              .updateProSize(changedPro);
                                        },
                                        child: Container(
                                          height: 50.r,
                                          padding: EdgeInsets.all(6.r),
                                          alignment: Alignment.center,
                                          constraints:
                                              BoxConstraints(minWidth: 48.r),
                                          margin: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                              color: priceId == price.priceID
                                                  ? ColorConstants
                                                      .primaryTextColor
                                                      .withOpacity(0.6)
                                                  : isSelected
                                                      ? ColorConstants
                                                          .primaryTextColor
                                                      : Colors.transparent,
                                              border: Border.all(
                                                  color: ColorConstants
                                                      .primaryTextColor
                                                      .withOpacity(priceId ==
                                                              price.priceID
                                                          ? 0
                                                          : 1),
                                                  width: 1.3.r),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              boxShadow: isSelected
                                                  ? ColorConstants.boxShadow
                                                  : null),
                                          child: Center(
                                              child: FittedBox(
                                                  child: Semantics(
                                            identifier: "btn_${price.size}",
                                            button: true,
                                            child: Text(price.size,
                                                maxLines: 1,
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                        letterSpacing: 0.7,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: priceId ==
                                                                price.priceID
                                                            ? Colors.white
                                                            : isSelected
                                                                ? ColorConstants
                                                                    .backgroundBoxColor
                                                                : ColorConstants
                                                                    .primaryTextColor,
                                                        fontSize: 14.r,
                                                        height: 1.5)),
                                          ))),
                                        ),
                                      );
                                    });
                              }),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: customOutlineButton(
                                  text: "Cancel",
                                  outlineColor: ColorConstants.primaryTextColor,
                                  onTap: () async {
                                    if (Get.isSnackbarOpen) {
                                      Get.closeAllSnackbars();
                                      await Future.delayed(
                                          const Duration(milliseconds: 700));
                                    }
                                    Get.back();
                                  }),
                            ),
                            SizedBox(width: 10.r),
                            Expanded(
                                child: GetBuilder<CartController>(
                                    id: 'change-cart-size',
                                    builder: (controller) {
                                      final isSizeChanged = controller
                                              .selectedProductSize!
                                              .prices[0]
                                              .priceID !=
                                          priceId;
                                      return customElevatedButton(
                                          isTextBold: true,
                                          text: "Save Changes",
                                          borderColor:
                                              ColorConstants.primaryTextColor,
                                          onTap: !isSizeChanged
                                              ? () {}
                                              : () async {
                                                  // if (cartController.selectedProductSize!.prices[0].priceID !=  priceId) {
                                                  final qty = cartController
                                                          .getCartItems
                                                          .firstWhereOrNull(
                                                              (item) =>
                                                                  item.priceId ==
                                                                  priceId)
                                                          ?.stock ??
                                                      0;
                                                  CustomLogger.debug(
                                                      "price ID : $priceId  with qty : $qty of size : ${product.prices.firstWhere((pr) => pr.priceID == priceId).size}");
                                                  final oldqty = cartController
                                                          .getCartItems
                                                          .firstWhereOrNull((pro) =>
                                                              pro.priceId ==
                                                              controller
                                                                  .selectedProductSize!
                                                                  .prices[0]
                                                                  .priceID)
                                                          ?.stock ??
                                                      0;
                                                  CustomLogger.debug(
                                                      "OLD price ID : ${cartController.selectedProductSize!.prices[0].priceID}  with qty : $oldqty of size : ${product.prices.firstWhere((pr) => pr.priceID == cartController.selectedProductSize!.prices[0].priceID).size}");
                                                  final totalQty = qty + oldqty;
                                                  CustomLogger.debug(
                                                      "total qty : $totalQty");
                                                  CustomLogger.debug(
                                                      cartController
                                                          .selectedProductSize!
                                                          .toJson());
                                                  if (totalQty >
                                                      cartController
                                                          .selectedProductSize!
                                                          .prices[0]
                                                          .stock) {
                                                    overlaySnackBar(
                                                        message:
                                                            "${product.productName} have only ${cartController.selectedProductSize!.prices[0].stock} items in stock",
                                                        error: true);
                                                    return;
                                                  }

                                                  cartController.manageCart(
                                                      product: cartController
                                                          .selectedProductSize!,
                                                      value: totalQty);
                                                  if (totalQty > 0) {
                                                    overlaySnackBar(
                                                        message:
                                                            "Cart has been updated");
                                                  }
                                                  cartController
                                                      .removeItem(priceId);
                                                  Get.back();
                                                },
                                          backColor: ColorConstants.primaryColor
                                              .withOpacity(
                                                  isSizeChanged ? 1 : 0.6));
                                    }))
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      });
}

extension on Object {
  operator +(Object other) {}
}

void showCancellationList() {
  final OrderController orderController = Get.find();

  Widget reason(String text) => GestureDetector(
      onTap: () {
        orderController.cancelReason.value = text;
        Get.back();
      },
      child: Text(text,
          style: TextStyle(
              color: ColorConstants.textNeutral.withOpacity(0.54),
              // color: Colors.black54,
              fontSize: 15.r,
              fontWeight: FontWeight.w400)));

  const reasonList = [
    "Order created by mistake",
    'Item (s) would not arrive on time',
    'Shipping cost too high',
    'Item price too high',
    'Found cheaper somewhere else',
    'Need to change shipping address',
    'Need to change billing address',
    'Need to change payment method',
    'Other'
  ];
  Get.defaultDialog(
      title: "",
      radius: 15.r,
      titlePadding: EdgeInsets.zero,
      contentPadding: EdgeInsets.zero,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Padding(
                padding: EdgeInsets.only(right: 10.r),
                child: Semantics(
                  button: true,
                  enabled: true,
                  identifier: "btn_close",
                  child: SvgPicture.asset(
                    "lib/assets/icons/x.svg",
                    color: ColorConstants.primaryTextColor,
                    width: 13.r,
                  ),
                ),
              ),
            ),
          ),
          ...reasonList
              .map((text) => Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.r, vertical: 7.r),
                  width: double.maxFinite,
                  decoration: BoxDecoration(
                    border: text != reasonList.last
                        ? const Border(
                            bottom: BorderSide(color: Colors.black12))
                        : null,
                  ),
                  child: Semantics(
                      enabled: true, button: true, child: reason(text))))
              .toList()
        ],
      ));
}

Future<bool> showPageExitDialog(
    {required BuildContext context,
    required Function onTap,
    String? title}) async {
  bool? isPopup = await showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
      titlePadding:
          EdgeInsets.only(left: 30.r, bottom: 10.r, right: 30.r, top: 17.r),
      insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
      backgroundColor: ColorConstants.boxColor,
      surfaceTintColor: ColorConstants.boxColor,
      title: Text(title ?? "Are you sure you want to exit the page?",
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontSize: 17.r, color: ColorConstants.textNeutral
                  //  color: Colors.black
                  )),
      contentPadding: EdgeInsets.only(bottom: 25.r, top: 10.r),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 90.r,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                textColor: ColorConstants.boxColor,
                backColor: ColorConstants.greenColor,
                text: "No",
                onTap: () => Navigator.of(context).pop(false)),
          ),
          SizedBox(width: 15.r),
          SizedBox(
            width: 90.r,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                textColor: ColorConstants.boxColor,
                backColor: ColorConstants.redColor,
                text: "Yes",
                onTap: () {
                  Navigator.of(context).pop(true);
                  onTap();
                }),
          ),
        ],
      ),
    ),
  );
  return isPopup ?? false;
}

Future<void> showActionConfirmation(
    {required Function onTap, String? title, String? mainTitle}) async {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }
  Get.dialog(
    AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
      titlePadding:
          EdgeInsets.only(left: 30.r, bottom: 10.r, right: 30.r, top: 17.r),
      insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      title: Text(
          mainTitle ?? "Are you sure you want to delete ${title ?? ""}?",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 17.r, color: Colors.black)),
      contentPadding: EdgeInsets.only(bottom: 25.r, top: 10.r),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 90.r,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                backColor: ColorConstants.greenColor,
                text: "No",
                textColor: ColorConstants.boxColor,
                onTap: () => Get.back()),
          ),
          SizedBox(width: 15.r),
          SizedBox(
            width: 90.r,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                backColor: ColorConstants.redColor,
                text: "Yes",
                textColor: ColorConstants.boxColor,
                onTap: () {
                  Get.back();
                  onTap();
                }),
          ),
        ],
      ),
    ),
  );
}
