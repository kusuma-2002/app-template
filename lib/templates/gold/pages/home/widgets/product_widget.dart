import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/cart_controller.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/num_constants.dart';
import '../../../../../models/product_preview_model.dart';
import '../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../cart/cart_page.dart';
import '../../product_details/product_details_page.dart';

// Fixed standard heights
double shortDetailsHeight = 95.0.h;
double tallDetailsHeight = 120.0.h;

// Add this StatefulWidget wrapper for ProductWidget to manage local state
class ProductWidget extends StatefulWidget {
  final ProductPreviewModel product;
  final double? fixedDetailsHeight;
  final Function(ProductPreviewModel)? onAddToCart;
  final Function(ProductPreviewModel)? onRemoveFromCart;
  final bool isInCart;
  final bool isOutOfStock;

  const ProductWidget({
    Key? key,
    required this.product,
    this.fixedDetailsHeight,
    this.onAddToCart,
    this.onRemoveFromCart,
    this.isInCart = false,
    this.isOutOfStock = false,
  }) : super(key: key);

  @override
  State<ProductWidget> createState() => _ProductWidgetState();
}

class _ProductWidgetState extends State<ProductWidget> {
  late bool _isInCart;

  @override
  void initState() {
    super.initState();
    _isInCart = widget.isInCart;
  }

