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
import 'package:new_big_boss/models/cart_product_model.dart';
import 'package:new_big_boss/templates/gold/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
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
                  width: 35.r, color: ColorConstantsTheme.primaryColor)),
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
  showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: FutureBuilder(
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
              }),
        );
      });
}

void showNewDefaultAddress(BuildContext context, AddressModel address) {
  final AddressController controller = Get.find();
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsTheme.backgroundBoxColor
            : ColorConstantsdarkTheme.backgroundBoxColor,
        child: Container(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Do you want to set this address as Default?",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      height: 1.5,
                      fontFamily: "Montserrat",
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(height: 30.r),
              Row(
                children: [
                  Expanded(
                    child: customOutlineButton(
                      text: "No",
                      isRounded: false,
                      isSmall: false,
                      onTap: () => Get.back(),
                      outlineColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT4.text
                              : ColorConstantsdarkThemeT4.textPrimary,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: customElevatedButton(
                      text: "Yes",
                      isSmall: false,
                      useGradient: true,
                      onTap: () {
                        Get.back();
                        overlayLoading(controller.changeDefaultAdd(
                            address: address,
                            onError: (msg) =>
                                overlaySnackBar(message: msg, error: true)));
                      },
                      backColor: ColorConstantsTheme.primaryColor,
                      isRounded: false,
                      textColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT4.backgroundColor
                              : ColorConstantsdarkThemeT4.backgroundColor,
                      isTextBold: true,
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

void showDeleteAccount(BuildContext context) {
  final MemberController controller = Get.find();
  showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          backgroundColor: ColorConstants.scaffoldBgColor,
          child: Container(
            padding: EdgeInsets.all(18.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Delete Account ?",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontFamily: "Montserrat",
                        color: ColorConstants.redColor,
                        fontSize: 17.r)),
                Padding(
                    padding: EdgeInsets.symmetric(vertical: 11.r),
                    child: Text(
                        "Are you sure you want to delete your account? This action is irreversible. All your data will be permanently deleted and if you have an order in progress, it cannot be tracked and might affect delivery.",
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.r,
                            height: 1.25.r,
                            letterSpacing: 0.2,
                            fontFamily: "Montserrat",
                            color: Colors.black,
                            fontWeight: FontWeight.w500))),
                SizedBox(height: 20.r),
                Row(
                  children: [
                    Expanded(
                      child: customOutlineButton(
                          text: "Confirm Delete",
                          isRounded: true,
                          isSmall: true,
                          outlineColor: ColorConstants.redColor,
                          onTap: () {
                            Get.back();
                            pageLoading(
                                context,
                                controller.deleteMember(
                                    onError: (err) => overlaySnackBar(
                                        message: err, error: true),
                                    onSuccess: () =>
                                        Get.offAll(() => NewLoginPage(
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
                            backColor: ColorConstants.redColor,
                            isRounded: true,
                            isTextBold: true)),
                  ],
                ),
              ],
            ),
          ),
        );
      });
}

void showNewDeleteAccount(BuildContext context) {
  final MemberController controller = Get.find();
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        backgroundColor: ColorConstantsTheme.backgroundBoxColor,
        child: Container(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Are you sure you want to delete your account?",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      height: 1.5,
                      fontFamily: "Montserrat",
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(height: 30.r),
              Row(
                children: [
                  Expanded(
                    child: customElevatedButton(
                      text: "Delete",
                      useGradient: true,
                      isSmall: true,
                      onTap: () {
                        Get.back();
                        pageLoading(
                            context,
                            controller.deleteMember(
                                onError: (err) =>
                                    overlaySnackBar(message: err, error: true),
                                onSuccess: () => Get.offAll(() => NewLoginPage(
                                      loginpage: true,
                                    ))));
                      },
                      isRounded: false,
                      isTextBold: true,
                    ),
                  ),
                  SizedBox(width: 15.r),
                  Expanded(
                    child: customOutlineButton(
                      text: "Cancel",
                      isRounded: false,
                      isSmall: true,
                      onTap: () => Get.back(),
                      outlineColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT4.text
                              : ColorConstantsdarkThemeT4.textPrimary,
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

void showNewDeleteAddress(BuildContext context, AddressModel address) {
  final AddressController controller = Get.find();
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: Container(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Are you sure you want to delete your address?",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      height: 1.5,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT4.textPrimary
                          : ColorConstantsdarkThemeT4.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(height: 20.r),
              Row(
                children: [
                  Expanded(
                    child: customOutlineButton(
                      text: "Cancel",
                      isRounded: false,
                      isSmall: true,
                      onTap: () => Get.back(),
                      outlineColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT4.text
                              : ColorConstantsdarkThemeT4.textPrimary,
                    ),
                  ),
                  SizedBox(width: 15.r),
                  Expanded(
                    child: customElevatedButton(
                      text: "Delete",
                      isSmall: true,
                      useGradient: true,
                      onTap: () {
                        Get.back();
                        pageLoading(
                            context,
                            controller.removeWarehouse(
                                pageContext: context,
                                address: address,
                                onError: (err) =>
                                    overlaySnackBar(message: err)));
                      },
                      backColor: ColorConstantsTheme.primaryColor,
                      isRounded: false,
                      isTextBold: true,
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

void showLogout(BuildContext context) {
  final MemberController controller = Get.find();
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        backgroundColor: ColorConstantsThemeT4.backgroundColor,
        child: Container(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Are you sure you want to logout?",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      height: 1.5,
                      color: Colors.black,
                      fontFamily: "Montserrat",
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(height: 30.r),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 53.h,
                      child: customElevatedButton(
                        text: "Yes",
                        isSmall: true,
                        useGradient: true,
                        onTap: () {
                          Get.back();
                          Get.offAll(() => NewLoginPage(
                                loginpage: true,
                              ));
                        },
                        isRounded: false,
                        isTextBold: true,
                      ),
                    ),
                  ),
                  SizedBox(width: 15.r),
                  Expanded(
                    child: customOutlineButton(
                      text: "No",
                      isRounded: false,
                      isSmall: false,
                      onTap: () => Get.back(),
                      outlineColor:
                          Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT4.text
                              : ColorConstantsdarkThemeT4.textPrimary,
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

void showContactSupport(BuildContext context) {
  showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          backgroundColor: ColorConstants.scaffoldBgColor,
          child: Container(
            padding: EdgeInsets.all(18.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          title: Text("Do you want to receive Notifications ?",
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    fontSize: 20.sp,
                    fontFamily: "Montserrat",
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.textPrimary
                        : ColorConstantsdarkThemeT4.textPrimary,
                  )),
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
                                ? ColorConstantsThemeT4.primaryColorBottom
                                : ColorConstantsdarkThemeT4.primaryColorBottom,
                        isSmall: true,
                        text: 'No',
                        onTap: () => pageLoading(context, denyNotifications())),
                  ),
                  SizedBox(
                    width: 10.r,
                  ),
                  Expanded(
                    child: customElevatedButton(
                        isSmall: true,
                        useGradient: true,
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
  showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          backgroundColor: ColorConstants.scaffoldBgColor,
          child: Container(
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

  showDialog(
    context: context,
    builder: (BuildContext context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        contentPadding: const EdgeInsets.all(16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Size :",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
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
                                    ? ColorConstantsdarkThemeT2
                                        .backgroundBoxColor
                                    : ColorConstantsThemeT2.backgroundBoxColor);
                          }
                          return isDark
                              ? ColorConstantsdarkThemeT2.primaryColor
                              : ColorConstantsThemeT2.primaryColor;
                        }

                        return GestureDetector(
                          onTap: () {
                            if (priceId == price.priceID) return;
                            final qty =
                                cartController.getCartItems[priceId] ?? 0;
                            final itemQty =
                                cartController.getCartItems[price.priceID] ?? 0;
                            final totalQty = (qty as int) + (itemQty as int);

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
                                          ? ColorConstantsdarkThemeT2
                                              .primaryColor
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
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: customOutlineButton(
                    text: "Cancel",
                    isRoundedHaf: true,
                    outlineColor: isDark
                        ? ColorConstantsdarkThemeT2.primaryColor
                        : ColorConstantsThemeT2.primaryColor,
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
                        final isSizeChanged =
                            controller.selectedProductSize?.prices[0].priceID !=
                                priceId;
                        return customElevatedButton(
                          isTextBold: true,
                          isRounded: true,
                          text: "Save",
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
                                  final qty =
                                      cartController.getCartItems[priceId] ?? 0;
                                  final oldQty = cartController.getCartItems[
                                          controller.selectedProductSize!
                                              .prices[0].priceID] ??
                                      0;
                                  final totalQty =
                                      (qty as int) + (oldQty as int);

                                  if (totalQty >
                                      controller.selectedProductSize!.prices[0]
                                          .stock) {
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
          ? ColorConstantsThemeT4.backgroundColor
          : ColorConstantsdarkThemeT4.backgroundColor,
      surfaceTintColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT4.backgroundColor
          : ColorConstantsdarkThemeT4.backgroundColor,
      title: Text(title ?? "Are you sure you want to exit the page?",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16.r,
              fontFamily: "Montserrat",
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT4.textPrimary
                  : ColorConstantsdarkThemeT4.textPrimary)),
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
                    ? ColorConstantsThemeT4.text
                    : ColorConstantsdarkThemeT4.textPrimary),
          ),
          SizedBox(width: 15.r),
          Expanded(
            child: customElevatedButton(
                isSmall: true,
                isRounded: false,
                useGradient: true,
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
    CartProductModel product) async {
  await showDialog(
    context: Get.context!,
    builder: (BuildContext context) {
      final theme = Theme.of(context);
      final CartController controller = Get.find();
      final isLight = theme.brightness == Brightness.light;
      final textColor = isLight
          ? ColorConstantsThemeT4.textPrimary
          : ColorConstantsdarkThemeT4.textPrimary;
      final primaryColor = isLight
          ? ColorConstantsThemeT4.textPrimary
          : ColorConstantsdarkThemeT4.backgroundColor;

      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT4.backgroundColor
            : Theme.of(context).scaffoldBackgroundColor,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          padding: EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Are you sure you want to remove product from the cart?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.sp,
                  height: 1.4,
                  color: textColor,
                  fontFamily: "Montserrat",
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 20.r),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: customOutlineButton(
                      text: "No",
                      isSmall: true,
                      onTap: () => Get.back(),
                      outlineColor: primaryColor,
                      textColor: textColor,
                    ),
                  ),
                  SizedBox(width: 20.r),
                  Expanded(
                    child: customElevatedButton(
                      text: "Yes",
                      useGradient: true,
                      isSmall: true,
                      textColor: Colors.white,
                      onTap: () {
                        Get.back();
                        controller.removeItem(product.priceID);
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

Future<void> showActionConfirmation({
  required Function onTap,
  String? title,
  required BuildContext context,
  String? mainTitle,
}) async {
  if (Get.isSnackbarOpen) {
    Get.closeAllSnackbars();
  }

  await showDialog(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      final isLight = theme.brightness == Brightness.light;

      final textColor = isLight
          ? ColorConstantsThemeT2.textColor
          : ColorConstantsdarkThemeT2.textColor;

      final backgroundColor = theme.scaffoldBackgroundColor;

      final surfaceTintColor = isLight
          ? ColorConstantsThemeT4.backgroundColor
          : ColorConstantsdarkThemeT4.backgroundColor;

      return AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
        titlePadding:
            EdgeInsets.only(left: 20.w, bottom: 10.r, right: 20.w, top: 17.r),
        insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
        backgroundColor: backgroundColor,
        surfaceTintColor: surfaceTintColor,
        title: Text(
          mainTitle ?? "Are you sure you want to delete ${title ?? ""}?",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17.r,
            color: textColor,
            fontFamily: "Montserrat",
          ),
        ),
        contentPadding:
            EdgeInsets.only(bottom: 25.r, top: 10.r, left: 16.r, right: 16.r),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: customOutlineButton(
                isSmall: true,
                text: "No",
                onTap: () => Navigator.of(context).pop(),
                outlineColor: ColorConstantsThemeT4.primaryColorBottom,
              ),
            ),
            SizedBox(width: 15.r),
            Expanded(
              child: customElevatedButton(
                isRounded: false,
                useGradient: true,
                text: "Yes",
                isSmall: true,
                onTap: () {
                  Navigator.of(context).pop();
                  onTap();
                },
              ),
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
                useGradient: true,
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
                useGradient: true,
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
