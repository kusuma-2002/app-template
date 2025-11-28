import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/product_preview_model.dart';
import 'package:new_big_boss/templates/gold/pages/cart/cart_page.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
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
  final bool outOfStock;
  final ProductPreviewModel? proPreview;

  const ProductPriceWidget({
    super.key,
    this.proPreview,
    required this.product,
    required this.outOfStock,
  });

  @override
  Widget build(BuildContext context) {
    final ProductController productController = Get.find();
    final controllerTag = product.productID.toString();
    final controller = Get.find<ProductDetailsController>(tag: controllerTag);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Price & Discount Section
        if (!outOfStock)
          GetBuilder<ProductDetailsController>(
            tag: controllerTag,
            builder: (_) {
              final pro = productController.getProductList.firstWhere(
                (e) => e.productID == product.productID,
                orElse: () => proPreview!,
              );

              final selectedPrice = controller.selectedPrize?.price ?? 0.0;
              final discAmount = getDiscountAmt(
                actualAmount: selectedPrice,
                discountType: pro.discountType,
                discountValue: pro.discountValue,
              );

              final saveAmt = pro.discountType == NumConstants.disAmountType
                  ? pro.discountValue
                  : (selectedPrice * 0.01 * pro.discountValue);

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 7.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          getIndRupee(discAmount),
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT4.textPrimary
                                : ColorConstantsdarkThemeT4.textPrimary,
                            fontSize: 18.sp,
                          ),
                        ),
                        if (pro.discountValue > 0)
                          Padding(
                            padding: const EdgeInsets.only(left: 5),
                            child: Text(
                              getIndRupee(selectedPrice),
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Montserrat',
                                color: ColorConstantsdarkThemeT4.subtextColor,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: ColorConstantsdarkThemeT4.subtextColor,
                                fontSize: 14.r,
                                letterSpacing: 0.5.r,
                              ),
                            ),
                          ),
                        if (pro.discountValue > 0)
                          Text(
                            pro.discountType == NumConstants.disAmountType
                                ? " (You save ${getIndRupee(saveAmt)})"
                                : " (${formatExactDouble(pro.discountValue)} % OFF)",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Montserrat',
                              color: Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.subtextColor
                                  : ColorConstantsdarkTheme.subtextColor,
                              fontSize: pro.discountType == NumConstants.disAmountType ? 12.r : 14.r,
                              letterSpacing: 0.5.r,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

        // Color Display
        Padding(
          padding: EdgeInsets.only(left: 10.r, right: 10.r, top: 4.r, bottom: 4.r),
          child: Text(
            "Color : ${product.color?.isNotEmpty == true ? product.color!.toUpperCase() : 'N/A'}",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Montserrat',
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.iconColor
                      : ColorConstantsdarkThemeT2.textColor,
                  fontSize: 15.sp,
                  letterSpacing: 0.175.r,
                ),
          ),
        ),

        // Chain Length / Size Selector
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 8.r, bottom: 8.r),
              child: Text(
                "Chain length:",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      fontFamily: 'Montserrat',
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT4.greyColor
                          : ColorConstantsdarkThemeT4.textPrimary,
                      letterSpacing: 0.2.r,
                    ),
              ),
            ),
          SizedBox(
  height: 40,
  child: ListView.builder(
    scrollDirection: Axis.horizontal,
    itemCount: product.prices.length,
    itemBuilder: (context, index) {
      final price = product.prices[index];
      final bool isOutOfStockSize = price.stock <= 0;

      // ✅ HIDE out-of-stock sizes completely
      if (isOutOfStockSize) {
        return const SizedBox.shrink();
      }

      return GetBuilder<ProductDetailsController>(
        tag: controllerTag,
        builder: (ctrl) {
          final isSelected = ctrl.selectedPrize?.priceID == price.priceID;

          return Container(
            margin: EdgeInsets.only(left: 8.r, right: 4.r),
            padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 4.r),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.outlineSecondary:ColorConstantsdarkThemeT4.outlineSecondary // Gold if selected
                  : (Theme.of(context).brightness == Brightness.light
                      ? const Color(0xFFF5F5F5)
                      : Colors.grey.shade800),
              border: Border.all(
                color: isSelected
                    ? ColorConstantsThemeT4.primaryColorBottom
                    : Colors.grey.withOpacity(0.4),
                width: 1.0.r,
              ),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Semantics(
              button: true,
              identifier: "btn_size_${price.size}",
              child: InkWell(
                borderRadius: BorderRadius.circular(12.r),
                onTap: () {
                  if (price.stock <= 0) return; // ✅ Prevent selection
                  ctrl.setPrize = price;
                },
                child: Center(
                  child: FittedBox(
                    child: Text(
                      price.size,
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? ColorConstantsThemeT4.text
                            : (Theme.of(context).brightness == Brightness.dark
                                ? ColorConstantsdarkThemeT4.primaryColorBottom
                                : ColorConstantsThemeT4.textPrimary),
                        fontSize: 17,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  ),
)
          ],
        ),
      ],
    );
  }
}