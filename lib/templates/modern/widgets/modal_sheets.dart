// Company: ThreadNest Fashions.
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
import 'package:new_big_boss/utils/custom_logger.dart';
import 'package:new_big_boss/data/api/push_notifcations_api.dart';
import 'package:new_big_boss/models/address_model.dart';
import 'package:new_big_boss/models/product_model.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';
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
      backgroundColor: ColorConstantsTheme.scaffoldBgColor,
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
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent, // Important to avoid black corners
    builder: (BuildContext context) {
      return ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
        child: Container(
          height: 0.30.sh,
          decoration: BoxDecoration(
            color: ColorConstantsTheme.scaffoldBgColor,
          ),
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              children: [
                Text(
                  "Delete Account ?",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstantsTheme.redColor,
                        fontSize: 17.r,
                      ),
                ),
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
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                const Spacer(flex: 2),
                Row(
                  children: [
                    Expanded(
                      child: customOutlineButton(
                        text: "Confirm Delete",
                        isRounded: true,
                        isSmall: true,
                        outlineColor: ColorConstantsTheme.redColor,
                        onTap: () {
                          Get.back();
                          pageLoading(
                            context,
                            controller.deleteMember(
                              onError: (err) =>
                                  overlaySnackBar(message: err, error: true),
                              onSuccess: () =>
                                  Get.offAll(() => const NewLoginPage()),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 9.r),
                    Expanded(
                      child: customElevatedButton(
                        text: "Cancel",
                        isSmall: true,
                        onTap: () => Get.back(),
                        backColor: ColorConstantsTheme.redColor,
                        isRounded: true,
                        isTextBold: true,
                      ),
                    ),
                  ],
                ),
                const Spacer(flex: 1),
              ],
            ),
          ),
        ),
      );
    },
  );
}

void showNewDeleteAccount(BuildContext context) {
  final MemberController controller = Get.find();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      return ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
        child: Container(
          padding: EdgeInsets.all(20.r),
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsTheme.backgroundBoxColor
              : ColorConstantsdarkTheme.backgroundBoxColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Are you sure you want to delete your account?",
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      height: 1.5,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(height: 30.r),
              customElevatedButton(
                text: "Delete",
                isSmall: true,
                onTap: () {
                  Get.back();
                  pageLoading(
                    context,
                    controller.deleteMember(
                      onError: (err) =>
                          overlaySnackBar(message: err, error: true),
                      onSuccess: () => Get.offAll(() => const NewLoginPage()),
                    ),
                  );
                },
                backColor: ColorConstantsTheme.primaryColor,
                textColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.backgroundBoxColor
                    : ColorConstantsdarkTheme.backgroundBoxColor,
                isRounded: false,
                isTextBold: true,
              ),
              SizedBox(height: 15.r),
              customOutlineButton(
                text: "Cancel",
                isRounded: false,
                isSmall: false,
                onTap: () => Get.back(),
                outlineColor: ColorConstantsTheme.primaryColor,
              ),
              SizedBox(height: 10.r),
            ],
          ),
        ),
      );
    },
  );
}

void showNewDefaultAddress(BuildContext context, AddressModel address) {
  final AddressController controller = Get.find();
  final isLight = Theme.of(context).brightness == Brightness.light;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: isLight
        ? ColorConstantsTheme.backgroundBoxColor
        : ColorConstantsdarkTheme.backgroundBoxColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(15),
        topRight: Radius.circular(15),
      ),
    ),
    builder: (BuildContext context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Do you want to set this address as Default?",
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      height: 1.5,
                      color: isLight
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(height: 30.r),
              customElevatedButton(
                text: "Yes",
                isSmall: true,
                onTap: () {
                  Get.back();
                  overlayLoading(controller.changeDefaultAdd(
                      address: address,
                      onError: (msg) =>
                          overlaySnackBar(message: msg, error: true)));
                },
                backColor: ColorConstantsTheme.primaryColor,
                isRounded: false,
                textColor: isLight
                    ? ColorConstantsTheme.backgroundBoxColor
                    : ColorConstantsdarkTheme.backgroundBoxColor,
                isTextBold: true,
              ),
              SizedBox(height: 15.r),
              customOutlineButton(
                text: "No",
                isRounded: false,
                isSmall: false,
                onTap: () => Get.back(),
                outlineColor: ColorConstantsTheme.primaryColor,
              ),
              SizedBox(height: 10.r),
            ],
          ),
        ),
      );
    },
  );
}

