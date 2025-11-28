/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The ProductWidget displays a product's image, brand, name, price, and discount details.
///  It has a tap gesture that navigates to the product details page.

/// Modifications:
///
///

import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/cart/cart_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
// import 'package:new_big_boss/templates/base/widgets/mini_widgets.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/num_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../utils/mini_func.dart';
import '../../../../../models/product_preview_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../cart/cart_page.dart';
import '../../product_details/product_details_page.dart';

class ProductWidget extends GetView<CartController> {
  final ProductPreviewModel product;
  const ProductWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    bool outofstock = product.stock != 0;
    final finalPrice = !outofstock
        ? product.price
        : (product.discountValue > 0
            ? getDiscountAmt(
                actualAmount: product.price,
                discountType: product.discountType,
                discountValue: product.discountValue)
            : product.price);
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => ProductDetailsPage(proPreview: product))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.r),
        child: Container(
          width: 157.r,
          // margin: EdgeInsets.all( 10.r),
          decoration: BoxDecoration(
            gradient: ColorConstants.whiteGradient,
            boxShadow: ColorConstants.boxShadow,
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: product.imageName,
                    height: 155.r, //{kuusma added 153 to 155}
                    width: double.maxFinite,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    color: outofstock ? null : Colors.grey.shade200,
                    colorBlendMode: !outofstock ? BlendMode.saturation : null,
                  ),
                  if (product.isNew && outofstock)
                    Positioned(
                        child: Transform.rotate(
                            angle: -45 * (math.pi / 180),
                            child: Transform.translate(
                              offset: Offset(-46.r, -20.r),
                              child: Container(
                                width: 200.r,
                                decoration: BoxDecoration(
                                    color: ColorConstants.primaryTextColor,
                                    boxShadow: ColorConstants.lightBlackShadow),
                                padding: EdgeInsets.symmetric(vertical: 3.r),
                                child: Text(
                                  "NEW ARRIVAL",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      // color: Colors.white,{kusuma}
                                      color: ColorConstants.boxColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.r),
                                ),
                              ),
                            ))),
                  if (product.discountValue > 0 && !product.isNew)
                    Positioned(
                        child: Transform.rotate(
                            angle: -45 * (math.pi / 180),
                            child: Transform.translate(
                              offset: Offset(-46.r, -34.r),
                              child: Visibility(
                                visible: outofstock,
                                child: Container(
                                  width: 200.r,
                                  decoration: BoxDecoration(
                                      color: ColorConstants.redExrtraDark,
                                      boxShadow:
                                          ColorConstants.lightBlackShadow),
                                  padding: EdgeInsets.symmetric(vertical: 3.r),
                                  child: Text(
                                    "SALE",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        // color: Colors.white,
                                        color: ColorConstants.boxColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12.r),
                                  ),
                                ),
                              ),
                            )))
                ],
              ),
              Container(
                width: double.maxFinite,
                height: 158.r,
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color:
                      !outofstock ? Colors.grey[200] : ColorConstants.boxColor,
                  // Colors.white,
                  borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12)),
                  // gradient:
                  //     const LinearGradient(colors: [Colors.white70, Colors.white]),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      enabled: true,
                      identifier: "txt_${product.brand}",
                      child: Text(product.brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: ColorConstants.textNeutral
                                      .withOpacity(0.7),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10.r)),
                    ),
                    Padding(
                        padding: EdgeInsets.symmetric(vertical: 5.r),
                        child: Semantics(
                          enabled: true,
                          identifier: "txt_${product.productName}",
                          child: Text(product.productName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: ColorConstants.textNeutral,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14.r)),
                        )),
                    Semantics(
                      identifier: "txt_${getIndRupee(finalPrice)}",
                      enabled: true,
                      child: Text(getIndRupee(finalPrice),
                          style: TextStyle(
                              color: ColorConstants.textNeutral,
                              fontSize: 16.r,
                              fontWeight: FontWeight.bold)),
                    ),
                    if (product.discountValue > 0 && outofstock)
                      SingleChildScrollView(
                        padding: EdgeInsets.only(top: 4.r),
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          Semantics(
                            enabled: true,
                            identifier: "txt_${product.price}",
                            child: Text(getIndRupee(product.price),
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: ColorConstants.textNeutral
                                        .withOpacity(0.7),
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: ColorConstants.textNeutral
                                        .withOpacity(0.7),
                                    fontSize: 11.r)),
                          ),
                          if (product.discountValue > 0) SizedBox(width: 7.r),
                          if (product.discountType ==
                              NumConstants.disAmountType)
                            Text(
                                "${getIndRupee(product.price - finalPrice)} OFF",
                                style: TextStyle(
                                    color: ColorConstants.primaryTextColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          if (product.discountType ==
                              NumConstants.disPercentType)
                            Text(
                                "${formatExactDouble(product.discountValue)}% OFF",
                                style: TextStyle(
                                    color: ColorConstants.primaryTextColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    const Spacer(),
                    Semantics(
                      enabled: true,
                      focusable: true,
                      button: true,
                      identifier: "btn_add_to_cart",
                      child: GestureDetector(
                        onTap: () {
                          if (outofstock) {
                            overlayLoading(controller.addToCart(
                                productId: product.productID,
                                isBuyNow: false,
                                onError: (msg) =>
                                    overlaySnackBar(message: msg, error: true),
                                itemSuccessFn: (msg) =>
                                    overlaySnackBar(message: msg),
                                buyNowSucessFn: () =>
                                    Get.to(() => const CartPage())));
                          }
                        },
                        child: Container(
                          height: 30.r,
                          padding: EdgeInsets.all(4.r),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: outofstock
                                      ? ColorConstants.primaryTextColor
                                      : ColorConstants.redDark,
                                  width: 1.r)),
                          child: Center(
                              child: Text(
                                  outofstock ? "Add to Cart" : "Out of Stock",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: outofstock
                                            ? ColorConstants.primaryTextColor
                                            : ColorConstants.redDark,
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14.r,
                                      ))),
                        ),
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
