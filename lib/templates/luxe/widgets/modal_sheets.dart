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
import 'package:new_big_boss/models/address_model.dart';
import 'package:new_big_boss/models/product_model.dart';
import 'package:new_big_boss/templates/luxe/get_started.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/api/push_notifcations_api.dart';
import '../../../utils/custom_logger.dart';
import '../pages/auth/new_pages/login_page.dart';
import 'cutom_snackbar.dart';
import 'mini_widget.dart';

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
                  width: 35.w, color: ColorConstantsThemeT3.primaryColor)),
        ),
        SizedBox(height: 5.h),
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
      backgroundColor: ColorConstantsThemeT3.scaffoldBgColor,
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
              color: ColorConstantsThemeT3.scaffoldBgColor),
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              children: [
                Text("Delete Account ?",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstantsThemeT3.redColor,
                        fontSize: 17.r)),
                Padding(
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                    child: Text(
                        "Are you sure you want to delete your account? This action is irreversible. All your data will be permanently deleted and if you have an order in progress, it cannot be tracked and might affect delivery.",
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.r,
                            height: 1.25.h,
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
                          outlineColor: ColorConstantsThemeT3.redColor,
                          onTap: () {
                            Get.back();
                            pageLoading(
                                context,
                                controller.deleteMember(
                                    onError: (err) => overlaySnackBar(
                                        message: err, error: true),
                                    onSuccess: () =>
                                        Get.offAll(() => const NewLoginPage(
                                              loginpage: true,
                                            ))));
                          }),
                    ),
                    SizedBox(width: 9.h),
                    Expanded(
                        child: customElevatedButton(
                            text: "Cancel",
                            isSmall: true,
                            onTap: () => Get.back(),
                            backColor: ColorConstantsThemeT3.redColor,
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
    backgroundColor: Theme.of(context).brightness == Brightness.light
        ? ColorConstantsThemeT3.backgroundBoxColor
        : ColorConstantsdarkThemeT3.backgroundBoxColor,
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
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Are you sure you want to delete your account?",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 15.sp,
                    height: 1.5.h,
                    fontFamily: "Lato",
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.textColor
                        : ColorConstantsdarkThemeT3.textColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 15.h),
            Row(
              children: [
                Expanded(
                  child: customOutlineButton(
                    text: "Cancel",
                    isRounded: false,
                    isSmall: false,
                    onTap: () => Get.back(),
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.textColor,
                  ),
                ),
                SizedBox(width: 10.h),
                Expanded(
                  child: customElevatedButton(
                    text: "Delete",
                    textColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.backgroundBoxColor
                        : ColorConstantsdarkThemeT3.textColor,
                    isSmall: true,
                    onTap: () {
                      Get.back();
                      pageLoading(
                          context,
                          controller.deleteMember(
                              onError: (err) =>
                                  overlaySnackBar(message: err, error: true),
                              onSuccess: () =>
                                  Get.offAll(() => const GetStarted())));
                    },
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.deleteIconColor
                        : ColorConstantsdarkThemeT3.deleteIconColor,
                    isRounded: false,
                    isTextBold: true,
                  ),
                ),
              ],
            ),
            SizedBox(height: 15.h),
          ],
        ),
      );
    },
  );
}

void showNewDeleteAddress(BuildContext context, AddressModel address) {
  final AddressController controller = Get.find();
  showModalBottomSheet(
    backgroundColor: ColorConstantsThemeT3.backgroundBoxColor,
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
          color: ColorConstantsThemeT3.scaffoldBgColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Are you sure you want to delete your address?",
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 18.sp,
                    height: 1.5.h,
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            SizedBox(height: 30.h),
            // Confirm Delete Button
            customElevatedButton(
              text: "Delete",
              isSmall: true,
              onTap: () {
                Get.back();
                pageLoading(
                    context,
                    controller.removeWarehouse(
                        pageContext: context,
                        address: address,
                        onError: (err) => overlaySnackBar(message: err)));
              },
              backColor: ColorConstantsThemeT3.primaryColor,
              isRounded: false,
              isTextBold: true,
            ),
            SizedBox(height: 15.h),
            // Cancel Button
            customOutlineButton(
              text: "Cancel",
              isRounded: false,
              isSmall: false,
              onTap: () => Get.back(),
              outlineColor: ColorConstantsThemeT3.primaryColor,
            ),
            SizedBox(height: 10.h),
          ],
        ),
      );
    },
  );
}