void showNewDeleteAddress(BuildContext context, AddressModel address) {
  final AddressController controller = Get.find();
  final addType = controller.addressTypes
      .firstWhereOrNull((add) => add.lookupID == address.addressType)
      ?.lookupCode;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor:
        Colors.transparent, // Important: Make sheet background transparent
    builder: (BuildContext context) {
      return ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
        child: Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.backgroundBoxColor
                : ColorConstantsdarkTheme.backgroundBoxColor,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Are you sure you want to delete your address "$addType"?',
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 18.sp,
                      height: 1.5,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(height: 30.r),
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
                      onError: (err) => overlaySnackBar(message: err),
                    ),
                  );
                },
                backColor: ColorConstantsTheme.primaryColor,
                textColor: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.backgroundBoxColor
                    : ColorConstantsdarkTheme.backgroundBoxColor,
                isRounded: false,
                isTextBold: true,
              ),
              SizedBox(height: 15.r),
              customOutlineButton(
                text: "Cancel",
                isRounded: false,
                isSmall: false,
                onTap: () => Get.back(),
                outlineColor: ColorConstantsTheme.primaryColor,
              ),
              SizedBox(height: 10.r),
            ],
          ),
        ),
      );
    },
  );
}

void showLogout(BuildContext context) {
  final MemberController controller = Get.find();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).brightness == Brightness.light
        ? ColorConstantsTheme.backgroundBoxColor
        : ColorConstantsdarkTheme.backgroundBoxColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(15),
        topRight: Radius.circular(15),
      ),
    ),
    builder: (BuildContext context) {
      return Padding(
        padding: EdgeInsets.all(20.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Are you sure you want to logout?",
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 18.sp,
                    height: 1.5,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            SizedBox(height: 30.r),
            customElevatedButton(
              text: "Yes",
              isSmall: true,
              onTap: () {
                return overlayLoading(
                  controller.logout(
                    onSucces: () => Get.offAll(() => const NewLoginPage()),
                  ),
                );
              },
              backColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor,
              textColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.backgroundBoxColor
                  : ColorConstantsdarkTheme.backgroundBoxColor,
              isRounded: false,
              isTextBold: true,
            ),
            SizedBox(height: 15.r),
            customOutlineButton(
              text: "No",
              isRounded: false,
              isSmall: false,
              onTap: () => Get.back(),
              outlineColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor,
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
              color: ColorConstantsTheme.scaffoldBgColor),
          child: Padding(
            padding: EdgeInsets.all(18.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Contact US",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: ColorConstantsTheme.primaryColor,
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
                        backColor: ColorConstantsTheme.redColor,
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

  // showDialog(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         backgroundColor: Theme.of(context).brightness == Brightness.light
  //             ? ColorConstantsTheme.backgroundBoxColor
  //             : ColorConstantsdarkTheme.backgroundBoxColor,
  //         shape:
  //             RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
  //         title: Text("Do you want to receive Notifications ?",
  //             style: Theme.of(context).textTheme.titleLarge),
  //         actions: [
  //           TextButton(
  //               onPressed: () => pageLoading(context, denyNotifications()),
  //               child: Text("No",
  //                   style: Theme.of(context)
  //                       .textTheme
  //                       .bodyMedium
  //                       ?.copyWith(color: ColorConstants.redColor))),
  //           TextButton(
  //               onPressed: getNotifcationPermission,
  //               child: Text("Yes",
  //                   style: Theme.of(context).textTheme.bodyLarge?.copyWith(
  //                       color: ColorConstants.primaryColor,
  //                       fontWeight: FontWeight.bold))),
  //         ],
  //       );
  //     });

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent, // Important to remove the black corner
    builder: (context) {
      final isLightTheme = Theme.of(context).brightness == Brightness.light;
      final backgroundColor = isLightTheme
          ? ColorConstantsTheme.backgroundBoxColor
          : ColorConstantsdarkTheme.backgroundBoxColor;

      return ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
        child: Container(
          color: backgroundColor,
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Do you want to receive notifications?",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 16.sp,
                      fontFamily: "Plus Jakarta Sans",
                      color: isLightTheme
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                      fontWeight: FontWeight.w400,
                    ),
              ),
              SizedBox(height: 10.r),
              customElevatedButton(
                text: "Yes",
                isSmall: true,
                onTap: () {
                  getNotifcationPermission();
                },
                backColor: isLightTheme
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                textColor: isLightTheme
                    ? ColorConstantsTheme.backgroundBoxColor
                    : ColorConstantsdarkTheme.backgroundBoxColor,
                isRounded: false,
                isTextBold: true,
              ),
              SizedBox(height: 15.r),
              customOutlineButton(
                text: "No",
                isRounded: false,
                isSmall: false,
                onTap: () => Get.back(),
                outlineColor: isLightTheme
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
              ),
              SizedBox(height: 10.r),
            ],
          ),
        ),
      );
    },
  );
}

