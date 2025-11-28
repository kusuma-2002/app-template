import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/num_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../cart/cart_page.dart';
import '../../product_details/product_details_page.dart';

class ProductWidget extends GetView<CartController> {
  final ProductPreviewModel product;

  const ProductWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final hasDiscount = product.discountValue > 0;
    final bool outofstock = product.stock == 0;
    final finalPrice = hasDiscount
        ? getDiscountAmt(
            actualAmount: product.price,
            discountType: product.discountType,
            discountValue: product.discountValue,
          )
        : product.price;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ProductDetailsPage(proPreview: product),
        ),
      ),
      child: Stack(
        fit: StackFit.loose,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.all(10.r),
              height: 130.r,
              decoration: BoxDecoration(
                color: isLight
                    ? ColorConstantsThemeT3.backgroundBoxColor
                    : const Color(0xFF000000),
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: isLight
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          offset: const Offset(2, 4),
                          blurRadius: 1.r,
                          spreadRadius: 1.0.r,
                        ),
                      ]
                    : [],
                border: Border(
                  right: BorderSide(
                    color: isLight
                        ? ColorConstantsThemeT3.textColor.withOpacity(0.2)
                        : ColorConstantsdarkThemeT3.backgroundBoxColor
                            .withOpacity(0.4),
                    width: 0.8.r,
                  ),
                  bottom: BorderSide(
                    color: isLight
                        ? ColorConstantsThemeT3.textColor.withOpacity(0.2)
                        : ColorConstantsdarkThemeT3.backgroundBoxColor
                            .withOpacity(0.4),
                    width: 0.8.r,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: CachedNetworkImage(
                          imageUrl: product.imageName,
                          height: 100.h,
                          width: 100.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (!outofstock && product.isNew)
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Transform.rotate(
                            angle: -45 * (math.pi / 180),
                            child: Transform.translate(
                              offset: Offset(-30.r, -20.r),
                              child: Visibility(
                                visible: !outofstock,
                                child: Container(
                                  width: 120.w,
                                  decoration: BoxDecoration(
                                    color: ColorConstantsThemeT3.primaryColor,
                                    boxShadow:
                                        ColorConstantsThemeT3.lightBlackShadow,
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 3.r),
                                  child: Text(
                                    "NEW",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.r,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (!outofstock &&
                          product.discountValue > 0 &&
                          !product.isNew)
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Transform.rotate(
                            angle: -45 * (math.pi / 180),
                            child: Transform.translate(
                              offset: Offset(-30.r, -30.r),
                              child: Visibility(
                                visible: !outofstock,
                                child: Container(
                                  width: 120.w,
                                  decoration: BoxDecoration(
                                    color: ColorConstantsThemeT3.redExrtraDark,
                                    boxShadow:
                                        ColorConstantsThemeT3.lightBlackShadow,
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    "SALE",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.r,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(2.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: "Lato",
                              color: isLight
                                  ? ColorConstantsThemeT3.subtextColor
                                  : ColorConstantsdarkThemeT3.textColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 14.sp,
                            ),
                          ),
                          const Spacer(),

                          /// ✅ Updated price + discount layout
                          Padding(
                            padding: EdgeInsets.only(
                                right: 36.w), // space for add-to-cart button
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                               
                                Text(
                                  getIndRupee(finalPrice),
                                  style: TextStyle(
                                    fontFamily: "Lato",
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: isLight
                                        ? ColorConstantsThemeT3.subtextColor
                                        : ColorConstantsdarkThemeT3.textColor,
                                  ),
                                ),
                                if (hasDiscount) ...[
                                  SizedBox(height: 2.h),
                                  Row(
                                    children: [
                                      Text(
                                        getIndRupee(product.price),
                                        style: TextStyle(
                                          fontFamily: "Lato",
                                          fontSize: 12.sp,
                                          decoration:
                                              TextDecoration.lineThrough,
                                          decorationColor: isLight
                                              ? ColorConstantsThemeT3
                                                  .subtextColor
                                              : ColorConstantsdarkThemeT3
                                                  .textColor,
                                          color: isLight
                                              ? ColorConstantsThemeT3
                                                  .subtextColor
                                              : ColorConstantsdarkThemeT3
                                                  .textColor,
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        product.discountType ==
                                                NumConstants.disPercentType
                                            ? "${formatExactDouble(product.discountValue)}% off"
                                            : "${getIndRupee(product.price - finalPrice)} off",
                                        style: TextStyle(
                                          fontFamily: "Lato",
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: isLight
                                              ? ColorConstantsThemeT3.textColor
                                              : ColorConstantsdarkThemeT3
                                                  .textColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// Add to Cart Button
          Positioned(
            bottom: 0.h,
            right: 0.w,
            child: GestureDetector(
              onTap: () {
                overlayLoading(controller.addToCart(
                  productId: product.productID,
                  isBuyNow: false,
                  onError: (msg) => overlaySnackBar(message: msg, error: true),
                  itemSuccessFn: (msg) => overlaySnackBar(message: msg),
                  buyNowSucessFn: () =>
                      Get.to(() => const CartPage(fromBottomNav: false)),
                ));
              },
              child: Container(
                height: 32.h,
                width: 32.w,
                decoration: BoxDecoration(
                  color: isLight
                      ? ColorConstantsThemeT3.primaryColor
                      : ColorConstantsdarkThemeT3.primaryColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8.r),
                    bottomRight: Radius.circular(8.r),
                  ),
                ),
                child: Icon(
                  Icons.add,
                  color: isLight
                      ? ColorConstantsThemeT3.backgroundBoxColor
                      : ColorConstantsdarkThemeT3.backgroundBoxColor,
                  size: 22.r,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