void showLogout(BuildContext context) {
  final MemberController controller = Get.find();
  showModalBottomSheet(
    backgroundColor: Theme.of(context).brightness == Brightness.light
        ? ColorConstantsThemeT3.backgroundBoxColor
        : ColorConstantsdarkThemeT3.backgroundBoxColor,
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
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Are you sure you want to logout of your account?",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 15.sp,
                    height: 1.2.h,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.textColor
                        : ColorConstantsdarkThemeT3.textColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: customOutlineButton(
                    text: "No",
                    isRounded: false,
                    isSmall: true,
                    onTap: () => Get.back(),
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.primaryColor,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: customElevatedButton(
                    text: "Yes",
                    isSmall: true,
                    onTap: () {
                      return overlayLoading(controller.logout(
                          onSucces: () =>
                              Get.offAll(() => const GetStarted())));
                    },
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    isRounded: false,
                    isTextBold: true,
                  ),
                ),
              ],
            ),
            SizedBox(height: 15.h),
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
              color: ColorConstantsThemeT3.scaffoldBgColor),
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Contact US",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstantsThemeT3.primaryColor,
                        fontSize: 20.r)),
                Padding(
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                    child: Text("Reach out to us via the following channels",
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 13.r,
                            height: 1.25.h,
                            letterSpacing: 0.2,
                            color: Colors.black,
                            fontWeight: FontWeight.w500))),
                SizedBox(height: 10.h),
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
                        backColor: ColorConstantsThemeT3.redColor,
                        isRounded: true,
                        isTextBold: true),
                    SizedBox(height: 10.h),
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
  final theme = Theme.of(context);
  void getNotifcationPermission() {
    try {
      Navigator.pop(context);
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
      Navigator.pop(context); // Close bottom sheet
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

  showModalBottomSheet(
    context: context,
    backgroundColor: theme.scaffoldBackgroundColor,
    isScrollControlled: true,
    builder: (context) {
      return Container(
        padding: EdgeInsets.all(20.r),
        // margin: EdgeInsets.only(top: 50.h),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Do you want to receive Notifications?",
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.textColor
                      : ColorConstantsdarkThemeT3.textColor,
                  fontSize: 15.r,
                  fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 24.h),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: customOutlineButton(
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.primaryColor,
                    text: 'No',
                    onTap: () => pageLoading(context, denyNotifications()),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: customElevatedButton(
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    text: 'Yes',
                    onTap: getNotifcationPermission,
                  ),
                ),
              ],
            ),

            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      );
    },
  );
}