void showChangeMobileNo(BuildContext context) {
  showModalBottomSheet(
      backgroundColor: ColorConstantsTheme.scaffoldBgColor,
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
          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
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
                                ? ColorConstantsdarkTheme.primaryColor
                                    .withOpacity(0.6)
                                : ColorConstantsTheme.primaryColor
                                    .withOpacity(0.6);
                          } else if (isSelected) {
                            return isDark
                                ? ColorConstantsdarkTheme.primaryColor
                                : ColorConstantsTheme.primaryColor;
                          }
                          return Colors.transparent;
                        }

                        Color getTextColor() {
                          if (isInitial || isSelected) {
                            return isDark
                                ? ColorConstantsTheme.textColor
                                : ColorConstantsdarkTheme.textColor;
                          }
                          return isDark
                              ? ColorConstantsdarkTheme.primaryColor
                              : ColorConstantsTheme.primaryColor;
                        }

                        return GestureDetector(
                          onTap: () {
                            if (priceId == price.priceID) return;
                            // final qty =
                            //     cartController.getCartItemsMap[priceId] ?? 0;
                            final qty = cartController.getCartItems
                                    .firstWhereOrNull(
                                        (item) => item.priceId == priceId)
                                    ?.stock ??
                                0;

                            // final itemQty =
                            //     cartController.getCartItemsMap[price.priceID] ??
                            // 0;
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
                                          ? ColorConstantsdarkTheme.primaryColor
                                          : ColorConstantsTheme.primaryColor,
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
                    outlineColor: isDark
                        ? ColorConstantsdarkTheme.primaryColor
                        : ColorConstantsTheme.primaryColor,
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
                          text: "Save Changes",
                          textColor: isDark
                              ? ColorConstantsTheme.textColor
                              : ColorConstantsdarkTheme.textColor,
                          backColor: isSizeChanged
                              ? isDark
                                  ? ColorConstantsdarkTheme.primaryColor
                                  : ColorConstantsTheme.primaryColor
                              : (isDark
                                      ? ColorConstantsdarkTheme.primaryColor
                                      : ColorConstantsTheme.primaryColor)
                                  .withOpacity(0.6),
                          onTap: isSizeChanged
                              ? () {
                                  // final qty =
                                  //     cartController.getCartItemsMap[priceId] ??
                                  //         0;
                                  final qty = cartController.getCartItems
                                          .firstWhereOrNull(
                                              (item) => item.priceId == priceId)
                                          ?.stock ??
                                      0;

                                  // final oldQty = cartController.getCartItemsMap[
                                  //         controller.selectedProductSize!
                                  //             .prices[0].priceID] ??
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
                                      controller.selectedProductSize!.prices[0]
                                          .stock) {
                                    overlaySnackBar(
                                        message:
                                            "${product.productName} has only ${controller.selectedProductSize!.prices[0].stock} items in stock",
                                        error: true);
                                    return;
                                  }
                                  // cartController.manageCart(
                                  //   product: controller.selectedProductSize!,
                                  //   value: totalQty,
                                  // );
                                  cartController.replaceProductSize(
                                    prevPriceId: priceId,
                                    newQty: totalQty,
                                    newPrice: controller
                                        .selectedProductSize!.prices[0],
                                    productInfo: product,
                                  );
                                  // cartController.removeItem(priceId);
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
                    "lib/assets/icons/x.svg",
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

// Future<bool> showPageExitDialog(
//     {required BuildContext context,
//     required Function onTap,
//     String? title}) async {
//   bool? isPopup = await showDialog(
//     context: context,
//     builder: (_) => AlertDialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
//       titlePadding:
//           EdgeInsets.only(left: 30.r, bottom: 10.r, right: 30.r, top: 17.r),
//       insetPadding: EdgeInsets.symmetric(horizontal: 45.r),
//       backgroundColor: Colors.white,
//       surfaceTintColor: Colors.white,
//       title: Text(title ?? "Are you sure you want to exit the page?",
//           textAlign: TextAlign.center,
//           style: Theme.of(context)
//               .textTheme
//               .bodyMedium
//               ?.copyWith(fontSize: 17.r, color: Colors.black)),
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
//                 onTap: () => Navigator.of(context).pop(false)),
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
//                   Navigator.of(context).pop(true);
//                   onTap();
//                 }),
//           ),
//         ],
//       ),
//     ),
//   );
//   return isPopup ?? false;
// }
Future<bool> showPageExit({
  required BuildContext context,
  required Function onTap,
  String? title,
}) async {
  final theme = Theme.of(context);
  final CartController controller = Get.find();
  bool? isPopup = await showModalBottomSheet(
    backgroundColor: Colors
        .transparent, // 👈 Needed to allow rounded corners to show properly
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(15),
        topRight: Radius.circular(15),
      ),
    ),
    context: context,
    builder: (BuildContext context) {
      final theme = Theme.of(context);
      return Container(
        padding: EdgeInsets.only(top: 15.h, left: 20.w, right: 20.w),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title ?? "Are you sure you want to exit the page?",
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 16.sp,
                    color: theme.brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            SizedBox(height: 16.r),

            /// Confirm Button
            customElevatedButton(
              text: "Yes",
              isSmall: true,
              backColor: theme.brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor,
              textColor: theme.brightness == Brightness.light
                  ? ColorConstantsTheme.backgroundBoxColor
                  : ColorConstantsdarkTheme.backgroundBoxColor,
              isRounded: false,
              isTextBold: true,
              onTap: () {
                Navigator.of(context).pop(true);
                onTap();
              },
            ),
            SizedBox(height: 15.r),

            /// Cancel Button
            customOutlineButton(
              text: "No",
              isRounded: false,
              isSmall: false,
              onTap: () => Get.back(),
              outlineColor: theme.brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor,
            ),
            SizedBox(height: 10.r),
          ],
        ),
      );
    },
  );
  return isPopup ?? false;
}

