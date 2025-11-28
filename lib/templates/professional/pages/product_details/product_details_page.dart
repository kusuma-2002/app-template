import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/professional/pages/address/pages/order_flow_page.dart';
import 'package:new_big_boss/templates/professional/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/professional/pages/cart/pages/order_confirmation_screen.dart';
import 'package:new_big_boss/templates/professional/pages/product_details/pages/product_image_page.dart';
import 'package:new_big_boss/templates/professional/pages/profile/pages/edit_profile_page.dart';
import 'package:shimmer/shimmer.dart';
// import 'package:new_big_boss/templates/template4/pages/profile/pages/edit_profile_page.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/cart_controller.dart';
import '../../../../controller/product_details_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../helper/google_analytics.dart';
import '../../../../models/product_model.dart';
import '../../../../models/product_preview_model.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../address/address_page.dart';
import '../cart/cart_page.dart';
import 'pages/similar_products.dart';
import 'widgets/product_price.dart';

class ProductDetailsPage extends StatelessWidget {
  final ProductPreviewModel? proPreview;
  final ProductModel? product;
  const ProductDetailsPage({super.key, required this.proPreview, this.product});

  @override
  Widget build(BuildContext context) {
    final bool outOfStock = product != null
        ? product!.prices.firstWhereOrNull((price) => price.stock > 0) == null
        : proPreview!.stock == 0
            ? true
            : false;

    CartController cartController = Get.find();
    final controllerTag =
        (product != null ? product!.productID : proPreview!.productID)
            .toString();
    final PageController pageController = PageController();
    final RxInt selectedImageIndex = 0.obs;

    final controller = Get.put(ProductDetailsController(), tag: controllerTag);

    Future.delayed(
      const Duration(milliseconds: 100),
      () => controller.setAvailable = !outOfStock,
    );
    final RxBool showAddToCartButton = true.obs;
    bool isExpanded = false;
    final Color outOfStockTextColor =
        (Theme.of(context).brightness == Brightness.light)
            ? Colors.black54
            : ColorConstantsdarkThemeT2.subtextColor;
    const FontWeight outOfStockWeight = FontWeight.w500;
    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewItem, {
      "productID": product != null ? product!.productID : proPreview!.productID
    });

    CustomLogger.info("<<<<<<<  checking the product $product  >>>>>>>>>");
    controller.selectedProduct = product;

    CustomLogger.info(
        "<<<<<<<  checking the product ${controller.selectedProduct}  >>>>>>>>>");

    controller.getProduct(
        productID: product != null ? product!.productID : proPreview!.productID,
        onError: (msg) => () {}
        // overlaySnackBar(message: msg, error: true),
        );
    // Future<void> overLoading(Future<dynamic> future) async {
    //   await Get.showOverlay(
    //     opacity: 0.3,
    //     loadingWidget: customLoading(),
    //     asyncFunction: () async {
    //       await future;
    //     },
    //   );
    // }
    Future<void> overLoading(Future<void> Function() asyncFunction) async {
      await Get.showOverlay(
        opacity: 0.3,
        loadingWidget: customLoading(),
        asyncFunction: asyncFunction,
      );
    }

