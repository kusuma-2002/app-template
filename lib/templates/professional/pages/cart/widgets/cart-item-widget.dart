import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/cart_product_model.dart';
import 'package:new_big_boss/templates/professional/widgets/modal_sheets.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_model.dart';
import '../../../../../utils/mini_func.dart';

import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';

import '../../product_details/product_details_page.dart';

class CartItemWidget extends GetView<CartController> {
  // ==> todo changing cart item widget
  final CartProductModel product;

  const CartItemWidget({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final ProductController productController = Get.find();
    final bool isOutOfStock = controller.getCartItems
                .firstWhere((item) => item.priceId == product.priceID)
                .stock ==
            0 ||
        product.stock == 0;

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
              () => showAvailableSizes(product, priceId));
        } else {
          onError("Something went wrong, please refresh after sometime!");
        }
      } catch (e) {
        onError(e.toString());
      }
      return null;
    }

    Widget manageCart(bool isAdd, int priceID) {
      final backgroundColor = isLight
          ? ColorConstantsThemeT2.primaryColor
          : ColorConstantsdarkThemeT2.primaryColor;
      final iconColor = isLight
          ? ColorConstantsdarkThemeT2.textColor
          : ColorConstantsThemeT2.textColor;

      return GestureDetector(
        onTap: () {
          controller.changeCartItem(
            priceId: priceID,
            isAdd: isAdd,
            showPopup: false,
            onError: (msg) => overlaySnackBar(message: msg, error: true),
            onSuccess: (_) {
              showNewDeleteProduct(product.priceID);
            },
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          padding: EdgeInsets.all(2.r),
          child: Icon(
            isAdd ? CupertinoIcons.add : CupertinoIcons.minus,
            size: 18.r,
            color: iconColor,
          ),
        ),
      );
    }

    Widget quantityWidget(int priceID) {
      return Container(
        width: 90.w,
        height: 32.h,
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            manageCart(false, priceID),
            Obx(() {
              final qty = controller.getCartItems
                  .firstWhere((item) => item.priceId == priceID)
                  .stock;

              print('------qty: $qty');
              return Text(
                qty.toString(),
                // controller.getCartItemsMap[priceID]!.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.iconColor
                          : ColorConstantsdarkThemeT2.subtextColor,
                    ),
              );
            }),
            manageCart(true, priceID),
          ],
        ),
      );
    }

    Future<void> navigateProDetails() async {
      try {
        // Use firstWhereOrNull or add null check
        final cartItem = controller.getCartItems
            .firstWhereOrNull((pro) => pro.priceId == product.priceID);

        if (cartItem == null) {
          overlaySnackBar(message: "Item not found in cart", error: true);
          return;
        }

        final productInfo = await controller.getProduct(
            productID: cartItem.productId,
            onError: (v) => overlaySnackBar(message: v));

        Get.to(() => ProductDetailsPage(
              product: productInfo,
              proPreview: null,
            ));
      } catch (e) {
        overlaySnackBar(message: "Error loading product details", error: true);
      }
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
                  decoration: BoxDecoration(
                    color: isLight
                        ? const Color(0xFFF9D0D0)
                        : ColorConstantsdarkThemeT2.backgroundBoxColor,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: Text(
                          "This item is currently out of stock.",
                          style: TextStyle(
                            color: const Color(0xFFE57373),
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        child: IconButton(
                          onPressed: () {
                            showNewDeleteProduct(product.priceID);
                          },
                          icon: SvgPicture.asset(
                              "lib/assets/icons/professional/cross.svg"),
                        ),
                      )
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(
                      left: 20.r, right: 20.r, top: 8.r, bottom: 12.r),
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
                                              color: Theme.of(context)
                                                          .brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT2
                                                      .subtextColor
                                                  : ColorConstantsdarkThemeT2
                                                      .subtextColor,
                                            ),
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
                                                Theme.of(context).brightness ==
                                                        Brightness.light
                                                    ? ColorConstantsThemeT2
                                                        .subtextColor
                                                    : ColorConstantsdarkThemeT2
                                                        .subtextColor,
                                          ),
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
                                                Theme.of(context).brightness ==
                                                        Brightness.light
                                                    ? ColorConstantsThemeT2
                                                        .subtextColor
                                                    : ColorConstantsdarkThemeT2
                                                        .subtextColor,
                                          ),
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
                                                Theme.of(context).brightness ==
                                                        Brightness.light
                                                    ? ColorConstantsThemeT2
                                                        .subtextColor
                                                    : ColorConstantsdarkThemeT2
                                                        .subtextColor,
                                          ),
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
                  decoration: BoxDecoration(
                    color: isLight
                        ? const Color(0xFFF9D0D0)
                        : ColorConstantsdarkThemeT2.backgroundBoxColor,
                  ),
                  child: const Text(
                    "",
                  ),
                ),
              ],
            )
          : Container(
              padding: EdgeInsets.symmetric(vertical: 12.r, horizontal: 20.r),
              // margin: EdgeInsets.symmetric(vertical: 8.r),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64.w,
                        height: 64.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10.r),
                          image: DecorationImage(
                            fit: BoxFit.cover,
                            image: CachedNetworkImageProvider(
                              product.imageName,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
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
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsThemeT2.textColor
                                              : ColorConstantsdarkThemeT2
                                                  .textColor,
                                        ),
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
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.textColor
                                            : ColorConstantsdarkThemeT2
                                                .subtextColor,
                                      ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4.h),

                            Text(
                              "Color: ${product.color}",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT2.subtextColor
                                        : ColorConstantsdarkThemeT2
                                            .subtextColor,
                                  ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              "Size: ${product.size}",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT2.subtextColor
                                        : ColorConstantsdarkThemeT2
                                            .subtextColor,
                                  ),
                            ),

                            // Quantity & Delete
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 24.r),
                        child: GestureDetector(
                          onTap: () {
                            if (Get.isSnackbarOpen) Get.closeAllSnackbars();
                            // final item = controller.getCartItems.firstWhere(
                            //     (item) => item.priceId == product.priceID);
                            final item = controller.getCartItems
                                .firstWhereOrNull(
                                    (item) => item.priceId == product.priceID);
                            overlayLoading(editCart(
                              productId: item!.productId,
                              context: context,
                              priceId: product.priceID,
                              onError: (msg) =>
                                  overlaySnackBar(message: msg, error: true),
                            ));
                          },
                          child: Text(
                            "Edit",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.r,
                              decorationColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor,
                              decoration: TextDecoration.underline,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      quantityWidget(product.priceID),
                    ],
                  ),
                  SizedBox(height: 2.h),
                ],
              ),
            ),
    );
  }
}
