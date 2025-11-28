import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/controller/cart_controller.dart';
import 'package:new_big_boss/models/product_preview_model.dart';
import '../../../../../../../constants/color_constants.dart';
import '../../../../../../../constants/num_constants.dart';
import '../../../../../../../controller/product_controller.dart';
import '../../../../../../../controller/product_details_controller.dart';
import '../../../../../../../models/product_model.dart';
import '../../../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';
import 'prod_info_widget.dart';

class ProductPriceWidget extends StatelessWidget {
  final ProductModel product;
  final ProductPreviewModel? proPreview;
  final bool outOfStock;
  final RxBool showAddToCartButton;

  const ProductPriceWidget(
      {super.key,
      required this.product,
      this.proPreview,
      required this.outOfStock,
      required this.showAddToCartButton});
  // final bool outOfStock = true;

  @override
  Widget build(BuildContext context) {
    final ProductController productController = Get.find();
    final controllerTag = product.productID.toString();
    final controller = Get.find<ProductDetailsController>(tag: controllerTag);
    final CartController cartController = Get.find();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Add this
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 5.w, top: 18.h),
              child: ProductInfoWidget(
                productName: product.productName,
                brand: product.brand,
              ),
            ),
            GetBuilder<ProductDetailsController>(
              tag: controllerTag,
              builder: (_) {
                final pro = productController.getProductList.firstWhere((e) {
                  return e.productID == product.productID;
                }, orElse: () {
                  return proPreview!;
                });

                final discAmount = getDiscountAmt(
                    actualAmount: controller.selectedPrize?.price ?? 0,
                    discountType: pro.discountType,
                    discountValue: pro.discountValue);
                final saveAmt = pro.discountType == NumConstants.disAmountType
                    ? pro.discountValue
                    : ((controller.selectedPrize?.price ?? 0) *
                        0.01 *
                        pro.discountValue);

                return ConstrainedBox(
                  constraints: const BoxConstraints(
                      minWidth: double.infinity), // Add this
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 7.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Replace SingleChildScrollView with a Row in a Container
                        SizedBox(
                          width: double.infinity, // Take full width
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              if(!outOfStock)
                              Padding(
                                padding: EdgeInsets.zero,
                                child: Text(getIndRupee(discAmount),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: outOfStock
                                          ? ColorConstantsThemeT2.subtextColor
                                          : (Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsThemeT2
                                                  .primaryColor
                                              : ColorConstantsdarkThemeT2
                                                  .primaryColor),
                                      fontSize: 18.sp,
                                    )),
                              ),
                              if (pro.discountValue > 0 && !outOfStock) ...[
                                Text(
                                    "  ${getIndRupee(controller.selectedPrize?.price ?? 0)}",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: outOfStock
                                            ? ColorConstantsThemeT2.subtextColor
                                            : ColorConstantsdarkThemeT2
                                                .subtextColor,
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor: outOfStock
                                            ? ColorConstantsThemeT2.subtextColor
                                            : ColorConstantsdarkThemeT2
                                                .subtextColor,
                                        fontSize: 14.r,
                                        letterSpacing: 0.5.r)),
                                Text(
                                    pro.discountType ==
                                            NumConstants.disAmountType
                                        ? "  (You save ${getIndRupee(saveAmt)})"
                                        : "  (${formatExactDouble(pro.discountValue)} % OFF)",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: outOfStock
                                            ? ColorConstantsThemeT2.subtextColor
                                            : (Theme.of(context).brightness ==
                                                    Brightness.light
                                                ? ColorConstantsThemeT2
                                                    .subtextColor
                                                : ColorConstantsdarkThemeT2
                                                    .subtextColor),
                                        fontSize: pro.discountType ==
                                                NumConstants.disAmountType
                                            ? 12.r
                                            : 14.r,
                                        letterSpacing: pro.discountType ==
                                                NumConstants.disPercentType
                                            ? 0.5.r
                                            : null)),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: 10.h),
                        outOfStock == true
                            ? Text("Out Of Stock",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.red,
                                ))
                            : const SizedBox.shrink()
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const Divider(),
        Padding(
          padding:
              EdgeInsets.only(left: 10.r, right: 10.r, top: 4.r, bottom: 4.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                  child: Text("Color : ${product.color.toUpperCase()}",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.normal,
                          color: outOfStock
                              ? (Theme.of(context).brightness ==
                                      Brightness.light
                                  ? const Color(0xFF323643)
                                  : const Color(0xFFCAC4D0))
                              : (Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.iconColor
                                  : ColorConstantsdarkThemeT2.textColor),
                          fontSize: 15.sp,
                          letterSpacing: 0.175.r))),
            ],
          ),
        ),
        const Divider(),
        SizedBox(
          height: 40.r,
          child: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 8.r),
                child: Text("Size:",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: outOfStock
                            ? (Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.textColor
                                : ColorConstantsdarkThemeT2.textColor)
                            : (Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.textColor
                                : ColorConstantsdarkThemeT2.textColor),
                        letterSpacing: 0.2.r)),
              ),
              Expanded(
                child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: product.prices.length,
                    itemBuilder: (context, index) {
                      final price = product.prices[index];

                      return GetBuilder<ProductDetailsController>(
                          tag: controllerTag,
                          builder: (controller) {
                            return Container(
                              // constraints: BoxConstraints(
                              //   minWidth: 45.r,
                              // ),
                              margin: EdgeInsets.all(4.r),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.r, vertical: 4.r),
                              decoration: BoxDecoration(
                                color: controller.selectedPrize?.priceID ==
                                        price.priceID
                                    ? (outOfStock
                                        ? ColorConstantsThemeT2.subtextColor
                                        : (Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.primaryColor
                                            : ColorConstantsdarkThemeT2
                                                .primaryColor))
                                    : Colors.transparent,
                                border: Border.all(
                                    color: outOfStock
                                        ? ColorConstantsThemeT2.subtextColor
                                        : (Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.primaryColor
                                            : ColorConstantsdarkThemeT2
                                                .primaryColor),
                                    width: 0.8.r),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8.r),
                                onTap: () {
                                  if (!outOfStock) {
                                    controller.setPrize = price;
                                    controller.update();

                                    bool selectedSizeInCart = cartController
                                        .getCartItems
                                        .any((cartItem) =>
                                            cartItem.priceId == price.priceID);
                                    showAddToCartButton.value =
                                        !selectedSizeInCart;

                                    print('Selected size: ${price.size}');
                                    print('Is in cart: $selectedSizeInCart');
                                    print(
                                        'Show add to cart: ${showAddToCartButton.value}');
                                  }
                                },
                                child: Center(
                                    child: FittedBox(
                                        child: Text(price.size,
                                            maxLines: 1,
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.w500,
                                                color: controller.selectedPrize?.priceID ==
                                                        price.priceID
                                                    ? (outOfStock
                                                        ? Colors.grey.shade200
                                                        : (Theme.of(context).brightness ==
                                                                Brightness.dark
                                                            ? ColorConstantsThemeT2
                                                                .textColor
                                                            : ColorConstantsdarkThemeT2
                                                                .textColor))
                                                    : (outOfStock
                                                        ? Colors.grey.shade700
                                                        : (Theme.of(context).brightness ==
                                                                Brightness.dark
                                                            ? ColorConstantsdarkThemeT2
                                                                .primaryColor
                                                            : ColorConstantsThemeT2
                                                                .primaryColor)),
                                                fontSize: 17)))),
                              ),
                            );
                          });
                    }),
              )
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}
