import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/num_constants.dart';
import '../../../../../models/product_preview_model.dart';
import '../../../../../utils/mini_func.dart';
import '../../product_details/product_details_page.dart';

class ProductWidget extends StatelessWidget {
  final ProductPreviewModel product;
  final GlobalKey<_DetailsSectionState>? detailsKey;
  final double? fixedDetailsHeight;

  const ProductWidget({
    Key? key,
    required this.product,
    this.detailsKey,
    this.fixedDetailsHeight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double width = 156.r;
    final double imageHeight = 251.r * 0.6;
    final bool outOfStock = product.stock == 0;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => ProductDetailsPage(proPreview: product))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          width: width,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with overlays
              Stack(
                children: [
                  // SizedBox(
                  //   height: imageHeight,
                  //   child: CachedNetworkImage(
                  //     imageUrl: product.imageName,
                  //     height: imageHeight,
                  //     width: double.infinity,
                  //     fit: BoxFit.cover,
                  //     alignment: Alignment.topCenter,
                  //   ),
                  // ),
                  outOfStock
                      ? Stack(
                          children: [
                            outOfStock
                                ? ColorFiltered(
                                    colorFilter: const ColorFilter.mode(
                                      Colors.grey,
                                      BlendMode.saturation,
                                    ),
                                    child: CachedNetworkImage(
                                      imageUrl: product.imageName,
                                      height: 130.h,
                                      width: 170.w,
                                      fit: BoxFit.cover,
                                      alignment: Alignment.topCenter,
                                    ),
                                  )
                                : CachedNetworkImage(
                                    imageUrl: product.imageName,
                                    height: 130.h,
                                    width: 170.w,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.topCenter,
                                  ),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 16.h,
                                color: ColorConstantsThemeT2.redDark,
                                child: Center(
                                  child: Text(
                                    'Out of stock',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 12.sp),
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

                  // New Arrival Tag
                  if (!outOfStock && product.isNew)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Transform.rotate(
                        angle: -45 * (math.pi / 180),
                        child: Transform.translate(
                          offset: const Offset(-35, -10),
                          child: Container(
                            width: 120.w,
                            decoration: BoxDecoration(
                              color: ColorConstantsThemeT2.primaryColor,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  spreadRadius: 1,
                                  blurRadius: 3,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              "NEW ARRIVAL",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 9.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Sale Tag (only show if not new and has discount)
                  if (!outOfStock &&
                      product.discountValue > 0 &&
                      !product.isNew)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: ClipRect(
                        clipBehavior: Clip.none,
                        child: Transform.rotate(
                          angle: -45 * (math.pi / 180),
                          child: Transform.translate(
                            offset: const Offset(-25, -15),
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
                              padding: const EdgeInsets.symmetric(vertical: 4),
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
                    ),
                ],
              ),

              DetailsSection(
                key: detailsKey,
                product: product,
                fixedHeight: fixedDetailsHeight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Simplified ProductRow that should show all products
class ProductRow extends StatefulWidget {
  final List<ProductPreviewModel> products;

  const ProductRow({required this.products, Key? key}) : super(key: key);

  @override
  State<ProductRow> createState() => _ProductRowState();
}

class _ProductRowState extends State<ProductRow> {
  late List<GlobalKey<_DetailsSectionState>> _detailKeys;
  Map<int, double> rowMaxHeights = {};

  @override
  void initState() {
    super.initState();
    _initializeKeys();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateRowHeights();
    });
  }

  @override
  void didUpdateWidget(ProductRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.products.length != widget.products.length) {
      _initializeKeys();
      rowMaxHeights.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _calculateRowHeights();
      });
    }
  }

  void _initializeKeys() {
    _detailKeys = List.generate(
      widget.products.length,
      (_) => GlobalKey<_DetailsSectionState>(),
    );
  }

  void _calculateRowHeights() {
    if (!mounted) return;

    Map<int, double> newRowHeights = {};
    final totalRows = (widget.products.length / 2).ceil();

    for (int rowIndex = 0; rowIndex < totalRows; rowIndex++) {
      double maxHeightForThisRow = 0;

      // First product in row
      int firstProductIndex = rowIndex * 2;
      if (firstProductIndex < _detailKeys.length) {
        final height1 =
            _detailKeys[firstProductIndex].currentState?.getHeight() ?? 0;
        maxHeightForThisRow = height1;
      }

      // Second product in row (if exists)
      int secondProductIndex = rowIndex * 2 + 1;
      if (secondProductIndex < _detailKeys.length &&
          secondProductIndex < widget.products.length) {
        final height2 =
            _detailKeys[secondProductIndex].currentState?.getHeight() ?? 0;
        if (height2 > maxHeightForThisRow) {
          maxHeightForThisRow = height2;
        }
      }

      newRowHeights[rowIndex] = maxHeightForThisRow;
    }

    if (mounted && !_mapEquals(rowMaxHeights, newRowHeights)) {
      setState(() {
        rowMaxHeights = newRowHeights;
      });
    }
  }

  bool _mapEquals(Map<int, double> map1, Map<int, double> map2) {
    if (map1.length != map2.length) return false;
    for (var key in map1.keys) {
      if (map1[key] != map2[key]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) {
      return const SizedBox.shrink();
    }

    // Debug: Print the number of products
    print('ProductRow: Building with ${widget.products.length} products');

    // Create rows - each row has 2 products (or 1 if odd number)
    List<Widget> rows = [];

    for (int i = 0; i < widget.products.length; i += 2) {
      final int rowIndex = i ~/ 2;
      final double maxHeightForThisRow = rowMaxHeights[rowIndex] ?? 0;

      // First product in the row
      final firstProduct = widget.products[i];
      final firstProductKey = i < _detailKeys.length ? _detailKeys[i] : null;

      // Second product in the row (if exists)
      ProductPreviewModel? secondProduct;
      GlobalKey<_DetailsSectionState>? secondProductKey;

      if (i + 1 < widget.products.length) {
        secondProduct = widget.products[i + 1];
        secondProductKey =
            (i + 1) < _detailKeys.length ? _detailKeys[i + 1] : null;
      }

      rows.add(
        Row(
          children: [
            // First product
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(8.r),
                child: ProductWidget(
                  product: firstProduct,
                  detailsKey: firstProductKey,
                  fixedDetailsHeight:
                      maxHeightForThisRow > 0 ? maxHeightForThisRow : null,
                ),
              ),
            ),

            // Second product or empty space
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(8.r),
                child: secondProduct != null
                    ? ProductWidget(
                        product: secondProduct,
                        detailsKey: secondProductKey,
                        fixedDetailsHeight: maxHeightForThisRow > 0
                            ? maxHeightForThisRow
                            : null,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.r),
      child: Column(children: rows),
    );
  }
}

// Alternative simpler version without height matching
class SimpleProductRow extends StatelessWidget {
  final List<ProductPreviewModel> products;

  const SimpleProductRow({required this.products, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    // Debug: Print the number of products
    print('SimpleProductRow: Building with ${products.length} products');

    List<Widget> rows = [];

    for (int i = 0; i < products.length; i += 2) {
      final firstProduct = products[i];
      final secondProduct = (i + 1 < products.length) ? products[i + 1] : null;

      rows.add(
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(8.r),
                child: ProductWidget(product: firstProduct),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(8.r),
                child: secondProduct != null
                    ? ProductWidget(product: secondProduct)
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.r),
      child: Column(children: rows),
    );
  }
}

class DetailsSection extends StatefulWidget {
  final ProductPreviewModel product;
  final double? fixedHeight;
  const DetailsSection({Key? key, required this.product, this.fixedHeight})
      : super(key: key);

  @override
  _DetailsSectionState createState() => _DetailsSectionState();
}

class _DetailsSectionState extends State<DetailsSection> {
  final GlobalKey _containerKey = GlobalKey();

  double getHeight() {
    final context = _containerKey.currentContext;
    if (context != null) {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null) {
        return box.size.height;
      }
    }
    return 0;
  }

  @override
  // Widget build(BuildContext context) {

  //   final product = widget.product;
  //   final bool outOfStock = product.stock == 0;
  //   final finalPrice = product.discountValue > 0
  //       ? getDiscountAmt(
  //           actualAmount: product.price,
  //           discountType: product.discountType,
  //           discountValue: product.discountValue)
  //       : product.price;

  //   return Container(
  //     key: _containerKey,
  //     height: widget.fixedHeight,
  //     width: double.maxFinite,
  //     decoration: BoxDecoration(
  //       borderRadius: const BorderRadius.only(
  //         bottomLeft: Radius.circular(8),
  //         bottomRight: Radius.circular(8),
  //       ),
  //       color: Theme.of(context).brightness == Brightness.light
  //           ? const Color(0xFFF3EEFF)
  //           : const Color(0xFF6750A4),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.center,
  //       children: [
  //         Container(
  //           height: 40.h,
  //           padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 2.r),
  //           child: Center(
  //             child: Semantics(
  //               enabled: true,
  //               identifier: "txt_${product.productName}",
  //               child: Text(
  //                 product.productName,
  //                 maxLines: 2,
  //                 textAlign: TextAlign.center,
  //                 overflow: TextOverflow.ellipsis,
  //                 style: TextStyle(
  //                   color: Theme.of(context).brightness == Brightness.light
  //                       ? ColorConstantsThemeT2.primaryColor
  //                       : ColorConstantsdarkThemeT2.textColor,
  //                   fontWeight: FontWeight.w500,
  //                   fontSize: 14.r,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //         Container(
  //           height: 56.h,
  //           padding: EdgeInsets.symmetric(vertical: 4.r),
  //           child: Column(
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               Semantics(
  //                 identifier: "txt_${getIndRupee(finalPrice)}",
  //                 child: Text(
  //                   getIndRupee(finalPrice),
  //                   textAlign: TextAlign.center,
  //                   style: TextStyle(
  //                     color: Theme.of(context).brightness == Brightness.light
  //                         ? ColorConstantsThemeT2.textColor
  //                         : ColorConstantsdarkThemeT2.textColor,
  //                     fontSize: 16.r,
  //                     fontWeight: FontWeight.w700,
  //                   ),
  //                 ),
  //               ),
  //               if (product.discountValue > 0 && !outOfStock)
  //                 Container(
  //                   margin: EdgeInsets.symmetric(horizontal: 8.r),
  //                   child: SingleChildScrollView(
  //                     scrollDirection: Axis.horizontal,
  //                     child: Row(
  //                       mainAxisSize: MainAxisSize.min,
  //                       mainAxisAlignment: MainAxisAlignment.center,
  //                       children: [
  //                         Text(
  //                           getIndRupee(product.price),
  //                           style: TextStyle(
  //                             color: Theme.of(context).brightness ==
  //                                     Brightness.light
  //                                 ? ColorConstantsThemeT2.subtextColor
  //                                 : ColorConstantsdarkThemeT2.textColor,
  //                             fontSize: 11.r,
  //                             decoration: TextDecoration.lineThrough,
  //                           ),
  //                         ),
  //                         SizedBox(width: 7.r),
  //                         Text(
  //                           "${formatExactDouble(product.discountValue)}% OFF",
  //                           style: TextStyle(
  //                             color: Theme.of(context).brightness ==
  //                                     Brightness.light
  //                                 ? ColorConstantsThemeT2.primaryColor
  //                                 : ColorConstantsdarkThemeT2.textColor,
  //                             fontSize: 12.r,
  //                             fontWeight: FontWeight.bold,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 )
  //               else
  //                 SizedBox(height: 14.h),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget build(BuildContext context) {
    final product = widget.product;
    final bool outOfStock = product.stock == 0;
    final finalPrice = product.discountValue > 0
        ? getDiscountAmt(
            actualAmount: product.price,
            discountType: product.discountType,
            discountValue: product.discountValue,
          )
        : product.price;

    return Stack(
      children: [
        Container(
          key: _containerKey,
          height: widget.fixedHeight,
          width: double.maxFinite,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.productCardColor
                : ColorConstantsdarkThemeT2.productCardColor.withOpacity(0.15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 40.h,
                padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 2.r),
                child: Center(
                  child: Semantics(
                    enabled: true,
                    identifier: "txt_${product.productName}",
                    child: Text(
                      product.productName,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT2.primaryColor
                            : ColorConstantsdarkThemeT2.textColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 14.r,
                      ),
                    ),
                  ),
                ),
              ),

              // price + discount
              Container(
                height: 56.h,
                padding: EdgeInsets.symmetric(vertical: 4.r),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Semantics(
                      identifier: "txt_${getIndRupee(finalPrice)}",
                      child: Text(
                        getIndRupee(finalPrice),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.textColor
                                  : ColorConstantsdarkThemeT2.textColor,
                          fontSize: 16.r,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (product.discountValue > 0 && !outOfStock)
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 8.r),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                getIndRupee(product.price),
                                style: TextStyle(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.subtextColor
                                      : ColorConstantsdarkThemeT2.textColor,
                                  fontSize: 11.r,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              SizedBox(width: 7.r),
                              Text(
                                "${formatExactDouble(product.discountValue)}% OFF",
                                style: TextStyle(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.primaryColor
                                      : ColorConstantsdarkThemeT2.textColor,
                                  fontSize: 12.r,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SizedBox(height: 14.h),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (outOfStock)
          Container(
            height: widget.fixedHeight,
            width: double.maxFinite,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              color: Colors.white.withOpacity(0.3),
            ),
          ),
      ],
    );
  }
}
