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
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/string_constants.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import 'package:new_big_boss/controller/cart_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/controller/order_controller.dart';
import 'package:new_big_boss/controller/product_controller.dart';
import 'package:new_big_boss/templates/professional/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/professional/widgets/mini_widget.dart';
import 'package:new_big_boss/utils/custom_logger.dart';
import 'package:new_big_boss/data/api/push_notifcations_api.dart';
import 'package:new_big_boss/models/address_model.dart';
import 'package:new_big_boss/models/product_model.dart';
import 'package:url_launcher/url_launcher.dart';

import '../pages/auth/new_pages/login_page.dart';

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
            onTap(isGallery, context);
          },
          child: GestureDetector(
              onTap: () {
                onTap(isGallery, context);
              },
              child: SvgPicture.asset(icon,
                  width: 35.r, color: ColorConstantsThemeT2.primaryColor)),
        ),
        SizedBox(height: 5.r),
        Text(name,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black,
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
      backgroundColor: ColorConstantsThemeT2.scaffoldBgColor,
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
              color: ColorConstantsThemeT2.scaffoldBgColor),
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              children: [
                Text("Delete Account ?",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstantsThemeT2.redColor,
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
                            color: Colors.black,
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
                          outlineColor: ColorConstantsThemeT2.redColor,
                          onTap: () {
                            Get.back();
                            overlayLoading(controller.deleteMember(
                                onError: (err) =>
                                    overlaySnackBar(message: err, error: true),
                                onSuccess: () =>
                                    Get.offAll(() => const NewLoginPage(
                                          loginpage: true,
                                        ))));
                          }),
                    ),
                    SizedBox(width: 9.r),
                    Expanded(
                        child: customElevatedButton(
                            text: "Cancel",
                            isSmall: true,
                            onTap: () => Get.back(),
                            backColor: ColorConstantsThemeT2.redColor,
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

void showNewDeleteAccount(BuildContext context) {
  final MemberController controller = Get.find();
  showModalBottomSheet(
    backgroundColor: ColorConstantsThemeT2.backgroundBoxColor,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(15),
        topRight: Radius.circular(15),
      ),
    ),
    context: context,
    builder: (BuildContext context) {
      return Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          color: ColorConstantsThemeT2.scaffoldBgColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Are you sure you want to delete your account?",
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 18.sp,
                    height: 1.5,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            SizedBox(height: 30.r),
            // Confirm Delete Button
            customElevatedButton(
              text: "Delete",
              isSmall: true,
              onTap: () {
                Get.back();
                overlayLoading(controller.deleteMember(
                    onError: (err) =>
                        overlaySnackBar(message: err, error: true),
                    onSuccess: () => Get.offAll(() => const NewLoginPage(
                          loginpage: true,
                        ))));
              },
              backColor: ColorConstantsThemeT2.primaryColor,
              isRounded: false,
              isTextBold: true,
            ),
            SizedBox(height: 15.r),
            // Cancel Button
            customOutlineButton(
              text: "Cancel",
              isRounded: false,
              isSmall: false,
              onTap: () => Get.back(),
              outlineColor: ColorConstantsThemeT2.primaryColor,
            ),
            SizedBox(height: 10.r),
          ],
        ),
      );
    },
  );
}

void showNewDeleteAddress(BuildContext context, AddressModel address) {
  final AddressController controller = Get.find();
  showModalBottomSheet(
    backgroundColor: ColorConstantsThemeT2.backgroundBoxColor,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(15),
        topRight: Radius.circular(15),
      ),
    ),
    context: context,
    builder: (BuildContext context) {
      return Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          color: ColorConstantsThemeT2.scaffoldBgColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Are you sure you want to delete your address?",
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 18.sp,
                    height: 1.5,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            SizedBox(height: 30.r),
            // Confirm Delete Button
            customElevatedButton(
              text: "Delete",
              isSmall: true,
              onTap: () {
                Get.back();
                overlayLoading(controller.removeWarehouse(
                    pageContext: context,
                    address: address,
                    onError: (err) => overlaySnackBar(message: err)));
              },
              backColor: ColorConstantsThemeT2.primaryColor,
              isRounded: false,
              isTextBold: true,
            ),
            SizedBox(height: 15.r),
            // Cancel Button
            customOutlineButton(
              text: "Cancel",
              isRounded: false,
              isSmall: false,
              onTap: () => Get.back(),
              outlineColor: ColorConstantsThemeT2.primaryColor,
            ),
            SizedBox(height: 10.r),
          ],
        ),
      );
    },
  );
}

