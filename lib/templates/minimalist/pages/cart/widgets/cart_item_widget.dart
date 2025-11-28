/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The CartItemWidget is a UI component that displays individual product details in the cart.
///  It shows the product image, brand, size, and color, and allows users to adjust the quantity using add and subtract buttons.
/// The widget also shows the discounted price of the product and provides an option to remove the item from the cart.
/// The layout is responsive using ScreenUtil, and accessibility is ensured using Semantics for better screen reader support.
///  The cart item data is managed by the CartController, which handles updates to the quantity and item removal.

/// Modifications:
///
///

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/cart_product_model.dart';
import '../../../../../models/product_preview_model.dart';
import '../../../../../utils/mini_func.dart';
import '../../../utils/modal_sheets.dart';
import '../../../../../models/product_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../product_details/product_details_page.dart';

// Appify@123

class CartItemWidget extends GetView<CartController> {
  final CartProductModel product;
  // final ProductModel product;
  const CartItemWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // final bool isOutOfStock = product.stock == 0;
    final bool isOutOfStock = controller.getCartItems
                .firstWhere((item) => item.priceId == product.priceID)
                .stock ==
            0 ||
        product.stock == 0;
    Widget customDivider() {
      return Container(
        width: 1.5,
        height: 12,
        margin: EdgeInsets.symmetric(horizontal: 12.r),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: ColorConstants.boxColor),
      );
    }

    final discPrice = getIndRupee(getDiscountAmt(
        discountType: product.discountType,
        discountValue: product.discount,
        actualAmount: product.price));

    Future<ProductModel?> editCart({
      required int productId,
      required BuildContext context,
      required int priceId,
      required Function(String) onError,
    }) async {
      try {
        final product =
            await controller.getProduct(productID: productId, onError: onError);
        if (product != null) {
          Future.delayed(const Duration(milliseconds: 500),
              () => showAvailableSizes(context, product, priceId));
        } else {
          onError("Something went wrong, please refresh after sometime!");
        }
      } catch (e) {
        onError(e.toString());
      }
      return null;
    }

    Widget addorSubWidget(int priceID) {
      Widget manageCart(bool isAdd) {
        return Semantics(
          button: true,
          enabled: true,
          focusable: true,
          identifier: isAdd ? "btn_add" : "btn_subtract",
          child: GestureDetector(
            onTap: isOutOfStock
                ? null
                : () => controller.changeCartItem(
                      priceId: priceID,
                      isAdd: isAdd,
                      showPopup: false,
                      onError: (msg) =>
                          overlaySnackBar(message: msg, error: true),
                      onSuccess: (msg) =>
                          overlaySnackBar(message: msg, error: true),
                    ),
            child: Container(
                width: 20.r,
                height: 20.r,
                padding: EdgeInsets.all(3.r),
                decoration: BoxDecoration(
                    color: isAdd
                        ? ColorConstants.greenColor
                        : ColorConstants.boxColor,
                    borderRadius: BorderRadius.circular(5.r)),
                child: Center(
                    child: Icon(
                  isAdd ? CupertinoIcons.add : CupertinoIcons.minus,
                  color: isAdd
                      ? ColorConstants.boxColor
                      : ColorConstants.textNeutral,
                  // Colors.black,
                  size: 12.r,
                ))),
          ),
        );
      }

      return Container(
        width: 85.r,
        height: 30.r,
        margin: EdgeInsets.only(right: 12.r),
        padding: EdgeInsets.all(5.r),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5.r),
            color: Colors.grey.shade100),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            manageCart(false),
            Obx(() {
              final qty = controller.getCartItems
                  .firstWhere((item) => item.priceId == priceID)
                  .stock;
              return Text(
                qty.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                      fontFamily: "Lato",
                    ),
              );
            }),
            manageCart(true),
          ],
        ),
      );
    }

    Future<void> navigateProDetails() async {
      final productId = controller.getCartItems
          .firstWhere((pro) => pro.priceId == product.priceID)
          .productId;
      final productInfo = await controller.getProduct(
          productID: productId, onError: (v) => overlaySnackBar(message: v));

      if (productInfo == null) {
        overlaySnackBar(message: "Currently item is not available");
        return;
      }
      Get.to(() => ProductDetailsPage(
            product: productInfo,
            proPreview: ProductPreviewModel(
                productID: productInfo.productID,
                productName: productInfo.productName,
                category: productInfo.category,
                brand: productInfo.brand,
                price: product.price,
                imageName: productInfo.images.first.imageName,
                categoryName: "",
                breadCrumb: "",
                isNew: false,
                stock: product.stock),
          ));
    }

    return GestureDetector(
      onTap: () => overlayLoading(navigateProDetails()),
      child: isOutOfStock
          ? Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 50.h,
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  decoration: const BoxDecoration(color: Color(0xFFF9D0D0)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: Text(
                          "This item is currently out of stock.",
                          style: TextStyle(
                            color: ColorConstants.redColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        child: IconButton(
                          onPressed: () {
                            showActionConfirmation(
                                onTap: () =>
                                    controller.removeItem(product.priceID));
                          },
                          icon: SvgPicture.asset(
                            "lib/assets/icons/professional/cross.svg",
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(
                      left: 12.r, right: 12.r, top: 8.r, bottom: 12.r),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42.w,
                            height: 42.h,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            clipBehavior: Clip
                                .hardEdge, // Ensure rounded corners apply to child
                            child: ColorFiltered(
                              colorFilter: const ColorFilter.matrix(<double>[
                                0.2126,
                                0.7152,
                                0.0722,
                                0,
                                0,
                                0.2126,
                                0.7152,
                                0.0722,
                                0,
                                0,
                                0.2126,
                                0.7152,
                                0.0722,
                                0,
                                0,
                                0,
                                0,
                                0,
                                1,
                                0,
                              ]),
                              child: CachedNetworkImage(
                                imageUrl: product.imageName,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        product.productName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w700,
                                                color: ColorConstants
                                                    .bigTextColor),
                                      ),
                                    ),
                                    Text(
                                      // getIndRupee(finalPrice),
                                      discPrice,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  ColorConstants.bigTextColor),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  children: [
                                    Text(
                                      "Color: ${product.color}",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  ColorConstants.bigTextColor),
                                    ),
                                    SizedBox(width: 40.w),
                                    Text(
                                      "Size: ${product.size}",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  ColorConstants.bigTextColor),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  height: 10.h,
                  padding: EdgeInsets.symmetric(
                    vertical: 0.2.h,
                  ),
                  decoration: const BoxDecoration(color: Color(0xFFF9D0D0)),
                  child: const Text(
                    "",
                  ),
                ),
              ],
            )
          : Container(
              height: 136.r,
              width: double.maxFinite,
              margin: EdgeInsets.symmetric(vertical: 8.r),
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                  color: ColorConstants.boxColor,
                  // color: Colors.white,
                  boxShadow: ColorConstants.boxShadow,
                  borderRadius: BorderRadius.circular(10.r),
                  border:
                      Border.all(color: ColorConstants.greyBorder, width: 1.5)),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80.r,
                        height: 80.r,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.r),
                            image: DecorationImage(
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              image: CachedNetworkImageProvider(
                                product.imageName,
                              ),
                            )),
                      ),
                      Flexible(
                        child: Padding(
                          padding: EdgeInsets.only(left: 12.r),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Semantics(
                                      enabled: true,
                                      identifier: "txt_${product.brand}",
                                      child: Text(product.brand,
                                          maxLines: 1,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12.r,
                                                  letterSpacing: 0.3.r,
                                                  color: ColorConstants
                                                      .primaryTextColor)),
                                    ),
                                  ),
                                  SizedBox(width: 10.r),
                                  GestureDetector(
                                      onTap: () {
                                        if (Get.isSnackbarOpen) {
                                          Get.closeAllSnackbars();
                                        }
                                        final item = controller.getCartItems
                                            .firstWhere((item) =>
                                                item.priceId ==
                                                product.priceID);
                                        overlayLoading(editCart(
                                          productId: item.productId,
                                          context: context,
                                          priceId: product.priceID,
                                          onError: (msg) => overlaySnackBar(
                                              message: msg, error: true),
                                        ));
                                      },
                                      child: Semantics(
                                        identifier: "btn_edit_cart_item",
                                        button: true,
                                        excludeSemantics: true,
                                        child: SvgPicture.asset(
                                          "lib/assets/icons/Edit.svg",
                                          color:
                                              ColorConstants.primaryIconColor,
                                          width: 18.r,
                                          height: 18.r,
                                        ),
                                      )),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 5.r),
                                child: Semantics(
                                  enabled: true,
                                  identifier: "txt_${product.productName}",
                                  child: Text(product.productName,
                                      textAlign: TextAlign.left,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            // color: Colors.black87,
                                            color: ColorConstants.textNeutral,
                                            fontSize: 15.r,
                                            letterSpacing: 0.28.r,
                                            fontWeight: FontWeight.w600,
                                          )),
                                ),
                              ),
                              Row(
                                children: [
                                  Row(
                                    children: [
                                      Semantics(
                                        enabled: true,
                                        identifier: "txt_size",
                                        child: Text("Size:",
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 15.r,
                                                    letterSpacing: 0.3.r,
                                                    color: ColorConstants.isDark
                                                        ? Colors.white
                                                        : ColorConstants
                                                            .bigTextColor
                                                    // const Color.fromRGBO(
                                                    //     50, 54, 67, 1)
                                                    )),
                                      ),
                                      Container(
                                        height: 22.r,
                                        constraints:
                                            BoxConstraints(minWidth: 22.r),
                                        margin: EdgeInsets.symmetric(
                                            horizontal: 5.r, vertical: 3.r),
                                        padding: EdgeInsets.all(3.r),
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          border: Border.all(
                                              color: ColorConstants
                                                  .primaryTextColor,
                                              width: 1.2.r),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Center(
                                            child: Semantics(
                                          enabled: true,
                                          identifier: "txt_${product.size}",
                                          child: Text(product.size,
                                              maxLines: 1,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: ColorConstants
                                                          .primaryTextColor)),
                                        )),
                                      )
                                    ],
                                  ),
                                  customDivider(),
                                  Semantics(
                                    enabled: true,
                                    identifier: "txt_color",
                                    child: Text("Color:\t\t",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 15.r,
                                                color: ColorConstants.isDark
                                                    ? Colors.white
                                                    : ColorConstants.textNeutral
                                                //  Colors.black
                                                )),
                                  ),
                                  Expanded(
                                    child: Semantics(
                                      enabled: true,
                                      identifier: "txt_${product.color}",
                                      child: Text(product.color,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13.r,
                                                  letterSpacing: 0.2.r,
                                                  color: ColorConstants.isDark
                                                      ? Colors.white
                                                      : ColorConstants
                                                          .textNeutral
                                                  //  Colors.black87
                                                  )),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Semantics(
                        enabled: true,
                        identifier: "txt_$discPrice",
                        child: Text(discPrice,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    color: ColorConstants.priceColor,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 19.r,
                                    letterSpacing: 0.4.r)),
                      ),
                      Expanded(
                          child: Align(
                              alignment: Alignment.centerRight,
                              child: addorSubWidget(product.priceID))),
                      InkWell(
                          onTap: () => showActionConfirmation(
                              onTap: () =>
                                  controller.removeItem(product.priceID)),
                          child: Semantics(
                            identifier: "btn_delete_cart_item",
                            button: true,
                            excludeSemantics: true,
                            child: SvgPicture.asset(
                                "lib/assets/icons/minimalist/Delete.svg",
                                width: 16.r,
                                color: ColorConstants.redColor),
                          ))
                    ],
                  )
                ],
              ),
            ),
    );
  }

  // Future<void> showNewDeleteProduct(
  //     // BuildContext context,
  //     int priceId) async {
  //   await showDialog(
  //     context: Get.context!,
  //     builder: (BuildContext context) {
  //       final theme = Theme.of(context);
  //       final CartController controller = Get.find();
  //       final isLight = theme.brightness == Brightness.light;
  //       final textColor = ColorConstants.textColor;

  //       final primaryColor = ColorConstants.primaryColor;

  //       return Dialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(20.r),
  //         ),
  //         backgroundColor: theme.scaffoldBackgroundColor,
  //         child: Padding(
  //           padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 24.r),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Text(
  //                 "Are you sure you want to remove the product  from the cart ?",
  //                 textAlign: TextAlign.center,
  //                 style: theme.textTheme.bodyMedium?.copyWith(
  //                   fontSize: 14.sp,
  //                   height: 1.5,
  //                   color: textColor,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //               SizedBox(height: 10.r),
  //               Row(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   SizedBox(
  //                     height: 46.r,
  //                     width: 120.r,
  //                     child: customOutlineButton(
  //                       text: "Cancel",
  //                       isRounded: false,
  //                       isSmall: false,
  //                       onTap: () => Get.back(),
  //                       outlineColor: primaryColor,
  //                     ),
  //                   ),
  //                   SizedBox(width: 20.r),
  //                   SizedBox(
  //                     height: 46.r,
  //                     width: 120.r,
  //                     child: customElevatedButton(
  //                       text: "Remove",
  //                       isSmall: true,
  //                       backColor: primaryColor,
  //                       isRounded: true,
  //                       isTextBold: true,
  //                       onTap: () {
  //                         Get.back();
  //                         controller.removeItem(priceId);
  //                       },
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }
}
