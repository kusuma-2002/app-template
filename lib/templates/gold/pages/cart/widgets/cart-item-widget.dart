import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/cart_product_model.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_model.dart';
import '../../../../../models/product_preview_model.dart';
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
    final isLight = Theme.of(context).brightness == Brightness.light;
    final ProductController productController = Get.find();

    final discPrice = getIndRupee(getDiscountAmt(
        discountType: product.discountType,
        discountValue: product.discount,
        actualAmount: product.price));
    final bool isOutOfStock = controller.getCartItems
                .firstWhere((item) => item.priceId == product.priceID)
                .stock ==
            0 ||
        product.stock == 0;

    Widget quantityWidget(int priceID) {
      return Container(
        width: 120.w,
        height: 30.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          gradient:  LinearGradient(
            begin: Alignment(-0.999, -0.017),
            end: Alignment(0.999, 0.017),
            stops: [0.2224, 0.9977],
            colors: Theme.of(context).brightness==Brightness.light? [
              ColorConstantsThemeT4.outlinePrimary,
              ColorConstantsThemeT4.outlineSecondary,
            ]:[
              ColorConstantsdarkThemeT4.outlinePrimary,
              ColorConstantsdarkThemeT4.outlineSecondary,
            ],
          ),
        ),
        child: Container(
          margin: EdgeInsets.all(0.5),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT4.backgroundColor
                : ColorConstantsdarkThemeT4.backgroundColor,
            borderRadius: BorderRadius.circular(19.5.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.changeCartItem(
                    priceId: priceID,
                    isAdd: false,
                    showPopup: false,
                    onError: (msg) =>
                        overlaySnackBar(message: msg, error: true),
                    onSuccess: (msg) => overlaySnackBar(message: msg),
                  ),
                  child: Center(
                    child: Icon(
                      CupertinoIcons.minus,
                      size: 18.r,
                      color: Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.border: ColorConstantsdarkThemeT4.border,
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 25.h,
                color: const Color(0xFFD8D2D2),
              ),
              Expanded(
                child: Obx(() {
                  final cartItem = controller.getCartItems.firstWhereOrNull(
                      (item) => item.priceId == product.priceID);

                  // DEBUG: Print values
                  print("🔍 DEBUG Cart Item for priceID $priceID:");
                  print("🔍 Cart item found: ${cartItem != null}");
                  print("🔍 Cart item stock: ${cartItem?.stock}");
                  print("🔍 Product stock: ${product.stock}");

                  final qty = cartItem?.stock ?? 0;
                  return Center(
                    child: Text(
                      qty.toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT4.textPrimary
                            : ColorConstantsdarkThemeT4.textPrimary,
                      ),
                    ),
                  );
                }),
              ),
              Container(
                width: 1,
                height: 25.h,
                color: const Color(0xFFD8D2D2),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.changeCartItem(
                    priceId: priceID,
                    isAdd: true,
                    showPopup: false,
                    onError: (msg) =>
                        overlaySnackBar(message: msg, error: true),
                    onSuccess: (msg) => overlaySnackBar(message: msg ,error: true),
                  ),
                  child: Center(
                    child: Icon(
                      CupertinoIcons.add,
                      size: 18.r,
                      color: Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.border: ColorConstantsdarkThemeT4.border,
                    ),
                  ),
                ),
              ),
            ],
          ),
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

    return Obx(() {
      final cartItem = controller.getCartItems
          .firstWhereOrNull((item) => item.priceId == product.priceID);

      // Check both cart item stock AND original product stock

      print("🔍 ==========================================");

      return GestureDetector(
        onTap: isOutOfStock ? null : () => overlayLoading(navigateProDetails()),
        child: isOutOfStock
            ? Container(
                margin: EdgeInsets.symmetric(vertical: 2.h),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF0F0),
                  border: Border.all(
                    color: const Color(0xFFFFE0E0),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 53.w,
                      height: 53.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        image: DecorationImage(
                          fit: BoxFit.cover,
                          image: CachedNetworkImageProvider(
                            product.imageName,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Out of stock",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFE53935),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  showNewDeleteProduct(product);
                                },
                                child: Icon(
                                  Icons.close,
                                  size: 20.sp,
                                  color: const Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            product.productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF333333),
                              height: 1.3,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              Text(
                                "Color: ${product.color}",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF666666),
                                ),
                              ),
                              SizedBox(width: 16.w),
                              Text(
                                "Size: ${product.size}",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: isLight
                      ? const Color.fromRGBO(115, 115, 115, 0.05)
                      : null,
                  gradient: isLight
                      ? null
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.fromRGBO(255, 231, 104, 0.2),
                            Color.fromRGBO(144, 135, 85, 0.2),
                          ],
                        ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 102.w,
                          height: 102.h,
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    discPrice,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: "Montserrat",
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsThemeT4
                                                  .textPrimary
                                              : ColorConstantsdarkTheme
                                                  .subtextColor,
                                        ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      showNewDeleteProduct(product);
                                    },
                                    child: Icon(
                                      Icons.close,
                                      size: 20.sp,
                                      color: const Color(0xFF666666),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                product.productName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT4.textPrimary
                                          : ColorConstantsdarkThemeT4
                                              .textPrimary,
                                    ),
                              ),
                              SizedBox(height: 4.h),
                              Row(
                                children: [
                                  Text(
                                    "Color: ${product.color}",
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF666666),
                                    ),
                                  ),
                                  SizedBox(width: 16.w),
                                  Text(
                                    "Size: ${product.size}",
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF666666),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              quantityWidget(product.priceID),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                  ],
                ),
              ),
      );
    });
  }
}