void showLogout(BuildContext context) {
  final MemberController controller = Get.find();
  showModalBottomSheet(
    backgroundColor: ColorConstantsThemeT2.backgroundBoxColor,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(15),
        topRight: Radius.circular(15),
      ),
    ),
    context: context,
    builder: (BuildContext context) {
      return Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          color: ColorConstantsThemeT2.scaffoldBgColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Are you sure you want to logout?",
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 18.sp,
                    height: 1.5,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            SizedBox(height: 30.r),
            // Confirm Delete Button
            customElevatedButton(
              text: "Yes",
              isSmall: true,
              onTap: () {
                Get.back();
                Get.offAll(() => const NewLoginPage(
                      loginpage: true,
                    ));
              },
              backColor: ColorConstantsThemeT2.primaryColor,
              isRounded: false,
              isTextBold: true,
            ),
            SizedBox(height: 15.r),
            // Cancel Button
            customOutlineButton(
              text: "No",
              isRounded: false,
              isSmall: false,
              onTap: () => Get.back(),
              outlineColor: ColorConstantsThemeT2.primaryColor,
            ),
            SizedBox(height: 10.r),
          ],
        ),
      );
    },
  );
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
              color: ColorConstantsThemeT2.scaffoldBgColor),
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Contact US",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstantsThemeT2.primaryColor,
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
                        backColor: ColorConstantsThemeT2.redColor,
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
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT2.backgroundBoxColor
              : ColorConstantsdarkThemeT2.backgroundBoxColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          title: Text("Do you want to receive Notifications ?",
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor,
                  fontSize: 16.sp)),
          actions: [
            Padding(
              padding: EdgeInsets.only(top: 10.r),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: customOutlineButton(
                        outlineColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.primaryColor
                                : ColorConstantsdarkThemeT2.primaryColor,
                        text: 'No',
                        onTap: () => pageLoading(context, denyNotifications())),
                  ),
                  SizedBox(
                    width: 10.r,
                  ),
                  Expanded(
                    child: customElevatedButton(
                        isRounded: true,
                        text: 'Yes',
                        onTap: getNotifcationPermission),
                  ),
                ],
              ),
            ),
          ],
        );
      });
}