void showChangeMobileNo(BuildContext context) {
  showModalBottomSheet(
      backgroundColor: ColorConstantsThemeT3.scaffoldBgColor,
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
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Change Mobile Number",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  SizedBox(height: 15.h),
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

  final selectedSizePrice =
      product.prices.firstWhere((proPrice) => proPrice.priceID == priceId);

  final proDetails = ProductModel.fromJson(product.toJson());
  proDetails.prices = [selectedSizePrice];
  cartController.updateProSize(proDetails);

  showModalBottomSheet(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15), topRight: Radius.circular(15)),
    ),
    context: context,
    builder: (BuildContext context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Size :",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: product.prices.length,
                itemBuilder: (context, index) {
                  final price = product.prices[index];
                  return GetBuilder<CartController>(
                      id: 'change-cart-size',
                      builder: (controller) {
                        final isSelected =
                            controller.selectedProductSize?.prices[0].priceID ==
                                price.priceID;

                        final isInitial = price.priceID == priceId;

                        Color getBackgroundColor() {
                          if (isInitial) {
                            return isDark
                                ? ColorConstantsdarkThemeT3.primaryColor
                                    .withOpacity(0.6)
                                : ColorConstantsThemeT3.primaryColor
                                    .withOpacity(0.6);
                          } else if (isSelected) {
                            return isDark
                                ? ColorConstantsdarkThemeT3.primaryColor
                                : ColorConstantsThemeT3.primaryColor;
                          }
                          return Colors.transparent;
                        }

                        Color getTextColor() {
                          if (isInitial || isSelected) {
                            return isDark
                                ? ColorConstantsThemeT3.textColor
                                : ColorConstantsdarkThemeT3.textColor;
                          }
                          return isDark
                              ? ColorConstantsdarkThemeT3.primaryColor
                              : ColorConstantsThemeT3.primaryColor;
                        }

                        return GestureDetector(
                          onTap: () {
                            if (priceId == price.priceID) return;

                            final qty = cartController.getCartItems
                                    .firstWhereOrNull(
                                        (item) => item.priceId == priceId)
                                    ?.stock ??
                                0;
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
                                          ? ColorConstantsdarkThemeT3
                                              .primaryColor
                                          : ColorConstantsThemeT3.primaryColor,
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
            const SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: customOutlineButton(
                      text: "Cancel",
                      outlineColor: isDark
                          ? ColorConstantsdarkThemeT3.primaryColor
                          : ColorConstantsThemeT3.primaryColor,
                      onTap: () {
                        if (Get.isSnackbarOpen) Get.closeAllSnackbars();
                        Get.back();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GetBuilder<CartController>(
                        id: 'change-cart-size',
                        builder: (controller) {
                          final isSizeChanged = controller
                                  .selectedProductSize?.prices[0].priceID !=
                              priceId;
                          return customElevatedButton(
                            isTextBold: true,
                            text: "Update",
                            textColor: isDark
                                ? ColorConstantsThemeT3.textColor
                                : ColorConstantsdarkThemeT3.textColor,
                            backColor: isSizeChanged
                                ? isDark
                                    ? ColorConstantsdarkThemeT3.primaryColor
                                    : ColorConstantsThemeT3.primaryColor
                                : (isDark
                                        ? ColorConstantsdarkThemeT3.primaryColor
                                        : ColorConstantsThemeT3.primaryColor)
                                    .withOpacity(0.6),
                            onTap: isSizeChanged
                                ? () {
                                    final qty = cartController.getCartItems
                                            .firstWhereOrNull(
                                                (pro) => pro.priceId == priceId)
                                            ?.stock ??
                                        0;
                                    final oldQty = cartController.getCartItems
                                            .firstWhereOrNull((pro) =>
                                                pro.priceId ==
                                                controller.selectedProductSize!
                                                    .prices[0].priceID)
                                            ?.stock ??
                                        0;
                                    final totalQty = qty + oldQty;
                                    if (totalQty >
                                        controller.selectedProductSize!
                                            .prices[0].stock) {
                                      overlaySnackBar(
                                          message:
                                              "${product.productName} has only ${controller.selectedProductSize!.prices[0].stock} items in stock",
                                          error: true);
                                      return;
                                    }
                                    cartController.replaceProductSize(
                                      prevPriceId: priceId,
                                      newQty: totalQty,
                                      newPrice: controller
                                          .selectedProductSize!.prices[0],
                                      productInfo: product,
                                    );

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
              ),
            )
          ],
        ),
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
              fontFamily: "Lato",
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
                padding: EdgeInsets.only(right: 10.w),
                child: Semantics(
                  button: true,
                  enabled: true,
                  identifier: "btn_close",
                  child: SvgPicture.asset(
                    "lib/assets/icons/minimalist/x.svg",
                    width: 13.w,
                  ),
                ),
              ),
            ),
          ),
          ...reasonList
              .map((text) => Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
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

Future<bool> showPageExitBottomSheet({
  required BuildContext context,
  required Function onTap,
  String? title,
}) async {
  bool? isConfirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) {
      final isLight = Theme.of(context).brightness == Brightness.light;
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: isLight
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title ?? "Are you sure you want to exit the page?",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14.r,
                    color: isLight
                        ? ColorConstantsThemeT3.textColor
                        : ColorConstantsdarkThemeT3.textColor,
                  ),
            ),
            SizedBox(height: 25.h),
            Row(
              children: [
                Expanded(
                  child: customOutlineButton(
                    isSmall: true,
                    text: "No",
                    onTap: () {
                      Navigator.of(context).pop(false);
                    },
                    outlineColor: isLight
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                  ),
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: customElevatedButton(
                    isSmall: true,
                    backColor: isLight
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    text: "Yes",
                    onTap: () {
                      Navigator.of(context).pop(true);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  if (isConfirmed == true) {
    onTap();
    return true;
  }
  return false;
}

Future<void> showNewDeleteProduct(BuildContext context, int priceId) async {
  final CartController controller = Get.find();

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent, // Key change: Set to transparent
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(),
    builder: (BuildContext context) {
      final theme = Theme.of(context);
      return Container(
        decoration: BoxDecoration(
          color: theme
              .scaffoldBackgroundColor, // Use decoration instead of backgroundColor
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(0)), // Optional: add border radius
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
            top: 10.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Are you sure you want to remove product from the cart ?",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 15.sp,
                      height: 1.5.h,
                      color: theme.brightness == Brightness.light
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: customOutlineButton(
                      text: "Cancel",
                      isRounded: false,
                      isSmall: false,
                      onTap: () => Get.back(),
                      outlineColor: theme.brightness == Brightness.light
                          ? ColorConstantsThemeT3.primaryColor
                          : ColorConstantsdarkThemeT3.primaryColor,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: customElevatedButton(
                      text: "Remove",
                      isSmall: true,
                      backColor: theme.brightness == Brightness.light
                          ? ColorConstantsThemeT3.primaryColor
                          : ColorConstantsdarkThemeT3.primaryColor,
                      isRounded: false,
                      isTextBold: true,
                      onTap: () {
                        Get.back();
                        controller.removeItem(priceId);
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15.h),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showActionConfirmation({
  required Function onTap,
  String? title,
  String? mainTitle,
}) async {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }

  final AddressController controller = Get.find<AddressController>();

  String addressType = '';
  final defaultAddress = controller.getAddressList
      .firstWhereOrNull((add) => add.isDefault == true);

  if (defaultAddress != null) {
    addressType = controller.addressTypes
            .firstWhereOrNull(
                (add) => add.lookupID == defaultAddress.addressType)
            ?.lookupCode ??
        '';
  }

  showModalBottomSheet(
    context: Get.context!,
    backgroundColor: Theme.of(Get.context!)
        .scaffoldBackgroundColor, // Key change: Set background color here
    isScrollControlled: true,
    builder: (context) {
      return Container(
        padding: EdgeInsets.only(
          top: 20.h,
          left: 20.w,
          right: 20.w,
          bottom: 25.h,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.grey.withOpacity(0.2)
                  : Colors.black.withOpacity(0.6),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mainTitle ??
                  "Are you sure you want to delete the address $addressType?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "Lato",
                fontSize: 15.r,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.textColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: customOutlineButton(
                    isSmall: true,
                    text: "No",
                    onTap: () => Get.back(),
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.primaryColor,
                  ),
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: customElevatedButton(
                    isSmall: true,
                    text: "Yes",
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    onTap: () {
                      Get.back();
                      onTap();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showConfirmation({
  required Function onTap,
  String? title,
  String? mainTitle,
}) async {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }

  final AddressController controller = Get.find<AddressController>();

  String addressType = '';
  final defaultAddress = controller.getAddressList
      .firstWhereOrNull((add) => add.isDefault == true);

  if (defaultAddress != null) {
    addressType = controller.addressTypes
            .firstWhereOrNull(
                (add) => add.lookupID == defaultAddress.addressType)
            ?.lookupCode ??
        '';
  }

  showModalBottomSheet(
    context: Get.context!,
    backgroundColor: Theme.of(Get.context!).scaffoldBackgroundColor,
    isScrollControlled: true,
    builder: (context) {
      return Container(
        padding: EdgeInsets.only(
          top: 20.h,
          left: 20.w,
          right: 20.w,
          bottom: 10.h,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.backgroundBoxColor,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.grey.withOpacity(0.2)
                  : Colors.black.withOpacity(0.6),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mainTitle ??
                  "Are you sure you want to remove your profile picture ?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "Lato",
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.textColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: customOutlineButton(
                    isSmall: true,
                    text: "Cancel",
                    onTap: () => Navigator.pop(context),
                    outlineColor:
                        Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT3.primaryColor
                            : ColorConstantsdarkThemeT3.primaryColor,
                  ),
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: customElevatedButton(
                    isSmall: true,
                    text: "Remove",
                    backColor: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.primaryColor,
                    onTap: () {
                      Navigator.pop(context);
                      onTap();
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 15.h),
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
          EdgeInsets.only(left: 30.w, bottom: 10.h, right: 30.w, top: 17.h),
      insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      title:
          Text(mainTitle ?? "Are you sure you want to delete ${title ?? ""}?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.r,
                color: Theme.of(Get.context!).brightness == Brightness.light
                    ? ColorConstantsThemeT3.textColor
                    : ColorConstantsdarkThemeT3.textColor,
                fontFamily: "Lato",
              )),
      contentPadding: EdgeInsets.only(bottom: 25.w, top: 10.h),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 90.w,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                backColor: Theme.of(Get.context!).brightness == Brightness.light
                    ? ColorConstantsThemeT3.primaryColor
                    : ColorConstantsdarkThemeT3.primaryColor,
                text: "No",
                onTap: () => Get.back()),
          ),
          SizedBox(width: 15.w),
          SizedBox(
            width: 90.w,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                backColor: Theme.of(Get.context!).brightness == Brightness.light
                    ? ColorConstantsThemeT3.primaryColor
                    : ColorConstantsdarkThemeT3.primaryColor,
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