    Widget cartButton(CartController cartController, BuildContext context) {
      return Positioned(
        top: 24.r,
        right: 15.r,
        child: Container(
          height: 34.r,
          width: 34.r,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.subtextColor
                    : ColorConstantsdarkThemeT2.subtextColor,
                blurRadius: 6,
              ),
            ],
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.backgroundBoxColor
                : ColorConstantsdarkThemeT2.backgroundBoxColor,
            shape: BoxShape.circle,
          ),
          padding: EdgeInsets.all(1.r),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () {
                  Get.to(() => const CartPage(
                      showBackButton: true, fromBottomNav: false));
                },
                icon: SvgPicture.asset(
                  "lib/assets/icons/professional/shopping_cart.svg",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor,
                ),
              ),
              Obx(() {
                final count = cartController.totalCartQty;

                if (count > 0) {
                  return Positioned(
                    right: 5.r,
                    top: 5.r,
                    child: Container(
                      height: 10.r,
                      width: 10.r,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 1.5.r,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 2.r,
                            offset: Offset(0, 1.r),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              })
            ],
          ),
        ),
      );
    }

    Widget addorSubWidget() {
      return Container(
        width: 90.w,
        height: 40.h,
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: outOfStock
                ? outOfStockTextColor
                : (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkThemeT2.primaryColor),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: outOfStock
                  ? null
                  : () {
                      final selectedPrice = controller.selectedPrize;
                      if (selectedPrice == null) return;

                      final currentQty = cartController.getCartItems
                              .firstWhereOrNull(
                                (item) => item.priceId == selectedPrice.priceID,
                              )
                              ?.stock ??
                          0;

                      if (currentQty > 1) {
                        final selectedProduct = controller.selectedProduct!;
                        final updatedProduct = ProductModel(
                          productID: selectedProduct.productID,
                          productName: selectedProduct.productName,
                          brand: selectedProduct.brand,
                          color: selectedProduct.color,
                          images: selectedProduct.images,
                          prices: [
                            selectedPrice,
                            ...selectedProduct.prices.where(
                              (p) => p.priceID != selectedPrice.priceID,
                            )
                          ],
                          description: selectedProduct.description,
                          category: selectedProduct.category,
                          uom: selectedProduct.uom,
                          currency: selectedProduct.currency,
                          isAvailable: selectedProduct.isAvailable,
                          hsnCode: selectedProduct.hsnCode,
                          isNew: selectedProduct.isNew,
                        );

                        cartController.manageCart(
                          product: updatedProduct,
                          value: currentQty - 1,
                        );
                      } else {
                        overlaySnackBar(
                            message: "Quantity cannot be less than 1");
                      }
                    },
              child: Icon(
                CupertinoIcons.minus,
                size: 16.r,
                color: outOfStock
                    ? outOfStockTextColor
                    : (Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.primaryColor
                        : ColorConstantsdarkThemeT2.primaryColor),
              ),
            ),
            GetBuilder<ProductDetailsController>(
              tag: controllerTag,
              builder: (controller) {
                final quantity = cartController.getCartItems
                        .firstWhereOrNull((item) =>
                            item.priceId == controller.selectedPrize?.priceID)
                        ?.stock ??
                    0;

                return Text(
                  quantity.toString(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight:
                            outOfStock ? outOfStockWeight : FontWeight.bold,
                        fontSize: 15.sp,
                        color: outOfStock
                            ? outOfStockTextColor
                            : (Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT2.primaryColor
                                : ColorConstantsdarkThemeT2.primaryColor),
                      ),
                );
              },
            ),
            GestureDetector(
              onTap: outOfStock
                  ? null
                  : () {
                      final selectedPrice = controller.selectedPrize;
                      if (selectedPrice == null) return;

                      final currentQty = cartController.getCartItems
                              .firstWhereOrNull((item) =>
                                  item.priceId == selectedPrice.priceID)
                              ?.stock ??
                          0;

                      final stockLimit = controller.selectedProduct?.prices
                              .firstWhereOrNull(
                                  (p) => p.priceID == selectedPrice.priceID)
                              ?.stock ??
                          0;

                      if (currentQty < stockLimit) {
                        final selectedProduct = controller.selectedProduct!;
                        final updatedProduct = ProductModel(
                          productID: selectedProduct.productID,
                          productName: selectedProduct.productName,
                          brand: selectedProduct.brand,
                          color: selectedProduct.color,
                          images: selectedProduct.images,
                          prices: [
                            selectedPrice,
                            ...selectedProduct.prices.where(
                              (p) => p.priceID != selectedPrice.priceID,
                            )
                          ],
                          description: selectedProduct.description,
                          category: selectedProduct.category,
                          uom: selectedProduct.uom,
                          currency: selectedProduct.currency,
                          isAvailable: selectedProduct.isAvailable,
                          hsnCode: selectedProduct.hsnCode,
                          isNew: selectedProduct.isNew,
                        );

                        cartController.manageCart(
                          product: updatedProduct,
                          value: currentQty + 1,
                        );
                      } else {
                        overlaySnackBar(
                          error: true,
                          message: "Only $stockLimit left in stock.",
                        );
                      }
                    },
              child: Icon(
                CupertinoIcons.add,
                size: 16.r,
                color: outOfStock
                    ? outOfStockTextColor
                    : (Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT2.primaryColor
                        : ColorConstantsdarkThemeT2.primaryColor),
              ),
            ),
          ],
        ),
      );
    }

    return WillPopScope(
      onWillPop: () async {
        Get.delete<ProductDetailsController>(tag: controllerTag);
        return true;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        GetBuilder<ProductDetailsController>(
                          id: 'pro-info',
                          tag: controllerTag,
                          builder: (_) {
                            final images = controller.selectedProduct != null
                                ? controller.selectedProduct!.images
                                : [
                                    ProductImages(
                                      imageID: 0,
                                      imageName: product != null
                                          ? product!.images.first.imageName
                                          : proPreview!.imageName,
                                    ),
                                  ];

                            return Stack(
                              children: [
                                // Main image display
                                SizedBox(
                                  height: 290.h,
                                  width: double.infinity,
                                  child: PageView.builder(
                                    itemCount: images.length,
                                    controller: pageController,
                                    onPageChanged: (index) {
                                      selectedImageIndex.value = index;
                                    },
                                    itemBuilder: (context, index) {
                                      // return ColorFiltered(
                                      //   colorFilter: outOfStock
                                      //       ? const ColorFilter.mode(
                                      //           Colors.grey,
                                      //           BlendMode.saturation,
                                      //         )
                                      //       : const ColorFilter.mode(
                                      //           Colors.transparent,
                                      //           BlendMode.saturation,
                                      //         ),
                                      //   child: Image.network(
                                      //     images[index].imageName,
                                      //     fit: BoxFit.cover,
                                      //     width: double.infinity,
                                      //     alignment: Alignment.topCenter,
                                      //     height: 290.h,
                                      //     errorBuilder: (context, error,
                                      //             stackTrace) =>
                                      //         const Icon(Icons.broken_image),
                                      //   ),
                                      // );
                                      return outOfStock
                                          ? ColorFiltered(
                                              colorFilter: ColorFilter.mode(
                                                Colors.grey.withOpacity(0.9),
                                                BlendMode.saturation,
                                              ),
                                              child: Image.network(
                                                images[index].imageName,
                                                fit: BoxFit.cover,
                                                alignment: Alignment.topCenter,
                                                width: double.infinity,
                                                height: 290.h,
                                                errorBuilder: (context, error,
                                                        stackTrace) =>
                                                    const Icon(
                                                        Icons.broken_image),
                                              ),
                                            )
                                          : GestureDetector(
                                              onTap: () => Get.to(() =>
                                                  ProductImagepage(
                                                      imageUrl: images[index]
                                                          .imageName)),
                                              child: Image.network(
                                                images[index].imageName,
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                                alignment: Alignment.topCenter,
                                                height: 290.h,
                                                errorBuilder: (context, error,
                                                        stackTrace) =>
                                                    const Icon(
                                                        Icons.broken_image),
                                              ),
                                            );
                                    },
                                  ),
                                ),

                                if (images.length > 1)
                                  Positioned(
                                    right: 12.w,
                                    top: 113.h,
                                    child: Container(
                                      padding: EdgeInsets.only(top: 4.h),
                                      width: 48.w,
                                      decoration: BoxDecoration(
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.5),
                                            offset: const Offset(0, 4),
                                            blurRadius: 6,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                        color: Colors.white.withOpacity(0.8),
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: List.generate(
                                          images.length > 4 ? 4 : images.length,
                                          (index) => Obx(() => GestureDetector(
                                                onTap: () {
                                                  selectedImageIndex.value =
                                                      index;
                                                  pageController.animateToPage(
                                                    index,
                                                    duration: const Duration(
                                                        milliseconds: 300),
                                                    curve: Curves.easeInOut,
                                                  );
                                                },
                                                child: Container(
                                                  margin: EdgeInsets.only(
                                                      bottom: 4.h,
                                                      left: 4.w,
                                                      right: 4.w),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6.r),
                                                    border: Border.all(
                                                      color: selectedImageIndex
                                                                  .value ==
                                                              index
                                                          ? outOfStock
                                                              ? Colors.grey
                                                              : Theme.of(context)
                                                                          .brightness ==
                                                                      Brightness
                                                                          .light
                                                                  ? ColorConstantsThemeT2
                                                                      .primaryColor
                                                                  : ColorConstantsdarkThemeT2
                                                                      .primaryColor
                                                          : Colors.transparent,
                                                      width: 1.5.w,
                                                    ),
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8.r),
                                                    child: ColorFiltered(
                                                      colorFilter: outOfStock
                                                          ? const ColorFilter
                                                              .mode(
                                                              Colors.grey,
                                                              BlendMode
                                                                  .saturation,
                                                            )
                                                          : const ColorFilter
                                                              .mode(
                                                              Colors
                                                                  .transparent,
                                                              BlendMode
                                                                  .saturation,
                                                            ),
                                                      child: Image.network(
                                                        images[index].imageName,
                                                        width: 46.w,
                                                        height: 34.h,
                                                        fit: BoxFit.cover,
                                                        alignment:
                                                            Alignment.topCenter,
                                                        errorBuilder: (context,
                                                                error,
                                                                stackTrace) =>
                                                            const Icon(
                                                                Icons
                                                                    .broken_image,
                                                                size: 24),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              )),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        // Back button
                        Positioned(
                          top: 24.r,
                          left: 14.r,
                          child: Container(
                            height: 34.r,
                            width: 34.r,
                            decoration: BoxDecoration(
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.grey,
                                  blurRadius: 6,
                                ),
                              ],
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.backgroundBoxColor
                                  : ColorConstantsdarkThemeT2
                                      .backgroundBoxColor,
                              shape: BoxShape.circle,
                            ),
                            padding: EdgeInsets.all(1.r),
                            child: IconButton(
                              onPressed: Get.back,
                              icon: SvgPicture.asset(
                                width: 24,
                                height: 24,
                                "lib/assets/icons/professional/arrow_back.svg",
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT2.textColor
                                    : ColorConstantsdarkThemeT2.textColor,
                              ),
                            ),
                          ),
                        ),

                        cartButton(cartController, context)
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 6.r),
                          GetBuilder<ProductDetailsController>(
                              id: 'pro-info',
                              tag: controllerTag,
                              builder: (_) {
                                return controller.selectedProduct != null
                                    ? ProductPriceWidget(
                                        proPreview: proPreview,
                                        showAddToCartButton:
                                            showAddToCartButton,
                                        outOfStock: outOfStock,
                                        product: controller.selectedProduct!)
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: List.generate(
                                            4,
                                            (_) => Padding(
                                                padding: EdgeInsets.only(
                                                    left: 15.r,
                                                    top: 10.r,
                                                    bottom: 10.r),
                                                child: shimmerElement())));
                              }),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10.r, horizontal: 8.r),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("PRODUCT DESCRIPTION",
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium!
                                        .copyWith(
                                            color: outOfStock
                                                ? outOfStockTextColor
                                                : (Theme.of(context)
                                                            .brightness ==
                                                        Brightness.light
                                                    ? ColorConstantsThemeT2
                                                        .textColor
                                                    : ColorConstantsdarkThemeT2
                                                        .textColor),
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.2.r,
                                            fontSize: 15.r)),
                                const SizedBox(height: 8),
                                GetBuilder<ProductDetailsController>(
                                    id: 'pro-info',
                                    tag: controllerTag,
                                    builder: (_) {
                                      return controller.selectedProduct != null
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                StatefulBuilder(
                                                  builder: (context, setState) {
                                                    final description = controller
                                                                .selectedProduct
                                                                ?.description !=
                                                            ""
                                                        ? controller
                                                            .selectedProduct
                                                            ?.description
                                                        : 'N/A';
                                                    const trimLines = 4;

                                                    final textSpan = TextSpan(
                                                      text: description,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            fontSize: 12.5.r,
                                                            height: 1.35.r,
                                                            letterSpacing:
                                                                0.17.r,
                                                            color: outOfStock
                                                                ? outOfStockTextColor
                                                                : (Theme.of(context)
                                                                            .brightness ==
                                                                        Brightness
                                                                            .light
                                                                    ? ColorConstantsThemeT2
                                                                        .textColor
                                                                    : ColorConstantsdarkThemeT2
                                                                        .textColor),
                                                          ),
                                                    );

                                                    final textPainter =
                                                        TextPainter(
                                                      text: textSpan,
                                                      maxLines: trimLines,
                                                      textDirection:
                                                          TextDirection.ltr,
                                                    )..layout(
                                                            maxWidth:
                                                                MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .width);

                                                    final isOverflowing =
                                                        textPainter
                                                            .didExceedMaxLines;

                                                    return Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          description!,
                                                          style: textSpan.style,
                                                          maxLines: isExpanded
                                                              ? null
                                                              : trimLines,
                                                          overflow:
                                                              TextOverflow.fade,
                                                          textAlign:
                                                              TextAlign.justify,
                                                        ),
                                                        if (isOverflowing)
                                                          Align(
                                                            alignment: Alignment
                                                                .centerRight,
                                                            child:
                                                                GestureDetector(
                                                              onTap: () =>
                                                                  setState(() =>
                                                                      isExpanded =
                                                                          !isExpanded),
                                                              child: Text(
                                                                isExpanded
                                                                    ? 'Show less'
                                                                    : 'Show more',
                                                                style:
                                                                    TextStyle(
                                                                  color: Theme.of(context)
                                                                              .brightness ==
                                                                          Brightness
                                                                              .light
                                                                      ? ColorConstantsThemeT2
                                                                          .primaryColor
                                                                      : ColorConstantsdarkThemeT2
                                                                          .primaryColor,
                                                                  decoration:
                                                                      TextDecoration
                                                                          .underline,
                                                                  decorationColor: Theme.of(context)
                                                                              .brightness ==
                                                                          Brightness
                                                                              .light
                                                                      ? ColorConstantsThemeT2
                                                                          .primaryColor
                                                                      : ColorConstantsdarkThemeT2
                                                                          .primaryColor,
                                                                  fontSize:
                                                                      12.5.r,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    );
                                                  },
                                                ),
                                                const Divider(),
                                                SizedBox(
                                                  height: 10.r,
                                                ),
                                                Text("PRODUCT DETAILS",
                                                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                                        color: outOfStock
                                                            ? outOfStockTextColor
                                                            : (Theme.of(context)
                                                                        .brightness ==
                                                                    Brightness
                                                                        .light
                                                                ? ColorConstantsThemeT2
                                                                    .textColor
                                                                : ColorConstantsdarkThemeT2
                                                                    .textColor),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        letterSpacing: 0.2.r,
                                                        fontSize: 15.r)),
                                                SizedBox(
                                                  height: 10.r,
                                                ),
                                                StatefulBuilder(
                                                  builder: (context, setState) {
                                                    final totalParams =
                                                        controller
                                                            .selectedProduct!
                                                            .parameters!
                                                            .length;
                                                    final itemsToShow =
                                                        isExpanded
                                                            ? totalParams
                                                            : min(
                                                                3, totalParams);
                                                    final showLoadMore =
                                                        totalParams > 3;

                                                    return Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        controller
                                                                .selectedProduct!
                                                                .parameters!
                                                                .isEmpty
                                                            ? Text("N/A",
                                                                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    color: outOfStock
                                                                        ? outOfStockTextColor
                                                                        : (Theme.of(context).brightness == Brightness.light
                                                                            ? ColorConstantsThemeT2
                                                                                .textColor
                                                                            : ColorConstantsdarkThemeT2
                                                                                .textColor),
                                                                    letterSpacing:
                                                                        0.2.r,
                                                                    fontSize:
                                                                        15.r))
                                                            : ListView.builder(
                                                                shrinkWrap:
                                                                    true,
                                                                physics:
                                                                    const NeverScrollableScrollPhysics(),
                                                                itemCount:
                                                                    itemsToShow,
                                                                itemBuilder:
                                                                    (context,
                                                                        index) {
                                                                  final param =
                                                                      controller
                                                                          .selectedProduct!
                                                                          .parameters![index];
                                                                  return Padding(
                                                                    padding: const EdgeInsets
                                                                        .only(
                                                                        bottom:
                                                                            8.0),
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          "•",
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .bodyLarge
                                                                              ?.copyWith(
                                                                                fontSize: 12.5.r,
                                                                                fontWeight: FontWeight.bold,
                                                                                height: 1.35.r,
                                                                                letterSpacing: 0.17.r,
                                                                                color: outOfStock ? outOfStockTextColor : (Theme.of(context).brightness == Brightness.light ? ColorConstantsThemeT2.textColor : ColorConstantsdarkThemeT2.textColor),
                                                                              ),
                                                                        ),
                                                                        const SizedBox(
                                                                            width:
                                                                                8.0),
                                                                        Expanded(
                                                                          child:
                                                                              Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.center,
                                                                            crossAxisAlignment:
                                                                                CrossAxisAlignment.start,
                                                                            children: [
                                                                              SizedBox(
                                                                                width: 135.r,
                                                                                child: Text(
                                                                                  "${param.parameterName ?? '-'} ",
                                                                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                                                        fontSize: 12.5.r,
                                                                                        height: 1.35.r,
                                                                                        fontWeight: FontWeight.bold,
                                                                                        letterSpacing: 0.17.r,
                                                                                        color: outOfStock ? outOfStockTextColor : (Theme.of(context).brightness == Brightness.light ? ColorConstantsThemeT2.textColor : ColorConstantsdarkThemeT2.textColor),
                                                                                      ),
                                                                                  softWrap: true,
                                                                                ),
                                                                              ),
                                                                              // const Padding(
                                                                              //   padding: EdgeInsets.only(top: 3.0),
                                                                              //   child: SizedBox(
                                                                              //     child: Text(
                                                                              //       ':  ',
                                                                              //       style: TextStyle(fontSize: 14.0),
                                                                              //     ),
                                                                              //   ),
                                                                              // ),
                                                                              Expanded(
                                                                                child: Text(
                                                                                  param.parameterValue ?? '-',
                                                                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                                                        fontSize: 12.5.r,
                                                                                        height: 1.35.r,
                                                                                        letterSpacing: 0.17.r,
                                                                                        color: outOfStock ? outOfStockTextColor : (Theme.of(context).brightness == Brightness.light ? ColorConstantsThemeT2.subtextColor : ColorConstantsdarkThemeT2.subtextColor),
                                                                                      ),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  );
                                                                },
                                                              ),
                                                        if (showLoadMore)
                                                          Align(
                                                            alignment: Alignment
                                                                .centerRight,
                                                            child:
                                                                GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  isExpanded =
                                                                      !isExpanded;
                                                                });
                                                              },
                                                              child: Text(
                                                                isExpanded
                                                                    ? "Show less"
                                                                    : "Show more",
                                                                style:
                                                                    TextStyle(
                                                                  color: outOfStock
                                                                      ? outOfStockTextColor
                                                                      : (Theme.of(context).brightness ==
                                                                              Brightness
                                                                                  .light
                                                                          ? ColorConstantsThemeT2
                                                                              .primaryColor
                                                                          : ColorConstantsdarkThemeT2
                                                                              .primaryColor),
                                                                  fontSize:
                                                                      14.0,
                                                                  decoration:
                                                                      TextDecoration
                                                                          .underline,
                                                                  decorationColor: outOfStock
                                                                      ? outOfStockTextColor
                                                                      : (Theme.of(context).brightness ==
                                                                              Brightness
                                                                                  .light
                                                                          ? ColorConstantsThemeT2
                                                                              .primaryColor
                                                                          : ColorConstantsdarkThemeT2
                                                                              .primaryColor),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    );
                                                  },
                                                ),
                                              ],
                                            )
                                          : shimmerElement(
                                              width: double.maxFinite,
                                              height: 60.r);
                                    }),
                              ],
                            ),
                          ),
                          const Divider(),
                          SimilarProductsList(
                            proID: product != null
                                ? product!.productID
                                : proPreview!.productID,
                            // categoryID: widget.product != null
                            //     ? widget.product!.category
                            //     : widget.proPreview!.category,
                          ),
                          SizedBox(height: 100.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20.r),
                          topRight: Radius.circular(20.r)),
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.backgroundBoxColor
                          : ColorConstantsdarkThemeT2.backgroundBoxColor,
                      border: Border(
                          top: BorderSide(
                              width: 1.r,
                              color:  const Color.fromRGBO(0, 0, 0, 0.2)))),
                  child: GetBuilder<ProductDetailsController>(
                      id: 'pro-info',
                      tag: controllerTag,
                      builder: (_) {
                        return controller.selectedProduct != null
                            ? Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(left: 0.r),
                                      child: InkWell(
                                        onTap: outOfStock == false
                                            ? () async {
                                                final memberController = Get
                                                    .find<MemberController>();
                                                if (memberController
                                                            .member?.userId ==
                                                        null ||
                                                    memberController.member ==
                                                        null) {
                                                  Get.to(() =>
                                                      const NewLoginPage(
                                                          loginpage: true));
                                                  return;
                                                }

                                                if (controller
                                                        .selectedProduct !=
                                                    null) {
                                                  // await overLoading(
                                                  //   () async {
                                                  //     await controller
                                                  //         .buyProduct(
                                                  //       product: controller
                                                  //           .selectedProduct!,
                                                  //       onError: (msg) {
                                                  //         throw Exception(msg);
                                                  //       },
                                                  //       onSuccess: () {},
                                                  //     );

                                                  //     final CartController
                                                  //         cartController =
                                                  //         Get.find();
                                                  //     final result =
                                                  //         await cartController
                                                  //             .checkBeforeOrderConfirmation(
                                                  //       isBuyNow: true,
                                                  //       onError: (msg) {
                                                  //         throw Exception(msg);
                                                  //       },
                                                  //     );

                                                  //     if (result ==
                                                  //         OrderValidationResult
                                                  //             .missingAddress) {
                                                  //       Get.to(() =>
                                                  //           const AddressPage(
                                                  //               isAddChange:
                                                  //                   true,
                                                  //               showtitle:
                                                  //                   true));
                                                  //     } else if (result ==
                                                  //         OrderValidationResult
                                                  //             .missingEmail) {
                                                  //       Get.to(() =>
                                                  //           const ProfileEditScreen());
                                                  //     } else if (result ==
                                                  //         OrderValidationResult
                                                  //             .success) {
                                                  //       Get.to(() =>
                                                  //           const OrderFlowPage(
                                                  //               isBuyNow:
                                                  //                   true));
                                                  //     }
                                                  //   }(),
                                                  // );

                                                  await overLoading(() async {
                                                    await controller.buyProduct(
                                                      product: controller
                                                          .selectedProduct!,
                                                      onError: (msg) {
                                                        Get.snackbar(
                                                            "Error", msg);
                                                        throw Exception(
                                                            msg); // Only if you want to stop execution
                                                      },
                                                      onSuccess: () {},
                                                    );

                                                    final CartController
                                                        cartController =
                                                        Get.find();
                                                    final result =
                                                        await cartController
                                                            .checkBeforeOrderConfirmation(
                                                      isBuyNow: true,
                                                      onError: (msg) {
                                                        // Get.snackbar(
                                                        //     "Validation Error",
                                                        //     msg);
                                                        // Don't throw here if you want smooth flow
                                                      },
                                                    );

                                                    if (result ==
                                                        OrderValidationResult
                                                            .missingAddress) {
                                                      Get.to(() => AddressPage( isAddChange:true,
                                                        
                                                          onProceed: () {
                                                            Get.to(() =>
                                                                const OrderFlowPage(
                                                                  isBuyNow:
                                                                      true,
                                                                ));
                                                          },
                                                         
                                                          showtitle: true));
                                                    } else if (result ==
                                                        OrderValidationResult
                                                            .missingEmail) {
                                                      Get.to(() =>
                                                          const ProfileEditScreen());
                                                    } else if (result ==
                                                        OrderValidationResult
                                                            .success) {
                                                      Get.to(() =>
                                                          const OrderFlowPage(
                                                              isBuyNow: true));
                                                    }
                                                  });
                                                }
                                              }
                                            : null,
                                        child: Container(
                                          height: 50,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: outOfStock
                                                ? (Theme.of(context)
                                                            .brightness ==
                                                        Brightness.light
                                                    ? const Color(0XFFCAC4D0)
                                                    : const Color(0XFF49454F))
                                                : (Theme.of(context)
                                                            .brightness ==
                                                        Brightness.light
                                                    ? ColorConstantsThemeT2
                                                        .primaryColor
                                                    : ColorConstantsdarkThemeT2
                                                        .primaryColor),
                                            border: Border.all(
                                              color: outOfStock
                                                  ? (Theme.of(context)
                                                              .brightness ==
                                                          Brightness.light
                                                      ? const Color(0XFFCAC4D0)
                                                      : const Color(0XFF49454F))
                                                  : (Theme.of(context)
                                                              .brightness ==
                                                          Brightness.light
                                                      ? ColorConstantsThemeT2
                                                          .primaryColor
                                                      : ColorConstantsdarkThemeT2
                                                          .primaryColor),
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(12.r),
                                          ),
                                          child: Text(
                                            outOfStock
                                                ? "OUT OF STOCK"
                                                : "Buy Now",
                                            style: TextStyle(
                                              color: outOfStock
                                                  ? (Theme.of(context)
                                                              .brightness ==
                                                          Brightness.light
                                                      ? const Color(0xFF79747E)
                                                      : const Color(0xFF79747E))
                                                  : (Theme.of(context)
                                                              .brightness ==
                                                          Brightness.dark
                                                      ? ColorConstantsThemeT2
                                                          .textColor
                                                      : ColorConstantsdarkThemeT2
                                                          .textColor),
                                              fontWeight: outOfStock
                                                  ? outOfStockWeight
                                                  : FontWeight.w600,
                                              fontSize: 14.r,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 16,
                                  ),
                                  Obx(() {
                                    final selectedPriceID =
                                        controller.selectedPrize?.priceID;

                                    final alreadyInCart = selectedPriceID !=
                                            null &&
                                        cartController.getCartItems.any(
                                            (item) =>
                                                item.priceId ==
                                                selectedPriceID);

                                    if (alreadyInCart &&
                                        showAddToCartButton.value) {
                                      showAddToCartButton.value = false;
                                    }

                                    if (showAddToCartButton.value) {
                                      return SizedBox(
                                        width: 50.r,
                                        child: Padding(
                                          padding: EdgeInsets.only(left: 0.r),
                                          child: InkWell(
                                            onTap: outOfStock
                                                ? null
                                                : () {
                                                    if (controller
                                                                .selectedProduct !=
                                                            null &&
                                                        controller
                                                                .selectedPrize !=
                                                            null) {
                                                      controller.setProduct(
                                                        product: controller
                                                            .selectedProduct!,
                                                        onError: (msg) =>
                                                            overlaySnackBar(
                                                                message: msg,
                                                                error: true),
                                                        onItemAdded: (msg) {
                                                          showAddToCartButton
                                                              .value = false;
                                                          overlaySnackBar(
                                                              message: msg);
                                                          controller.update();
                                                        },
                                                      );
                                                    }
                                                  },
                                            child: Container(
                                              height: 50,
                                              margin: const EdgeInsets.only(
                                                  left: 5, right: 5),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 12,
                                                      horizontal: 12),
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: outOfStock
                                                      ? (Theme.of(context)
                                                                  .brightness ==
                                                              Brightness.light
                                                          ? const Color(
                                                              0xFFCAC4D0)
                                                          : const Color(
                                                              0xFF49454F))
                                                      : Theme.of(context)
                                                                  .brightness ==
                                                              Brightness.light
                                                          ? ColorConstantsThemeT2
                                                              .primaryColor
                                                          : ColorConstantsdarkThemeT2
                                                              .primaryColor,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: SvgPicture.asset(
                                                height: 24.h,
                                                "lib/assets/icons/professional/shopping_cart.svg",
                                                colorFilter: ColorFilter.mode(
                                                  outOfStock
                                                      ? (Theme.of(context)
                                                                  .brightness ==
                                                              Brightness.light
                                                          ? const Color(
                                                              0xFFCAC4D0)
                                                          : const Color(
                                                              0xFF49454F))
                                                      : Theme.of(context)
                                                                  .brightness ==
                                                              Brightness.light
                                                          ? ColorConstantsThemeT2
                                                              .primaryColor
                                                          : ColorConstantsdarkThemeT2
                                                              .primaryColor,
                                                  BlendMode.srcIn,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    } else {
                                      return addorSubWidget();
                                    }
                                  })
                                ],
                              )
                            : shimmerElement();
                      })),
            )
          ],
        ),
      ),
    );
  }
}
