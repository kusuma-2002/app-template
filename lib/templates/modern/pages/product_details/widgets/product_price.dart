import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/product_preview_model.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';

import '../../../../../../../constants/color_constants.dart';
import '../../../../../../../controller/product_details_controller.dart';
import '../../../../../../../models/product_model.dart';
import '../../../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';

class ProductPriceWidget extends StatelessWidget {
  final ProductModel? product;
  final ProductPreviewModel proPreview;
  const ProductPriceWidget(
      {super.key, required this.product, required this.proPreview});

  @override
  Widget build(BuildContext context) {
    final controllerTag = proPreview.productID.toString();
    final controller = Get.find<ProductDetailsController>(tag: controllerTag);

    Widget priceLoading() {
      return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: List.generate(
              4,
              (_) => Padding(
                  padding: EdgeInsets.only(left: 15.r, top: 10.r, bottom: 10.r),
                  child: shimmerElement())));
    }

    Widget manageCart(bool isAdd) {
      return Semantics(
        button: true,
        enabled: true,
        identifier: isAdd ? "btn_add" : "btn_subtract",
        child: GestureDetector(
          onTap: isAdd
              ? () => controller.addProduct(
                  product: product!,
                  onError: (msg) => overlaySnackBar(message: msg, error: true))
              : () => controller.removeProduct(
                  product: product!,
                  onError: (msg) => overlaySnackBar(message: msg, error: true)),
          child: Center(
              child: Icon(
            isAdd ? CupertinoIcons.add : CupertinoIcons.minus,
            color: isAdd
                ? Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.iconColor
                    : ColorConstantsdarkTheme.textColor
                : Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.subtextColor
                    : ColorConstantsdarkTheme.subtextColor,
            size: 18.r,
          )),
        ),
      );
    }

    Widget addorSubWidget() {
      return Container(
        width: 96.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.subtextColor
                : ColorConstantsdarkTheme.subtextColor,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(5.r),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Opacity(
                opacity: controller.isAvailable ? 1.0 : 0.5,
                child: IgnorePointer(
                  ignoring: !controller.isAvailable,
                  child: manageCart(false),
                ),
              ),
              Expanded(
                child: GetBuilder<ProductDetailsController>(
                    tag: controllerTag,
                    builder: (_) {
                      return Obx(
                        () {
                          final itemQuantity = controller.itemsList[
                                  controller.selectedPrize?.priceID] ??
                              0;

                          return Semantics(
                            enabled: true,
                            value: itemQuantity.toString(),
                            identifier: "txt_product_qty",
                            child: Text(itemQuantity.toString(),
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      letterSpacing: 1,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15.sp,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.iconColor
                                          : ColorConstantsdarkTheme.textColor,
                                    )),
                          );
                        },
                      );
                    }),
              ),
              Opacity(
                opacity: controller.isAvailable ? 1.0 : 0.5,
                child: IgnorePointer(
                  ignoring: !controller.isAvailable,
                  child: manageCart(true),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GetBuilder<ProductDetailsController>(
        tag: controllerTag,
        builder: (_) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.only(
                    left: 8.w, right: 8.w, top: 8.r, bottom: 8.r),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        proPreview.productName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 18.sp),
                        maxLines: 4,
                        overflow: TextOverflow.visible,
                      ),
                    ),
                    if (proPreview.stock > 0)
                      GetBuilder<ProductDetailsController>(
                          tag: controllerTag,
                          builder: (_) {
                            final discAmount = getDiscountAmt(
                                actualAmount: controller.selectedPrize?.price ??
                                    proPreview.price,
                                discountType: proPreview.discountType,
                                discountValue: proPreview.discountValue);

                            return Padding(
                              padding: EdgeInsets.only(left: 8.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    getIndRupee(discAmount),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
                                      fontSize: 16.sp,
                                      letterSpacing: 0.5.r,
                                    ),
                                  ),
                                  if (proPreview.discountValue > 0)
                                    Text(
                                      getIndRupee(
                                          controller.selectedPrize?.price ?? 0),
                                      style: TextStyle(
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsTheme.greyColor
                                            : ColorConstantsdarkTheme
                                                .subtextColor
                                                .withOpacity(0.5),
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor:
                                            Theme.of(context).brightness ==
                                                    Brightness.light
                                                ? ColorConstantsTheme.greyColor
                                                : ColorConstantsdarkTheme
                                                    .subtextColor,
                                        fontSize: 14.sp,
                                        letterSpacing: 0.5.r,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          })
                  ],
                ),
              ),
              SizedBox(height: 10.r),
              if (product != null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text("Color : ${product!.color.toUpperCase()}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.textColor,
                          fontSize: 14.sp,
                          letterSpacing: 0.2.r)),
                ),
              SizedBox(
                height: 8.h,
              ),
              if (product == null) priceLoading() else const SizedBox(),
              if (product != null && product!.prices.isNotEmpty)
                SizedBox(
                  height: 32.h,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Row(
                      children: [
                        Text("Size",
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                    letterSpacing: 0.2.r)),
                        SizedBox(
                          width: 8.w,
                        ),
                        Expanded(
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: product!.prices.length,
                            itemBuilder: (context, index) {
                              final price = product!.prices[index];
                              return GetBuilder<ProductDetailsController>(
                                tag: controllerTag,
                                builder: (controller) {
                                  final textSpan = TextSpan(
                                    text: price.size,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 17,
                                        ),
                                  );
                                  final tp = TextPainter(
                                    text: textSpan,
                                    maxLines: 1,
                                    textDirection: TextDirection.ltr,
                                  )..layout();

                                  final double dynamicWidth =
                                      tp.size.width + 25.r;

                                  final isSelected =
                                      controller.selectedPrize?.priceID ==
                                          price.priceID;

                                  final bgColor = isSelected
                                      ? (Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? ColorConstantsdarkTheme.primaryColor
                                          : ColorConstantsTheme.primaryColor)
                                      : Colors.transparent;
                                  final color = isSelected
                                      ? (Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? ColorConstantsdarkTheme
                                              .backgroundBoxColor
                                          : ColorConstantsTheme
                                              .backgroundBoxColor)
                                      : Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? ColorConstantsdarkTheme.textColor
                                          : ColorConstantsTheme.textColor;
                                  final borderColor = Theme.of(context)
                                              .brightness ==
                                          Brightness.light
                                      ? ColorConstantsTheme.primaryColor
                                      : ColorConstantsdarkTheme.primaryColor;

                                  return Container(
                                    constraints:
                                        BoxConstraints(minWidth: dynamicWidth),
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 6.w,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 9.w, vertical: 6.5.h),
                                    decoration: BoxDecoration(
                                      color: bgColor,
                                      border: Border.all(
                                          color: borderColor, width: 1.5.r),
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: Semantics(
                                      button: true,
                                      identifier: "btn_size_${price.size}",
                                      child: InkWell(
                                        borderRadius:
                                            BorderRadius.circular(2.r),
                                        onTap: () =>
                                            controller.setPrize = price,
                                        child: Center(
                                          child: FittedBox(
                                            child: Text(
                                              price.size,
                                              maxLines: 1,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: color,
                                                    fontSize: 16,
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
                  ),
                ),
              if (product != null && product!.prices.isNotEmpty)
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.w),
                  child: Row(
                    children: [
                      Text("Quantity",
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.sp,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? ColorConstantsdarkTheme.textColor
                                      : ColorConstantsTheme.textColor,
                                  letterSpacing: 0.2.r)),
                      SizedBox(
                        width: 8.w,
                      ),
                      addorSubWidget(),
                    ],
                  ),
                ),
            ],
          );
        });
  }
}
