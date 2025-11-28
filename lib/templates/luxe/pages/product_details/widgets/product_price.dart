import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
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

  const ProductPriceWidget({
    super.key,
    required this.product,
    this.proPreview,
    required this.outOfStock,
  });

  @override
  Widget build(BuildContext context) {
    final ProductController productController = Get.find();
    final controllerTag = product.productID.toString();
    final controller = Get.find<ProductDetailsController>(tag: controllerTag);

    Widget manageCart(bool isAdd) {
      final iconColor = outOfStock
          ? ColorConstantsThemeT3.disabledColor
          : (Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.iconColor
              : ColorConstantsdarkThemeT3.subtextColor);

      return Semantics(
        button: true,
        enabled: !outOfStock,
        identifier: isAdd ? "btn_add" : "btn_subtract",
        child: GestureDetector(
          onTap: outOfStock
              ? null
              : isAdd
                  ? () => controller.addProduct(
                        product: product,
                        onError: (msg) =>
                            overlaySnackBar(message: msg, error: true),
                      )
                  : () => controller.removeProduct(
                        product: product,
                        onError: (msg) =>
                            overlaySnackBar(message: msg, error: true),
                      ),
          child: Center(
            child: Icon(
              isAdd ? CupertinoIcons.add : CupertinoIcons.minus,
              color: iconColor,
              size: 15.r,
            ),
          ),
        ),
      );
    }

    Widget addorSubWidget() {
      return Container(
        width: 90.r,
        height: 32.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(
            color: outOfStock
                ? ColorConstantsThemeT3.disabledColor
                : (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.disabledColor.withOpacity(0.3.r)
                    : ColorConstantsdarkThemeT3.subtextColor),
          ),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(5.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              manageCart(false),
              SizedBox(
                width: 10.w,
              ),
              Container(
                width: 0.5.w,
                height: 23.h,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.disabledColor.withOpacity(0.3.r)
                    : ColorConstantsdarkThemeT3.textColor,
              ),
              Expanded(
                child: GetBuilder<ProductDetailsController>(
                  tag: controllerTag,
                  builder: (_) => Obx(() {
                    // print(
                    //     " price id ::: ---- ${controller.selectedPrize?.priceID}");
                    final quantity = controller
                            .itemsList[controller.selectedPrize?.priceID] ??
                        0;
                    // print(">>>>> quantity ---> $quantity --->");

                    return Semantics(
                      enabled: !outOfStock,
                      value: quantity.toString(),
                      identifier: "txt_product_qty",
                      child: Text(
                        quantity.toString(),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              letterSpacing: 1,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.r,
                              color: outOfStock
                                  ? ColorConstantsThemeT3.disabledColor
                                  : (Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.iconColor
                                      : ColorConstantsdarkThemeT3.subtextColor),
                            ),
                      ),
                    );
                  }),
                ),
              ),
              Container(
                width: 0.5.w,
                height: 23.h,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.disabledColor.withOpacity(0.3.r)
                    : ColorConstantsdarkThemeT3.textColor,
              ),
              SizedBox(
                width: 10.w,
              ),
              manageCart(true),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: ProductInfoWidget(productName: product.productName),
        ),
        GetBuilder<ProductDetailsController>(
          tag: controllerTag,
          builder: (_) {
            // final pro = productController.getProductList.firstWhere(
            //   (e) => e.productID == product.productID,
            // );
            final pro = productController.getProductList.firstWhere((e) {
              return e.productID == product.productID;
            }, orElse: () {
              return proPreview!;
            });

            final discAmount = getDiscountAmt(
              actualAmount: controller.selectedPrize?.price ?? 0,
              discountType: pro.discountType,
              discountValue: pro.discountValue,
            );

            final saveAmt = pro.discountType == NumConstants.disAmountType
                ? pro.discountValue
                : ((controller.selectedPrize?.price ?? 0) *
                    0.01 *
                    pro.discountValue);

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
              child: Row(
                children: [
                  Text(
                    "Price :",
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontWeight: FontWeight.w700,
                      color: outOfStock
                          ? ColorConstantsThemeT3.subtextColor
                          : Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.subtextColor
                              : ColorConstantsdarkThemeT3.textColor,
                      fontSize: 12.r,
                      letterSpacing: 0.5.r,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    getIndRupee(discAmount),
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontWeight: FontWeight.w700,
                      color: outOfStock
                          ? ColorConstantsThemeT3.subtextColor
                          : Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.subtextColor
                              : ColorConstantsdarkThemeT3.textColor,
                      fontSize: 18.r,
                      letterSpacing: 0.5.r,
                    ),
                  ),
                  if (pro.discountValue > 0) ...[
                    SizedBox(width: 10.w),
                    Text(
                      getIndRupee(controller.selectedPrize?.price ?? 0),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: outOfStock
                            ? ColorConstantsThemeT3.subtextColor
                            : Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.subtextColor
                                : ColorConstantsdarkThemeT3.textColor,
                        decoration: TextDecoration.lineThrough,
                        decorationColor:
                            Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.subtextColor
                                : ColorConstantsdarkThemeT3.textColor,
                        fontSize: 14.r,
                        letterSpacing: 0.5.r,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      pro.discountType == NumConstants.disAmountType
                          ? " ${getIndRupee(saveAmt)} OFF"
                          : "${formatExactDouble(pro.discountValue)} % OFF",
                      style: TextStyle(
                        fontFamily: "Lato",
                        fontWeight: FontWeight.w600,
                        color: outOfStock
                            ? ColorConstantsThemeT3.subtextColor
                            : Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.subtextColor
                                : ColorConstantsdarkThemeT3.textColor,
                        fontSize: 12.r,
                        letterSpacing: 0.5.r,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
        SizedBox(height: 2.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: Row(
            children: [
              Text(
                "Quantity :",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: outOfStock
                          ? ColorConstantsThemeT3.subtextColor
                          : Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.subtextColor
                              : ColorConstantsdarkThemeT3.textColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.r,
                      letterSpacing: 0.5.r,
                    ),
              ),
              const Spacer(),
              addorSubWidget(),
            ],
          ),
        ),
        SizedBox(height: 13.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: Row(
            children: [
              Text(
                "Color :",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: outOfStock
                          ? ColorConstantsThemeT3.subtextColor
                          : Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.subtextColor
                              : ColorConstantsdarkThemeT3.textColor,
                      fontSize: 12.r,
                      letterSpacing: 0.5.r,
                    ),
              ),
              const Spacer(),
              Text(
                product.color.toUpperCase(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: outOfStock
                          ? ColorConstantsThemeT3.subtextColor
                          : Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.subtextColor
                              : ColorConstantsdarkThemeT3.textColor,
                      fontSize: 12.r,
                      letterSpacing: 0.175.r,
                    ),
              ),
            ],
          ),
        ),
        SizedBox(height: 11.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: Row(
            children: [
              Text(
                "Size:",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: outOfStock
                          ? ColorConstantsThemeT3.subtextColor
                          : Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsThemeT3.subtextColor
                              : ColorConstantsdarkThemeT3.textColor,
                      fontSize: 12.r,
                      letterSpacing: 0.5.r,
                    ),
              ),
              const Spacer(),
              Row(
                children: product.prices
                    .where((price) => price.stock > 0)
                    .map((price) {
                  return GetBuilder<ProductDetailsController>(
                    tag: controllerTag,
                    builder: (controller) {
                      final isSelected =
                          controller.selectedPrize?.priceID == price.priceID;

                      final isLightTheme =
                          Theme.of(context).brightness == Brightness.light;
                      print('>> price id ::: ${price.priceID}');
                      print(
                          '>> controller.priceId ::: ${controller.selectedPrize?.priceID}');
                      print('>> isSelected ::: $isSelected');
                      return Container(
                        margin: EdgeInsets.all(4.r),
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (outOfStock
                                  ? ColorConstantsThemeT3.subtextColor
                                  : isLightTheme
                                      ? ColorConstantsThemeT3.primaryColor
                                      : ColorConstantsdarkThemeT3.primaryColor)
                              : (isLightTheme
                                  ? ColorConstantsThemeT3.disabledColor
                                      .withOpacity(0.1.r)
                                  : ColorConstantsdarkThemeT3
                                      .backgroundBoxColor),
                          border: Border.all(
                            color: outOfStock
                                ? ColorConstantsThemeT3.subtextColor
                                : isSelected
                                    ? (isLightTheme
                                        ? ColorConstantsThemeT3.primaryColor
                                        : ColorConstantsdarkThemeT3
                                            .primaryColor)
                                    : (isLightTheme
                                        ? Colors.transparent
                                        : ColorConstantsdarkThemeT3.textColor),
                            width: 0.8.w,
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8.r),
                          onTap: () {
                            outOfStock ? null : controller.setPrize = price;
                          },
                          child: Center(
                            child: FittedBox(
                              child: Text(
                                price.size,
                                maxLines: 1,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? (outOfStock
                                              ? Colors.grey.shade200
                                              : isLightTheme
                                                  ? ColorConstantsdarkThemeT3
                                                      .textColor
                                                  : ColorConstantsThemeT3
                                                      .textColor)
                                          : (isLightTheme
                                              ? ColorConstantsThemeT3
                                                  .subtextColor
                                              : ColorConstantsdarkThemeT3
                                                  .textColor),
                                      fontSize: 14.sp,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