Future<void> showNewDeleteProduct(BuildContext context, int priceID) async {
  final theme = Theme.of(context);
  final CartController controller = Get.find();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent, // ✅ Transparent background
    builder: (BuildContext context) {
      final theme = Theme.of(context);
      return ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
        child: Container(
          padding: EdgeInsets.all(20.r),
          color: theme.scaffoldBackgroundColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Are you sure you want to delete the product from the cart?",
                textAlign: TextAlign.start,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 18.sp,
                  height: 1.5,
                  color: theme.brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 30.r),
              customElevatedButton(
                text: "Delete",
                isSmall: true,
                backColor: theme.brightness == Brightness.light
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                textColor: theme.brightness == Brightness.light
                    ? ColorConstantsTheme.backgroundBoxColor
                    : ColorConstantsdarkTheme.backgroundBoxColor,
                isRounded: false,
                isTextBold: true,
                onTap: () {
                  Get.back();
                  controller.removeItem(priceID);
                },
              ),
              SizedBox(height: 15.r),
              customOutlineButton(
                text: "Cancel",
                isRounded: false,
                isSmall: false,
                onTap: () => Get.back(),
                outlineColor: theme.brightness == Brightness.light
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
              ),
              SizedBox(height: 10.r),
            ],
          ),
        ),
      );
    },
  );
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
                backColor: ColorConstantsTheme.greenColor,
                text: "No",
                onTap: () => Get.back()),
          ),
          SizedBox(width: 15.r),
          SizedBox(
            width: 90.r,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                backColor: ColorConstantsTheme.redColor,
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
                backColor: ColorConstantsTheme.greenColor,
                text: "No",
                onTap: () => Get.back()),
          ),
          SizedBox(width: 15.r),
          SizedBox(
            width: 90.r,
            child: customElevatedButton(
                isSmall: true,
                isRounded: true,
                backColor: ColorConstantsTheme.redColor,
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
