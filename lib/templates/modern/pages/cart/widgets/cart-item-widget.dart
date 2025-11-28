import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/models/cart_product_model.dart';
import 'package:new_big_boss/models/product_preview_model.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../models/product_model.dart';
import '../../../../../utils/mini_func.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/modal_sheets.dart';
import '../../product_details/product_details_page.dart';

class CartItemWidget extends GetView<CartController> {
  // final ProductModel product;
  final CartProductModel cartProductModel;
  // final ProductPreviewModel? productmodel;

  const CartItemWidget({super.key, required this.cartProductModel
      // required this.product,
      //  this.productmodel
      });

  @override
  Widget build(BuildContext context) {
    // final pro = productController.getProductList
    //     .firstWhere((e) => e.productID == product.productID);

    final bool isOutOfStock = controller.getCartItems
                .firstWhere((item) => item.priceId == cartProductModel.priceID)
                .stock ==
            0 ||
        cartProductModel.stock == 0;
    // final bool isOutOfStock = cartProductModel.stock == 0;

    // final actualPrice = productmodel?.price ?? product.prices[0].price;
    // final actualPrice = product.prices[0].price;
    final hasDiscount = (cartProductModel.discount) > 0;
    // final hasDiscount = (product.prices.any((e) => e.discount > 0));

    final discPrice = getIndRupee(getDiscountAmt(
      discountType: cartProductModel.discountType,
      discountValue: cartProductModel.discount,
      actualAmount: cartProductModel.price,
    ));

    Future<ProductModel?> editCart({
      required int productId,
      required BuildContext context,
      required int priceId,
      required Function(String) onError,
    }) async {
      try {
        final product =
            await controller.getProduct(productID: productId, onError: onError);
        if (product != null) {
          Future.delayed(const Duration(milliseconds: 500),
              () => showAvailableSizes(context, product, priceId));
        } else {
          onError("Something went wrong, please refresh after sometime!");
        }
      } catch (e) {
        onError(e.toString());
      }
      return null;
    }

    Widget manageCart(bool isAdd, int priceID) {
      return GestureDetector(
        onTap: isOutOfStock
            ? null
            : () => controller.changeCartItem(
                  priceId: priceID,
                  isAdd: isAdd,
                  showPopup: false,
                  onError: (msg) => overlaySnackBar(message: msg, error: true),
                  onSuccess: (msg) =>
                      overlaySnackBar(message: msg, error: true),
                ),
        child: Icon(
          isAdd ? CupertinoIcons.add : CupertinoIcons.minus,
          size: 18.r,
          color: isOutOfStock
              ? Colors.grey.withOpacity(0.5)
              : (Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.textColor
                  : ColorConstantsdarkTheme.textColor),
        ),
      );
    }

    Widget quantityWidget(int priceID) {
      return Obx(() {
        final currentQuantity = isOutOfStock
            ? 0
            : (controller.getCartItems
                .firstWhere((item) => item.priceId == priceID)
                .stock);

        return Container(
          width: 100.w,
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isOutOfStock
                  ? Colors.grey.withOpacity(0.3)
                  : (Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.subtextColor
                      : ColorConstantsdarkTheme.subtextColor),
            ),
            color: isOutOfStock ? Colors.grey.withOpacity(0.1) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              manageCart(false, priceID),
              Text(
                currentQuantity.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                      color: isOutOfStock
                          ? Colors.grey.withOpacity(0.5)
                          : (Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsTheme.textColor
                              : ColorConstantsdarkTheme.textColor),
                    ),
              ),
              manageCart(true, priceID),
            ],
          ),
        );
      });
    }

    Future<void> navigateProDetails() async {
      final productId = controller.getCartItems
          .firstWhere((pro) => pro.priceId == cartProductModel.priceID)
          .productId;
      final productInfo = await controller.getProduct(
          productID: productId, onError: (v) => overlaySnackBar(message: v));

      if (productInfo == null) {
        overlaySnackBar(message: "Currently item is not available");
        return;
      }
      Get.to(() => ProductDetailsPage(
            product: productInfo,
            proPreview: ProductPreviewModel(
                productID: productInfo.productID,
                productName: productInfo.productName,
                category: productInfo.category,
                brand: productInfo.brand,
                price: cartProductModel.price,
                imageName: productInfo.images.first.imageName,
                categoryName: "",
                breadCrumb: "",
                isNew: false,
                stock: cartProductModel.stock),
          ));
    }

    return GestureDetector(
      // onTap: () => Get.to(() => ProductDetailsPage(proPreview: pro)),
      onTap: isOutOfStock ? null : () => overlayLoading(navigateProDetails()),

      child: Container(
        padding: EdgeInsets.only(left: 10.r, right: 10.r),
        margin: EdgeInsets.symmetric(
          vertical: 8.r,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: Colors.transparent,
        ),
        child: Column(
          children: [
            if (isOutOfStock)
              Column(
                children: [
                  outOfStockProduct(cartProductModel, context),
                ],
              )
            else
              Row(
                children: [
                  Container(
                    width: 104.w,
                    height: 112.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      image: DecorationImage(
                        fit: BoxFit.fill,
                        image: CachedNetworkImageProvider(
                          cartProductModel.imageName,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and Edit
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                cartProductModel.productName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
                                    ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                if (Get.isSnackbarOpen) Get.closeAllSnackbars();
                                final item = controller.getCartItems.firstWhere(
                                    (item) =>
                                        item.priceId ==
                                        cartProductModel.priceID);

                                overlayLoading(editCart(
                                  productId: item.productId,
                                  context: context,
                                  priceId: cartProductModel.priceID,
                                  onError: (msg) => overlaySnackBar(
                                      message: msg, error: true),
                                ));
                              },
                              child: SvgPicture.asset(
                                "lib/assets/icons/Edit.svg",
                                width: 24.w,
                                height: 24.h,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),

                        // Color and Size
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 4.h,
                          children: [
                            Text(
                              "Color: ${cartProductModel.color}",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.subtextColor
                                        : ColorConstantsdarkTheme.subtextColor,
                                  ),
                            ),
                            Text(
                              "Size: ${cartProductModel.size}",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsTheme.subtextColor
                                        : ColorConstantsdarkTheme.subtextColor,
                                  ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),

                        // Price
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Text(
                                hasDiscount
                                    ? discPrice
                                    : getIndRupee(cartProductModel.price),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
                                    ),
                              ),
                              if (hasDiscount)
                                Padding(
                                  padding: EdgeInsets.only(left: 8.r),
                                  child: Text(
                                    // getIndRupee(actualPrice),
                                    getIndRupee(cartProductModel.price),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.greyColor
                                          : ColorConstantsdarkTheme.greyColor,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor:
                                          ColorConstantsTheme.subtextColor,
                                      fontSize: 10.5.sp,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        SizedBox(height: 8.h),

                        // Quantity and Trash
                        Row(
                          children: [
                            quantityWidget(cartProductModel.priceID),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => showNewDeleteProduct(
                                  context, cartProductModel.priceID),
                              child: SvgPicture.asset(
                                "lib/assets/icons/modern/trash.svg",
                                width: 24.w,
                                height: 24.h,
                                color: ColorConstantsTheme.redColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  Widget outOfStockProduct(CartProductModel product, BuildContext context) {
    return Container(
      height: 58.h,
      // padding: EdgeInsets.symmetric( horizontal: 8.w),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 237, 237, 1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // image
          Padding(
            padding: EdgeInsets.only(left: 10.w),
            child: Container(
              width: 42.w,
              height: 42.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.r),
                image: DecorationImage(
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.grey.withOpacity(0.9),
                    BlendMode.saturation,
                  ),
                  image: CachedNetworkImageProvider(
                    product.imageName,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // details
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // out of stock message
                Row(
                  children: [
                    // icon
                    SvgPicture.asset(
                        'lib/assets/icons/modern/out of stock icon.svg'),
                    SizedBox(width: 4.w),
                    Text(
                      'This item is currently out of stock',
                      style: TextStyle(
                          fontSize: 10.sp,
                          color: Colors.red,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                // prod name
                Text(
                  product.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.sp,
                      color: Colors.black87),
                )
              ],
            ),
          ),
          GestureDetector(
            onTap: () =>
                showNewDeleteProduct(context, cartProductModel.priceID),
            child: SvgPicture.asset(
              "lib/assets/icons/modern/trash.svg",
              width: 24.0,
              height: 24.0,
              color: ColorConstantsTheme.redColor,
            ),
          ),
        ],
      ),
    );
  }
}
