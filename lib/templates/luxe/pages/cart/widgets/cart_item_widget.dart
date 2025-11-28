import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/cart_product_model.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/product_model.dart';
import '../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/modal_sheets.dart';
import '../../product_details/product_details_page.dart';

class CartItemWidget extends GetView<CartController> {
  final CartProductModel product;

  const CartItemWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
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
              () => showAvailableSizes(context, product, priceId));
        } else {
          onError("Something went wrong, please refresh after sometime!");
        }
      } catch (e) {
        onError(e.toString());
      }
      return null;
    }

    Widget manageCart(bool isAdd, int priceID) {
      return Semantics(
        button: true,
        enabled: true,
        focusable: true,
        identifier: isAdd ? "btn_add" : "btn_subtract",
        child: GestureDetector(
          onTap: () => controller.changeCartItem(
            priceId: priceID,
            isAdd: isAdd,
            showPopup: false,
            onError: (msg) => overlaySnackBar(message: msg, error: true),
            onSuccess: (msg) => overlaySnackBar(message: msg, error: true),
          ),
          child: Container(
              width: 25.r,
              height: 25.r,
              padding: EdgeInsets.all(3.r),
              child: Center(
                  child: Icon(
                isAdd ? CupertinoIcons.add : CupertinoIcons.minus,
                color: isAdd
                    ? Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.subtextColor
                        : ColorConstantsdarkThemeT3.textColor
                    : Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.subtextColor
                        : ColorConstantsdarkThemeT3.textColor,
                size: 20.r,
              ))),
        ),
      );
    }

    Widget quantityWidget(int priceID) {
      return Container(
        width: 95.w,
        height: 28.h,
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.disabledColor.withOpacity(0.2)
                : ColorConstantsdarkThemeT3.textColor,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            manageCart(false, priceID),
            Container(
              width: 0.5.w,
              height: 23.h,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.disabledColor.withOpacity(0.3.r)
                  : ColorConstantsdarkThemeT3.textColor,
            ),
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
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT3.subtextColor
                          : ColorConstantsdarkThemeT3.textColor,
                    ),
              );
            }),
            Container(
              width: 0.5.w,
              height: 23.h,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT3.disabledColor.withOpacity(0.3.r)
                  : ColorConstantsdarkThemeT3.textColor,
            ),
            manageCart(true, priceID),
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
      Get.to(() => ProductDetailsPage(
            product: productInfo,
            proPreview: null,
          ));
    }

    return Padding(
      padding: EdgeInsets.only(
        left: 15.w,
        // right: 10.w,
      ),
      child: GestureDetector(
        onTap: isOutOfStock ? null : () => overlayLoading(navigateProDetails()),
        child: Container(
          padding: EdgeInsets.only(
              left: 10.w,
              right: 10.w,
              top: isOutOfStock ? 6.h : 2.h,
              bottom: isOutOfStock ? 6.h : 2.h),
          decoration: BoxDecoration(
            border: isOutOfStock
                ? Border.all(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.deleteIconColor
                        : ColorConstantsdarkThemeT3.deleteIconColor,
                    width: 0.5)
                : null,
            borderRadius: BorderRadius.circular(12.r),
            color: isOutOfStock ? const Color(0xFFFFE8E6) : Colors.transparent,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isOutOfStock ? 80.w : 110.w,
                height: isOutOfStock ? 85.h : 110.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    colorFilter: isOutOfStock
                        ? ColorFilter.mode(
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.subtextColor
                                : ColorConstantsdarkThemeT3.textColor,
                            BlendMode.saturation,
                          )
                        : null,
                    image: CachedNetworkImageProvider(
                      product.imageName,
                    ),
                  ),
                ),
              ),
              SizedBox(width: isOutOfStock ? 12.w : 20.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isOutOfStock)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Out of stock",
                              style: TextStyle(
                                fontFamily: "Lato",
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.deleteIconColor
                                    : ColorConstantsdarkThemeT3.deleteIconColor,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                showNewDeleteProduct(context, product.priceID),
                            child: Icon(
                              Icons.close,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.deleteIconColor
                                  : ColorConstantsdarkThemeT3.deleteIconColor,
                            ),
                          ),
                        ],
                      ),
                    SizedBox(height: isOutOfStock ? 4.h : 0),
                    Text(
                      product.productName,
                      maxLines: isOutOfStock ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: isOutOfStock ? 13.sp : 13.sp,
                            fontWeight: isOutOfStock
                                ? FontWeight.w500
                                : FontWeight.w700,
                            fontFamily: "Lato",
                            color: isOutOfStock
                                ? (Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3
                                        .backgroundBoxColor)
                                : (Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3.textColor),
                          ),
                    ),
                    if (isOutOfStock)
                      SizedBox(height: 3.h)
                    else
                      SizedBox(height: 6.h),
                    if (!isOutOfStock)
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 4.h,
                        children: [
                          Text(
                            "Color: ${product.color}",
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 13.sp,
                                      fontFamily: "Lato",
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.subtextColor
                                          : ColorConstantsdarkThemeT3.textColor,
                                    ),
                          ),
                          Text(
                            "Size: ${product.size}",
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: "Lato",
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.subtextColor
                                          : ColorConstantsdarkThemeT3.textColor,
                                    ),
                          ),
                        ],
                      ),
                    if (!isOutOfStock) SizedBox(height: 6.h),
                    Text(
                      discPrice,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: isOutOfStock ? 14.sp : 16.sp,
                            fontWeight: isOutOfStock
                                ? FontWeight.w600
                                : FontWeight.w900,
                            fontFamily: "Lato",
                            color: isOutOfStock
                                ? (Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                        .withOpacity(0.6)
                                    : ColorConstantsdarkThemeT3
                                        .backgroundBoxColor)
                                : (Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor),
                          ),
                    ),
                    if (!isOutOfStock)
                      SizedBox(
                        height: 5.h,
                      ),
                    if (!isOutOfStock) quantityWidget(product.priceID),
                    if (!isOutOfStock)
                      Padding(
                        padding: EdgeInsets.only(left: 55.w, top: 10.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (Get.isSnackbarOpen) Get.closeAllSnackbars();
                                final item = controller.getCartItems.firstWhere(
                                    (item) => item.priceId == product.priceID);
                                overlayLoading(editCart(
                                  productId: item.productId,
                                  context: context,
                                  priceId: product.priceID,
                                  onError: (msg) => overlaySnackBar(
                                      message: msg, error: true),
                                ));
                              },
                              child: Text(
                                "Edit",
                                style: TextStyle(
                                  fontSize: 16.r,
                                  fontFamily: "Lato",
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.deleteIconColor
                                      : ColorConstantsdarkThemeT3
                                          .deleteIconColor,
                                ),
                              ),
                            ),
                            SizedBox(width: 14.w),
                            GestureDetector(
                              onTap: () => showNewDeleteProduct(
                                  context, product.priceID),
                              child: Text(
                                "Delete",
                                style: TextStyle(
                                  fontSize: 14.r,
                                  fontFamily: "Lato",
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.deleteIconColor
                                      : ColorConstantsdarkThemeT3
                                          .deleteIconColor,
                                ),
                              ),
                            ),
                            SizedBox(width: 20.w),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
