/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `ProductPriceWidget` shows product details like size, color, and price.
/// It handles size selection, quantity adjustment, and displays discounts with the original and discounted prices.

/// Modifications:
///
///

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/product_preview_model.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/num_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../controller/product_details_controller.dart';
import '../../../../../utils/mini_func.dart';
import '../../../../../models/product_model.dart';
import '../../../widgets/custom_snackbar.dart';

class ProductPriceWidget extends StatelessWidget {
  final ProductModel product;
  final ProductPreviewModel? proPreview;
  const ProductPriceWidget({super.key, required this.product, this.proPreview});

  @override
  Widget build(BuildContext context) {
    final ProductController productController = Get.find();
    final controllerTag = product.productID.toString();
    final controller = Get.find<ProductDetailsController>(tag: controllerTag);

    Widget manageCart(bool isAdd) {
      return Semantics(
        button: true,
        enabled: true,
        identifier: isAdd ? "btn_add" : "btn_subtract",
        child: GestureDetector(
          onTap: isAdd
              ? () => controller.addProduct(
                  product: product,
                  onError: (msg) => overlaySnackBar(message: msg, error: true))
              : () => controller.removeProduct(
                  product: product,
                  onError: (msg) => overlaySnackBar(message: msg, error: true)),
          child: Container(
              width: 25.r,
              height: 25.r,
              padding: EdgeInsets.all(5.r),
              decoration: BoxDecoration(
                  color:
                      isAdd ? ColorConstants.greenColor : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8.r)),
              child: Center(
                  child: Icon(
                isAdd ? CupertinoIcons.add : CupertinoIcons.minus,
                color: isAdd ? Colors.white : Colors.black,
                size: 15.r,
              ))),
        ),
      );
    }

    Widget addorSubWidget() {
      return Container(
        width: 90.r,
        height: 35.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.r),
            color: const Color.fromRGBO(255, 255, 255, 1)),
        child: Padding(
          padding: EdgeInsets.all(5.r),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              manageCart(false),
              Expanded(
                child: GetBuilder<ProductDetailsController>(
                    tag: controllerTag,
                    builder: (_) {
                      return Obx(
                        () {
                          // final id = controller.itemsList.keys.any((priceId) =>
                          //     controller.selectedPrize.priceID == priceId);
                          return Semantics(
                            enabled: true,
                            value: controller
                                .itemsList[controller.selectedPrize?.priceID]
                                .toString(),
                            identifier: "txt_product_qty",
                            child: Text(
                                controller.itemsList[
                                        controller.selectedPrize?.priceID]
                                    .toString(),
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        letterSpacing: 1,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.r,
                                        color: ColorConstants.isDark
                                            ? Colors.white
                                            : Colors.black)),
                          );
                        },
                      );
                    }),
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
        SizedBox(
          height: 50.r,
          child: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 8.r),
                child: Text("Size :",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: ColorConstants.bigTextColor, //{kusuma}
                        fontWeight: FontWeight.bold,
                        fontSize: 15.r,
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
                              constraints: BoxConstraints(minWidth: 42.r),
                              margin: EdgeInsets.all(8.r),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6.r, vertical: 3.r),
                              decoration: BoxDecoration(
                                  color: controller.selectedPrize?.priceID ==
                                          price.priceID
                                      ?
                                      //  ColorConstants.bigTextColor
                                      ColorConstants.primaryColor
                                      : Colors.transparent,
                                  border: Border.all(
                                      color: ColorConstants.primaryColor,
                                      // color: ColorConstants.bigTextColor,
                                      width: 1.5.r),
                                  borderRadius: BorderRadius.circular(3.r),
                                  boxShadow:
                                      controller.selectedPrize?.priceID ==
                                              price.priceID
                                          ? ColorConstants.boxShadow
                                          : null),
                              child: Semantics(
                                button: true,
                                identifier: "btn_size_${price.size}",
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(2.r),
                                  onTap: () => controller.setPrize = price,
                                  child: Center(
                                      child: FittedBox(
                                          child: Text(price.size,
                                              maxLines: 1,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      // color: controller
                                                      //             .selectedPrize
                                                      //             ?.priceID ==
                                                      //         price.priceID
                                                      //     ? Colors.white
                                                      //     : ColorConstants
                                                      //         .primaryColor,{kusuma}
                                                      color: controller
                                                                  .selectedPrize
                                                                  ?.priceID ==
                                                              price.priceID
                                                          ? ColorConstants
                                                              .buttonTextcolor
                                                          : ColorConstants
                                                              .bigTextColor,
                                                      fontSize: 17)))),
                                ),
                              ),
                            );
                          });
                    }),
              )
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: 10.r, right: 10.r, top: 7.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                  child: Text("Color : ${product.color.toUpperCase()}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          // color: ColorConstants.isDark
                          //     ? Colors.white
                          //     : Colors.black,{kusuma}
                          color: ColorConstants.bigTextColor,
                          fontSize: 15.r,
                          letterSpacing: 0.2.r))),
              const SizedBox(width: 10),
              addorSubWidget()
            ],
          ),
        ),
        GetBuilder<ProductDetailsController>(
            tag: controllerTag,
            builder: (_) {
              // final pro = productController.getProductList.firstWhere((e) {

              //   return e.productID == product.productID;
              // });
              final pro = productController.getProductList.firstWhere(
                (e) {
                  return e.productID == product.productID;
                },
                orElse: () {
                  return proPreview!;
                },
              );

              final discAmount = getDiscountAmt(
                  actualAmount: controller.selectedPrize!.price,
                  discountType: pro.discountType,
                  discountValue: pro.discountValue);
              final saveAmt = pro.discountType == NumConstants.disAmountType
                  ? pro.discountValue
                  : ((controller.selectedPrize!.price) *
                      0.01 *
                      pro.discountValue);
              return Padding(
                  padding: EdgeInsets.only(left: 8.w, top: 5.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          if (pro.discountValue > 0)
                            Text(getIndRupee(controller.selectedPrize!.price),
                                style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    // color: ColorConstants.redDark,{kusuma}
                                    color: ColorConstants.secondaryTextColor,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor:
                                        ColorConstants.secondaryTextColor,
                                    // decorationColor: ColorConstants.redDark,{kusuma}
                                    fontSize: 18.r,
                                    letterSpacing: 0.5.r)),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: pro.discountValue > 0 ? 10.r : 0.r),
                            child: Text(getIndRupee(discAmount),
                                style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    // color: ColorConstants.greenColor,{kusuma}
                                    color: ColorConstants.priceColor,
                                    fontSize: 24.r,
                                    letterSpacing: 0.5.r)),
                          ),
                          if (pro.discountValue > 0)
                            Text(
                                pro.discountType == NumConstants.disAmountType
                                    ? "(You save ${getIndRupee(saveAmt)})"
                                    : "(${formatExactDouble(pro.discountValue)} % OFF)",
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    // color: ColorConstants.greenColor,{kusuma}
                                    color: ColorConstants.priceColor,
                                    fontSize: pro.discountType ==
                                            NumConstants.disAmountType
                                        ? 11.r
                                        : 21.r,
                                    letterSpacing: pro.discountType ==
                                            NumConstants.disPercentType
                                        ? 0.5.r
                                        : null)),
                        ],
                      ),
                      Text("(Incl. of GST)",
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  // color: Colors.black54,{kusuma}
                                  color: ColorConstants.bigTextColor
                                      .withOpacity(0.54),
                                  fontSize: 12.r,
                                  letterSpacing: 0.5.r)),
                      SizedBox(height: 10.r),
                    ],
                  ));
            })
      ],
    );
  }
}