  @override
  void didUpdateWidget(ProductWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isInCart != widget.isInCart) {
      _isInCart = widget.isInCart;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool outOfStock = widget.product.stock == 0 || widget.isOutOfStock;
    final double imageHeight = 140.h;
    final double overlapHeight = 14.h;
    final double detailsHeight =
        widget.fixedDetailsHeight ?? _getDetailsHeight(widget.product);
    final double totalHeight = imageHeight + detailsHeight - overlapHeight;

    return GestureDetector(
      onTap: () {
        Future.delayed(Duration.zero, () {
          Get.to(
            () => ProductDetailsPage(proPreview: widget.product),
            preventDuplicates: false,
          );
        });
      },
      child: Container(
        decoration: BoxDecoration(
          // gradient: const LinearGradient(
          //   begin: Alignment.centerRight,
          //   end: Alignment.centerLeft,
          //   colors: [Color(0xFFFAD75B), Color(0xFF7D6824)],
          //   stops: [0.2224, 0.9977],
          // ),
          borderRadius: BorderRadius.circular(23.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: Container(
            height: totalHeight,
            decoration: BoxDecoration(
              // color: Colors.white,
              borderRadius: BorderRadius.circular(23.r),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Image Section
                Container(
                  height: imageHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24.r),
                      topRight: Radius.circular(24.r),
                    ),
                    color: Colors.white,
                  ),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(24.r),
                          topRight: Radius.circular(24.r),
                        ),
                        child: ColorFiltered(
                          colorFilter: outOfStock
                              ? ColorFilter.mode(Colors.grey.withOpacity(0.9),
                                  BlendMode.saturation)
                              : const ColorFilter.mode(
                                  Colors.transparent, BlendMode.dst),
                          child: CachedNetworkImage(
                            imageUrl: widget.product.imageName,
                            height: imageHeight,
                            width: double.infinity,
                            alignment: Alignment.topCenter,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>  Center(
                              child: customLoading(),
                            ),
                            errorWidget: (context, url, error) => Icon(
                              Icons.image_not_supported,
                              color: Colors.grey.shade400,
                              size: 32.r,
                            ),
                          ),
                        ),
                      ),

                      // Out of Stock Overlay
                      if (outOfStock)
                        Positioned(
                          bottom: 30.h,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 35.h,
                            color: const Color.fromRGBO(0, 0, 0, 0.5),
                            child: Center(
                              child: Text(
                                'Out of stock',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                      // NEW ARRIVAL Badge
                      if (!outOfStock && widget.product.isNew)
                        Positioned(
                          child: Transform.rotate(
                            angle: -45 * (3.1416 / 180),
                            child: Transform.translate(
                              offset: Offset(-46.r, -20.r),
                              child: Container(
                                width: 170,
                                decoration: BoxDecoration(
                                  color:
                                      ColorConstantsThemeT4.primaryColorBottom,
                                  boxShadow: ColorConstants.lightBlackShadow,
                                ),
                                padding: EdgeInsets.symmetric(vertical: 3.r),
                                child: Text(
                                  "NEW ARRIVAL",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10.r,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      // SALE Badge
                      if (!outOfStock &&
                          widget.product.discountValue > 0 &&
                          !widget.product.isNew)
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Transform.rotate(
                            angle: -45 * (3.1416 / 180),
                            child: Transform.translate(
                              offset: const Offset(-25, -8),
                              child: Container(
                                width: 90.w,
                                decoration: BoxDecoration(
                                  color: Colors.red[700],
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      spreadRadius: 1,
                                      blurRadius: 3,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  "SALE",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Add to Cart Button
                      if (!outOfStock)
                        Positioned(
                          bottom: 22.r,
                          right: 12.r,
                          child: _AddToCartButton(
                            isInCart: _isInCart,
                            onAddToCart: () {
                              final CartController? cartController =
                                  Get.isRegistered<CartController>()
                                      ? Get.find<CartController>()
                                      : null;

                              if (cartController != null) {
                                overlayLoading(
                                  cartController.addToCart(
                                    productId: widget.product.productID,
                                    isBuyNow: false,
                                    onError: (msg) => overlaySnackBar(
                                        message: msg, error: true),
                                    itemSuccessFn: (msg) {
                                      overlaySnackBar(message: msg);
                                      // Update local state immediately
                                      setState(() {
                                        _isInCart = true;
                                      });
                                      // Call parent callback
                                      widget.onAddToCart?.call(widget.product);
                                    },
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ),

                // Details Section
                Positioned(
                  top: imageHeight - overlapHeight,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: DetailsSection(
                    product: widget.product,
                    fixedHeight: detailsHeight,
                    overlapHeight: overlapHeight,
                    isOutOfStock: outOfStock,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double _getDetailsHeight(ProductPreviewModel product) {
    final bool hasDiscount = product.discountValue > 0;
    final bool hasAmount = product.price > 0;
    final bool hasDiscountAndAmount = hasDiscount && hasAmount;
    final bool isLongName = product.productName.length > 30;

    return (hasDiscountAndAmount || isLongName)
        ? tallDetailsHeight
        : shortDetailsHeight;
  }
}

// Reusable Add to Cart Button
class _AddToCartButton extends StatelessWidget {
  final bool isInCart;
  final VoidCallback onAddToCart;

  const _AddToCartButton({required this.isInCart, required this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAddToCart,
      child: Stack(
        children: [
          Container(
            width: 37.r,
            height: 37.r,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isInCart
                    ? [const Color(0xFF2E7D32), const Color(0xFF4CAF50)]
                    :Theme.of(context).brightness==Brightness.light? [ ColorConstantsThemeT4.outlinePrimary,ColorConstantsThemeT4.outlineSecondary ]:[ ColorConstantsdarkThemeT4.outlinePrimary,ColorConstantsdarkThemeT4.outlineSecondary ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(18.5.r),
            ),
          ),
          Positioned(
            top: 0.5.r,
            left: 0.5.r,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isInCart
                      ? [const Color(0xFF66BB6A), const Color(0xFF2E7D32)]
                      : 
                      Theme.of(context).brightness==Brightness.light? [ ColorConstantsThemeT4.primaryColor,ColorConstantsThemeT4.secondary ]:[ ColorConstantsdarkThemeT4.primaryColor,ColorConstantsdarkThemeT4.secondary ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(18.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  "lib/assets/images/gold/shopping_bag.png",
                  color: isInCart ? Colors.white : null,
                  width: 18.r,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// DetailsSection (Stateless now)
class DetailsSection extends StatelessWidget {
  final ProductPreviewModel product;
  final double? fixedHeight;
  final double overlapHeight;
  final bool isOutOfStock;

  const DetailsSection({
    Key? key,
    required this.product,
    this.fixedHeight,
    this.overlapHeight = 10,
    this.isOutOfStock = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final finalPrice = product.discountValue > 0
        ? getDiscountAmt(
            actualAmount: product.price,
            discountType: product.discountType,
            discountValue: product.discountValue)
        : product.price;

    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bool hasDiscount = product.discountValue > 0;
    final bool hasAmount = product.price > 0;
    final bool hasDiscountAndAmount = hasDiscount && hasAmount;
    final bool isLongName = product.productName.length > 30;

    final double height = fixedHeight ??
        (hasDiscountAndAmount || isLongName
            ? tallDetailsHeight
            : shortDetailsHeight);

    final double topPadding =
        hasDiscountAndAmount ? (12.r + overlapHeight) : (8.r + overlapHeight);
    final double bottomPadding = hasDiscountAndAmount ? 12.r : 8.r;

    return Container(
      height: height,
      width: double.maxFinite,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
        gradient: isOutOfStock
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.grey.shade200, Colors.grey.shade300],
              )
            : isDarkMode
                ? ColorConstantsdarkThemeT4.primaryBox
                    
                
                :  LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ColorConstantsThemeT4.primaryColor, ColorConstantsThemeT4.secondary],
                  ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 12.r,
          right: 12.r,
          top: topPadding,
          bottom: bottomPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Pricing
            if (hasAmount)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // if (hasDiscountAndAmount)
                    //   Row(
                    //     children: [
                    //       Text(
                    //         getIndRupee(product.price),
                    //         style: TextStyle(
                    //           fontWeight: FontWeight.w500,
                    //           color: isOutOfStock
                    //               ? Colors.grey.shade500
                    //               : isDarkMode
                    //                   ? Colors.black
                    //                   : Colors.grey.shade600,
                    //           decoration: TextDecoration.lineThrough,
                    //           fontSize: 11.sp,
                    //         ),
                    //       ),
                    //       SizedBox(width: 6.w),
                    //     ],
                    //   ),

                    Text(
                      getIndRupee(finalPrice),
                      style: TextStyle(
                        color:
                            isOutOfStock ? Colors.grey.shade600 :Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.primaryTextColor:ColorConstantsdarkThemeT4.primaryTextColor,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    if (hasDiscountAndAmount)
                      Text(
                        "${product.discountValue}% OFF",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 11.sp,
                        ),
                      ),
                    if (hasDiscountAndAmount)
                      Row(
                        children: [
                          Text(
                            getIndRupee(product.price),
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: isOutOfStock
                                  ? Colors.grey.shade500
                                  : isDarkMode
                                      ? Colors.black
                                      : Colors.grey.shade600,
                              decoration: TextDecoration.lineThrough,
                              fontSize: 11.sp,
                            ),
                          ),
                          SizedBox(width: 6.w),
                        ],
                      ),
                  ],
                ),
              ),
            // SizedBox(height: hasAmount ? 4.h : 2.h),

            // Product Name
            Text(
              product.productName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isOutOfStock ? Colors.grey.shade600 : Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.primaryTextColor:ColorConstantsdarkThemeT4.primaryTextColor,
                fontWeight: FontWeight.w500,
                fontSize: 12.sp,
                height: 1.3,
              ),
            ),

            SizedBox(height: 3.h), // consistent bottom space
          ],
        ),
      ),
    );
  }
}

// === ProductRow (Row-wise Consistency) ===
class ProductRow extends StatelessWidget {
  final List<ProductPreviewModel> products;
  final Function(ProductPreviewModel)? onAddToCart;
  final Function(ProductPreviewModel)? onRemoveFromCart;
  final Set<String> cartProductIds;

  const ProductRow({
    required this.products,
    this.onAddToCart,
    this.onRemoveFromCart,
    this.cartProductIds = const {},
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final rows = <Widget>[];
    for (int i = 0; i < products.length; i += 2) {
      final end = i + 2 <= products.length ? i + 2 : products.length;
      final pair = products.sublist(i, end);

      final heights = pair.map(_getRequiredHeight).toList();
      final maxHeight =
          heights.isNotEmpty ? heights.reduce(math.max) : shortDetailsHeight;

      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: 6.w),
                  child: ProductWidget(
                    product: pair[0],
                    fixedDetailsHeight: maxHeight,
                    onAddToCart: onAddToCart,
                    onRemoveFromCart: onRemoveFromCart,
                    isInCart:
                        cartProductIds.contains(pair[0].productID.toString()),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 6.w),
                  child: pair.length > 1
                      ? ProductWidget(
                          product: pair[1],
                          fixedDetailsHeight: maxHeight,
                          onAddToCart: onAddToCart,
                          onRemoveFromCart: onRemoveFromCart,
                          isInCart: cartProductIds
                              .contains(pair[1].productID.toString()),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Column(children: rows),
    );
  }

  double _getRequiredHeight(ProductPreviewModel p) {
    final bool hasDiscount = p.discountValue > 0;
    final bool hasAmount = p.price > 0;
    final bool hasDiscountAndAmount = hasDiscount && hasAmount;
    final bool isLongName = p.productName.length > 30;
    return (hasDiscountAndAmount || isLongName)
        ? tallDetailsHeight
        : shortDetailsHeight;
  }
}

// === ProductRowAlternative ===
class ProductRowAlternative extends StatelessWidget {
  final List<ProductPreviewModel> products;
  final Function(ProductPreviewModel)? onAddToCart;
  final Function(ProductPreviewModel)? onRemoveFromCart;
  final Set<String> cartProductIds;

  const ProductRowAlternative({
    required this.products,
    this.onAddToCart,
    this.onRemoveFromCart,
    this.cartProductIds = const {},
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final rows = <Widget>[];
    for (int i = 0; i < products.length; i += 2) {
      final end = i + 2 <= products.length ? i + 2 : products.length;
      final pair = products.sublist(i, end);

      final heights = pair.map(_getRequiredHeight).toList();
      final maxHeight =
          heights.isNotEmpty ? heights.reduce(math.max) : shortDetailsHeight;

      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: 2.h),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: 6.w),
                  child: ProductWidget(
                    product: pair[0],
                    fixedDetailsHeight: maxHeight,
                    onAddToCart: onAddToCart,
                    onRemoveFromCart: onRemoveFromCart,
                    isInCart:
                        cartProductIds.contains(pair[0].productID.toString()),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 6.w),
                  child: pair.length > 1
                      ? ProductWidget(
                          product: pair[1],
                          fixedDetailsHeight: maxHeight,
                          onAddToCart: onAddToCart,
                          onRemoveFromCart: onRemoveFromCart,
                          isInCart: cartProductIds
                              .contains(pair[1].productID.toString()),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Column(children: rows),
    );
  }

  double _getRequiredHeight(ProductPreviewModel p) {
    final bool hasDiscount = p.discountValue > 0;
    final bool hasAmount = p.price > 0;
    final bool hasDiscountAndAmount = hasDiscount && hasAmount;
    final bool isLongName = p.productName.length > 30;
    return (hasDiscountAndAmount || isLongName)
        ? tallDetailsHeight
        : shortDetailsHeight;
  }
}

// Optional: Add to num_constants.dart
/*
class NumConstants {
  static double shortDetailsHeight = 95.0;
  static double tallDetailsHeight = 120.0;
}
*/