void showChangeMobileNo(BuildContext context) {
  showModalBottomSheet(
      backgroundColor: ColorConstantsThemeT2.scaffoldBgColor,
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

// Future<void> showActionConfirmation(
//     {required Function onTap, String? title, String? mainTitle}) async {
//   if (Get.isSnackbarOpen) {
//     Get.closeAllSnackbars();
//   }
//   Get.dialog(
//     AlertDialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
//       titlePadding:
//           EdgeInsets.only(left: 30.r, bottom: 10.r, right: 30.r, top: 17.r),
//       insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
//       backgroundColor: Colors.white,
//       surfaceTintColor: Colors.white,
//       title: Text(
//           mainTitle ?? "Are you sure you want to delete ${title ?? ""}?",
//           textAlign: TextAlign.center,
//           style: TextStyle(fontSize: 17.r, color: Colors.black)),
//       contentPadding: EdgeInsets.only(bottom: 25.r, top: 10.r),
//       content: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           SizedBox(
//             width: 90.r,
//             child: customElevatedButton(
//                 isSmall: true,
//                 isRounded: true,
//                 backColor: ColorConstants.greenColor,
//                 text: "No",
//                 onTap: () => Get.back()),
//           ),
//           SizedBox(width: 15.r),
//           SizedBox(
//             width: 90.r,
//             child: customElevatedButton(
//                 isSmall: true,
//                 isRounded: true,
//                 backColor: ColorConstants.redColor,
//                 text: "Yes",
//                 onTap: () {
//                   Get.back();
//                   onTap();
//                 }),
//           ),
//         ],
//       ),
//     ),
//   );
// }

void showAvailableSizes(
    // BuildContext context,
    ProductModel product,
    int priceId) {
  final CartController cartController = Get.find();

  final selectedSizePrice =
      product.prices.firstWhere((proPrice) => proPrice.priceID == priceId);

  final proDetails = ProductModel.fromJson(product.toJson());
  proDetails.prices = [selectedSizePrice];
  cartController.updateProSize(proDetails);

  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }

  // Get.dialog(

  // );
  showDialog(
    context: Get.context!,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        titlePadding: const EdgeInsets.all(16),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actionsPadding: const EdgeInsets.all(16),
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsThemeT2.inputTextcolor,
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        title: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Size :",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
          ),
        ),
        content: SizedBox(
          height: 50,
          width: double.maxFinite,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: product.prices.length,
            itemBuilder: (context, index) {
              final price = product.prices[index];
              return GetBuilder<CartController>(
                  id: 'change-cart-size',
                  builder: (controller) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final isSelected =
                        controller.selectedProductSize?.prices[0].priceID ==
                            price.priceID;

                    final isInitial = price.priceID == priceId;

                    Color getBackgroundColor() {
                      if (isInitial) {
                        return isDark
                            ? ColorConstantsdarkThemeT2.primaryColor
                                .withOpacity(0.6)
                            : ColorConstantsThemeT2.primaryColor
                                .withOpacity(0.6);
                      } else if (isSelected) {
                        return isDark
                            ? ColorConstantsdarkThemeT2.primaryColor
                            : ColorConstantsThemeT2.primaryColor;
                      }
                      return Colors.transparent;
                    }

                    Color getTextColor() {
                      if (isInitial || isSelected) {
                        return isInitial
                            ? (isDark
                                ? ColorConstantsdarkThemeT2.textColor
                                : ColorConstantsThemeT2.textColor)
                            : (isDark
                                ? ColorConstantsdarkThemeT2.backgroundBoxColor
                                : ColorConstantsThemeT2.backgroundBoxColor);
                      }
                      return isDark
                          ? ColorConstantsdarkThemeT2.primaryColor
                          : ColorConstantsThemeT2.primaryColor;
                    }

                    return GestureDetector(
                      onTap: () {
                        if (priceId == price.priceID) return;
                        // final qty = cartController.getCartItemsMap[priceId] ?? 0;
                        final qty = cartController.getCartItems
                                .firstWhereOrNull(
                                    (item) => item.priceId == priceId)
                                ?.stock ??
                            0;
                        // final itemQty =
                        //     cartController.getCartItemsMap[price.priceID] ?? 0;
                        final itemQty = cartController.getCartItems
                                .firstWhereOrNull(
                                    (item) => item.priceId == price.priceID)
                                ?.stock ??
                            0;
                        final totalQty = qty + itemQty;
                        if (totalQty > price.stock) {
                          overlaySnackBar(
                              message:
                                  "Size ${price.size} has only ${price.stock} items in stock",
                              error: true);
                          return;
                        }
                        final changedPro =
                            ProductModel.fromJson(product.toJson());
                        changedPro.prices = [price];
                        cartController.updateProSize(changedPro);
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: getBackgroundColor(),
                          border: Border.all(
                              color: isSelected || isInitial
                                  ? Colors.transparent
                                  : isDark
                                      ? ColorConstantsdarkThemeT2.primaryColor
                                      : ColorConstantsThemeT2.primaryColor,
                              width: 1.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            price.size,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: getTextColor(),
                                ),
                          ),
                        ),
                      ),
                    );
                  });
            },
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: customOutlineButton(
                  text: "Cancel",
                  isRoundedHaf: true,
                  outlineColor: Theme.of(context).brightness == Brightness.dark
                      ? ColorConstantsdarkThemeT2.primaryColor
                      : ColorConstantsThemeT2.primaryColor,
                  onTap: () {
                    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
                    Get.back();
                  },
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: GetBuilder<CartController>(
                    id: 'change-cart-size',
                    builder: (controller) {
                      final isDark =
                          Theme.of(context).brightness == Brightness.dark;
                      final isSizeChanged =
                          controller.selectedProductSize?.prices[0].priceID !=
                              priceId;
                      return customElevatedButton(
                        isTextBold: true,
                        isRounded: true,
                        text: "Update",
                        textColor: isDark
                            ? ColorConstantsThemeT2.textColor
                            : ColorConstantsdarkThemeT2.textColor,
                        backColor: isSizeChanged
                            ? isDark
                                ? ColorConstantsdarkThemeT2.primaryColor
                                : ColorConstantsThemeT2.primaryColor
                            : (isDark
                                    ? ColorConstantsdarkThemeT2.primaryColor
                                    : ColorConstantsThemeT2.primaryColor)
                                .withOpacity(0.6),
                        onTap: isSizeChanged
                            ? () {
                                final qty = cartController.getCartItems
                                        .firstWhereOrNull(
                                            (pro) => pro.priceId == priceId)
                                        ?.stock ??
                                    0;

                                // final qty =
                                //     cartController.getCartItemsMap[priceId] ?? 0;
                                // final oldQty = cartController.getCartItemsMap[
                                //         controller.selectedProductSize!.prices[0]
                                //             .priceID] ??
                                //     0;
                                final oldQty = cartController.getCartItems
                                        .firstWhereOrNull((pro) =>
                                            pro.priceId ==
                                            controller.selectedProductSize!
                                                .prices[0].priceID)
                                        ?.stock ??
                                    0;
                                final totalQty = qty + oldQty;
                                if (totalQty >
                                    controller
                                        .selectedProductSize!.prices[0].stock) {
                                  overlaySnackBar(
                                      message:
                                          "${product.productName} has only ${controller.selectedProductSize!.prices[0].stock} items in stock",
                                      error: true);
                                  return;
                                }
                                cartController.manageCart(
                                  product: controller.selectedProductSize!,
                                  value: totalQty,
                                );
                                cartController.removeItem(priceId);
                                if (Get.isSnackbarOpen) {
                                  Get.closeAllSnackbars();
                                }
                                Get.back();
                              }
                            : () {},
                      );
                    }),
              ),
            ],
          )
        ],
      );
    },
  );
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
              color: Colors.black54,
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
                    "lib/assets/icons/minimalist/x.svg",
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      titlePadding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 15.r),
      insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT2.backgroundBoxColor
          : ColorConstantsdarkThemeT2.backgroundBoxColor,
      surfaceTintColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT2.backgroundBoxColor
          : ColorConstantsdarkThemeT2.backgroundBoxColor,
      title: Text(title ?? "Are you sure you want to exit the page?",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14.r,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.textColor
                  : ColorConstantsdarkThemeT2.textColor)),
      contentPadding:
          EdgeInsets.only(bottom: 25.r, top: 10.r, left: 20.r, right: 20.r),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: customOutlineButton(
                isSmall: true,
                isRoundedHaf: true,
                text: "No",
                onTap: () => Navigator.of(context).pop(false),
                outlineColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkThemeT2.primaryColor),
          ),
          SizedBox(width: 15.r),
          Expanded(
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                backColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkThemeT2.primaryColor,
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

Future<void> showNewDeleteProduct(
    // BuildContext context,
    int priceId) async {
  await showDialog(
    context: Get.context!,
    builder: (BuildContext context) {
      final theme = Theme.of(context);
      final CartController controller = Get.find();
      final isLight = theme.brightness == Brightness.light;
      final textColor = isLight
          ? ColorConstantsThemeT2.textColor
          : ColorConstantsdarkThemeT2.textColor;
      final primaryColor = isLight
          ? ColorConstantsThemeT2.primaryColor
          : ColorConstantsdarkThemeT2.primaryColor;
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Are you sure you want to remove the product  from the cart ?",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  height: 1.5,
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 10.r),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 46.r,
                    width: 120.r,
                    child: customOutlineButton(
                      text: "Cancel",
                      isRounded: false,
                      isSmall: false,
                      onTap: () => Get.back(),
                      outlineColor: primaryColor,
                    ),
                  ),
                  SizedBox(width: 20.r),
                  SizedBox(
                    height: 46.r,
                    width: 120.r,
                    child: customElevatedButton(
                      text: "Remove",
                      isSmall: true,
                      backColor: primaryColor,
                      isRounded: true,
                      isTextBold: true,
                      onTap: () {
                        Get.back();
                        controller.removeItem(priceId);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showActionConfirmation(
    {required Function onTap,
    String? title,
    // required BuildContext context,
    String? mainTitle}) async {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }
  // Get.dialog(

  // );
  showDialog(
    context: Get.context!,
    builder: (context) {
      final theme = Theme.of(context);
      final CartController controller = Get.find();
      final isLight = theme.brightness == Brightness.light;
      final textColor = isLight
          ? ColorConstantsThemeT2.textColor
          : ColorConstantsdarkThemeT2.textColor;
      final primaryColor = isLight
          ? ColorConstantsThemeT2.primaryColor
          : ColorConstantsdarkThemeT2.primaryColor;
      return AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
        titlePadding:
            EdgeInsets.only(left: 20.w, bottom: 10.r, right: 20.w, top: 17.r),
        insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
        backgroundColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        surfaceTintColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        title: Text(
            mainTitle ?? "Are you sure you want to delete ${title ?? ""}?",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17.r, color: textColor)),
        contentPadding:
            EdgeInsets.only(bottom: 25.r, top: 10.r, left: 16.r, right: 16.r),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: customOutlineButton(
                  isRoundedHaf: true,
                  isSmall: true,
                  text: "No",
                  onTap: () => Get.back(),
                  outlineColor: primaryColor),
            ),
            SizedBox(width: 15.r),
            Expanded(
              child: customElevatedButton(
                  isRoundedHaf: true,
                  isSmall: true,
                  backColor: primaryColor,
                  text: "Yes",
                  onTap: () {
                    Get.back();
                    onTap();
                  }),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> deleteActionConfirmation(
    {required Function onTap,
    String? title,
    // required BuildContext context,
    String? mainTitle}) async {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }
  // Get.dialog(

  // );
  showDialog(
    context: Get.context!,
    builder: (context) {
      final theme = Theme.of(context);
      final CartController controller = Get.find();
      final isLight = theme.brightness == Brightness.light;
      final textColor = isLight
          ? ColorConstantsThemeT2.textColor
          : ColorConstantsdarkThemeT2.textColor;
      final primaryColor = isLight
          ? ColorConstantsThemeT2.primaryColor
          : ColorConstantsdarkThemeT2.primaryColor;
      return AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
        titlePadding:
            EdgeInsets.only(left: 20.w, bottom: 10.r, right: 20.w, top: 17.r),
        insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
        backgroundColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        surfaceTintColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        title: Text(
            mainTitle ?? "Are you sure you want to delete ${title ?? ""}?",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17.r, color: textColor)),
        contentPadding:
            EdgeInsets.only(bottom: 25.r, top: 10.r, left: 16.r, right: 16.r),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: customOutlineButton(
                  isRoundedHaf: true,
                  isSmall: true,
                  text: "Cancel",
                  onTap: () => Get.back(),
                  outlineColor: primaryColor),
            ),
            SizedBox(width: 15.r),
            Expanded(
              child: customElevatedButton(
                  isRoundedHaf: true,
                  isSmall: true,
                  isRounded: true,
                  backColor: primaryColor,
                  text: "Delete",
                  onTap: () {
                    Get.back();
                    onTap();
                  }),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showDeleteAddress(
    {required Function onTap,
    String? title,
    // required BuildContext context,
    required AddressModel address,
    String? mainTitle}) async {
  final AddressController addressController = Get.find();
  final addType = addressController.addressTypes
      .firstWhereOrNull((add) => add.lookupID == address.addressType)
      ?.lookupCode;

  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }
  // Get.dialog(

  // );
  showDialog(
    context: Get.context!,
    builder: (context) {
      final theme = Theme.of(context);
      final CartController controller = Get.find();
      final isLight = theme.brightness == Brightness.light;
      final textColor = isLight
          ? ColorConstantsThemeT2.textColor
          : ColorConstantsdarkThemeT2.textColor;
      final primaryColor = isLight
          ? ColorConstantsThemeT2.primaryColor
          : ColorConstantsdarkThemeT2.primaryColor;
      return AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
        titlePadding:
            EdgeInsets.only(left: 20.w, bottom: 10.r, right: 20.w, top: 17.r),
        insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
        backgroundColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        surfaceTintColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        title: Text(
            mainTitle ??
                'Are you sure you want to delete your address "$addType"?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17.r, color: textColor)),
        contentPadding:
            EdgeInsets.only(bottom: 25.r, top: 10.r, left: 16.r, right: 16.r),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: customOutlineButton(
                  isRoundedHaf: true,
                  isSmall: true,
                  text: "Cancel",
                  onTap: () => Get.back(),
                  outlineColor: primaryColor),
            ),
            SizedBox(width: 15.r),
            Expanded(
              child: customElevatedButton(
                  isRoundedHaf: true,
                  isSmall: true,
                  backColor: primaryColor,
                  text: "Delete",
                  onTap: () {
                    Get.back();
                    onTap();
                  }),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showDeleteActionConfirmation(
    {required Function onTap,
    String? title,
    // required BuildContext context,
    String? mainTitle}) async {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }
  // Get.dialog(

  // );
  showDialog(
    context: Get.context!,
    builder: (context) {
      final theme = Theme.of(context);
      final CartController controller = Get.find();
      final isLight = theme.brightness == Brightness.light;
      final textColor = isLight
          ? ColorConstantsThemeT2.textColor
          : ColorConstantsdarkThemeT2.textColor;
      final primaryColor = isLight
          ? ColorConstantsThemeT2.primaryColor
          : ColorConstantsdarkThemeT2.primaryColor;
      return AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
        titlePadding:
            EdgeInsets.only(left: 20.w, bottom: 10.r, right: 20.w, top: 17.r),
        insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
        backgroundColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        surfaceTintColor: isLight
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        title: Text(
            mainTitle ??
                "Are you sure you want to remove your profile picture?",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17.r, color: textColor)),
        contentPadding:
            EdgeInsets.only(bottom: 25.r, top: 10.r, left: 16.r, right: 16.r),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: customOutlineButton(
                  isRoundedHaf: true,
                  isSmall: true,
                  text: "Cancel",
                  onTap: () => Get.back(),
                  outlineColor: primaryColor),
            ),
            SizedBox(width: 15.r),
            Expanded(
              child: customElevatedButton(
                  isRoundedHaf: true,
                  isSmall: true,
                  backColor: primaryColor,
                  text: "Remove",
                  onTap: () {
                    Get.back();
                    overlaySnackBar(
                        message:
                            'Your profile picture has been successfully deleted!');
                    onTap();
                  }),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showActionNewConfirmation(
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
                backColor: Theme.of(Get.context!).brightness == Brightness.light
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                text: "No",
                onTap: () => Get.back()),
          ),
          SizedBox(width: 15.r),
          SizedBox(
            width: 90.r,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                backColor: Theme.of(Get.context!).brightness == Brightness.light
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                text: "Yes",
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
