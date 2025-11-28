import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/templates/modern/pages/cart/cart_page.dart';
import 'package:new_big_boss/templates/modern/pages/product_details/product_details_page.dart';
import 'package:new_big_boss/templates/modern/widgets/miniwidgets.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';

class ProductWidget extends GetView<CartController> {
  final ProductPreviewModel product;
  const ProductWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final bool outOfStock = product.stock == 0 ? true : false;
    final bool hasBrand = product.brand.isNotEmpty;
    final finalPrice = product.discountValue > 0
        ? getDiscountAmt(
            actualAmount: product.price,
            discountType: product.discountType,
            discountValue: product.discountValue)
        : product.price;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => ProductDetailsPage(proPreview: product))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: 150.w,
          height: 290.h,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Stack
              Stack(
                children: [
                  outOfStock
                      ? Stack(
                          children: [
                            CachedNetworkImage(
                              imageUrl: product.imageName,
                              height: 130.h,
                              width: 170.w,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                            Positioned(
                              bottom: 10,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 25.h,
                                color: const Color.fromRGBO(255, 237, 237, 1),
                                child: Center(
                                  child: Text(
                                    'Out of stock',
                                    style: TextStyle(
                                        color: Colors.red, fontSize: 14.sp),
                                  ),
                                ),
                              ),
                            )
                          ],
                        )
                      : CachedNetworkImage(
                          imageUrl: product.imageName,
                          height: 130.h,
                          width: 170.w,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                  // Only show tags when NOT out of stock
                  if (!outOfStock && product.isNew)
                    Positioned(
                      child: Transform.rotate(
                        angle: -45 * (math.pi / 180),
                        child: Transform.translate(
                          offset: const Offset(-46, -20),
                          child: Container(
                            width: 200.w,
                            decoration: BoxDecoration(
                              color: ColorConstantsTheme.primaryColor,
                              boxShadow: ColorConstantsTheme.lightBlackShadow,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text(
                              "NEW ARRIVAL",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 10.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (!outOfStock &&
                      product.discountValue > 0 &&
                      !product.isNew)
                    Positioned(
                      child: Transform.rotate(
                        angle: -45 * (math.pi / 180),
                        child: Transform.translate(
                          offset: const Offset(-46, -34),
                          child: Container(
                            width: 200.w,
                            decoration: BoxDecoration(
                              color: ColorConstantsTheme.redExrtraDark,
                              boxShadow: ColorConstantsTheme.lightBlackShadow,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text(
                              "SALE",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              Container(
                color: ColorConstantsTheme.primaryColor.withOpacity(0.1),
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                height: 92.h,
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Brand section
                    if (hasBrand) ...[
                      Semantics(
                        enabled: true,
                        identifier: "txt_${product.brand}",
                        child: Padding(
                          padding: EdgeInsets.only(top: 4.h),
                          child: Text(
                            product.brand,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ColorConstantsTheme.subtextColor,
                              fontWeight: FontWeight.w400,
                              fontSize: 10.sp,
                            ),
                          ),
                        ),
                      ),
                    ],

                    // Product name - takes available space
                    Expanded(
                      child: Semantics(
                        enabled: true,
                        identifier: "txt_${product.productName}",
                        child: Text(
                          product.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),

                    
                    if (product.discountValue > 0 && !outOfStock)
                      Semantics(
                        enabled: true,
                        identifier: "txt_${product.price}",
                        child: Text(
                          getIndRupee(product.price),
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            color: ColorConstantsTheme.subtextColor,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: ColorConstantsTheme.subtextColor,
                            fontSize: 10.5.sp,
                          ),
                        ),
                      ),

                    // Final price section

                 
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            Semantics(
                              identifier: "txt_${getIndRupee(finalPrice)}",
                              enabled: true,
                              child: Text(
                                getIndRupee(finalPrice),
                                style: TextStyle(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsTheme.textColor
                                      : ColorConstantsdarkTheme.textColor,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 6.h),
                  ],
                ),
              ),
              // Add to Cart Button
              Semantics(
                enabled: true,
                focusable: true,
                button: true,
                identifier: "btn_add_to_cart",
                child: GestureDetector(
                  onTap: () => overlayLoading(controller.addToCart(
                    productId: product.productID,
                    isBuyNow: false,
                    onError: (msg) =>
                        overlaySnackBar(message: msg, error: true),
                    itemSuccessFn: (msg) => overlaySnackBar(message: msg),
                    buyNowSucessFn: () => Get.to(() => const CartPage()),
                  )),
                  child: Container(
                    height: 35.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.primaryColor
                          : ColorConstantsdarkTheme.primaryColor,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(15),
                        bottomRight: Radius.circular(15),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "Add to Cart",
                        style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? Colors.white
                                  : Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
