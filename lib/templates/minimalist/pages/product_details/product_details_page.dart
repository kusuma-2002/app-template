/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The `ProductDetailsPage` displays detailed information about a product, including its images, name, brand, price, and description.
/// It supports dynamic updates using GetX, shows loading placeholders when necessary, and offers options to add the product to the cart or buy it immediately.
/// The page also suggests similar products at the bottom.

/// Modifications:
///
///

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/pages/cart/pages/order_confirm_page.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/product_details_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../helper/google_analytics.dart';
import '../../../../models/product_model.dart';
import '../../../../models/product_preview_model.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import '../background_screen.dart';
import '../cart/pages/order_confirm_page.dart';
import 'widgets/pick_similar_products.dart';
import 'widgets/product_images_widget.dart';
import 'widgets/product_info_widget.dart';
import 'widgets/product_price_widget.dart';

class ProductDetailsPage extends StatelessWidget {
  final ProductPreviewModel? proPreview;
  final ProductModel? product;
  const ProductDetailsPage({super.key, required this.proPreview, this.product});
  @override
  Widget build(BuildContext context) {
    final controllerTag =
        (product != null ? product!.productID : proPreview!.productID)
            .toString();
    final controller = Get.put(ProductDetailsController(), tag: controllerTag);

    Future.delayed(const Duration(milliseconds: 100),
        () => controller.setAvailable = true);
    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewItem, {
      "productID": product != null ? product!.productID : proPreview!.productID
    });

    CustomLogger.info("<<<<<<<  checking the product $product  >>>>>>>>>");
    controller.selectedProduct = product;

    CustomLogger.info(
        "<<<<<<<  checking the product ${controller.selectedProduct}  >>>>>>>>>");

    CustomLogger.info("<<<<<<<  checking the details $proPreview  >>>>>>>>>");

    CustomLogger.info(
        "<<<<<<<  checking the details ${proPreview!.productID} >>>>>>>>>");

    controller.getProduct(
        productID: product != null ? product!.productID : proPreview!.productID,
        onError: (msg) => overlaySnackBar(message: msg, error: true));

    bool isExpanded = false;

    return WillPopScope(
        onWillPop: () async {
          Get.delete<ProductDetailsController>(tag: controllerTag);
          return true;
        },
        child: Backgroundscreen(
          page: Scaffold(
            body: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GetBuilder<ProductDetailsController>(
                          id: 'pro-info',
                          tag: controllerTag,
                          builder: (_) {
                            return ProductImagesWidget(
                                images: controller.selectedProduct != null
                                    ? controller.selectedProduct!.images
                                    : [
                                        ProductImages(
                                            imageID: 0,
                                            imageName: proPreview!.imageName)
                                      ]);
                          }),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 6.r),
                            ProductInfoWidget(
                              brand: product != null
                                  ? product!.brand
                                  : proPreview!.brand,
                              productName: product != null
                                  ? product!.productName
                                  : proPreview!.productName,
                            ),
                            Obx(() => !controller.isAvailable
                                ? const SizedBox()
                                : GetBuilder<ProductDetailsController>(
                                    id: 'pro-info',
                                    tag: controllerTag,
                                    builder: (_) {
                                      return controller.selectedProduct != null
                                          ? ProductPriceWidget(
                                              proPreview: proPreview,
                                              product:
                                                  controller.selectedProduct!)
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
                                                      child:
                                                          shimmerElement())));
                                    })),
                            Obx(() => !controller.isAvailable
                                ? Container(
                                    width: double.maxFinite,
                                    padding: EdgeInsets.all(10.r),
                                    margin:
                                        EdgeInsets.symmetric(vertical: 20.r),
                                    decoration: BoxDecoration(
                                      // color: ColorConstants.primaryColor,
                                      //     .withOpacity(0.2),{kusuma}
                                      // color: ColorConstants.bigTextColor,
                                      borderRadius: BorderRadius.circular(10.r),
                                      border: Border.all(
                                          color: ColorConstants.primaryColor,
                                          // color: ColorConstants.bigTextColor,
                                          width: 1.r),
                                    ),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                            "lib/assets/icons/minimalist/About.svg",
                                            width: 20.r,
                                            height: 20.r,
                                            colorFilter: ColorFilter.mode(
                                                ColorConstants.primaryTextColor,
                                                // ColorConstants.bigTextColor,
                                                BlendMode.srcIn)),
                                        const SizedBox(width: 10),
                                        Text("Currently item is out of stock",
                                            style: TextStyle(
                                                color: ColorConstants
                                                    .primaryTextColor,
                                                // ColorConstants.primaryColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12.r))
                                      ],
                                    ),
                                  )
                                : Padding(
                                    padding: EdgeInsets.only(
                                        top: 7.r,
                                        bottom: 5.r,
                                        left: 10.r,
                                        right: 10.r),
                                    child: GetBuilder<ProductDetailsController>(
                                        id: 'pro-info',
                                        tag: controllerTag,
                                        builder: (_) {
                                          return controller.selectedProduct !=
                                                  null
                                              ? Row(
                                                  children: [
                                                    Expanded(
                                                        child: customOutlineButton(
                                                            isSmall: true,
                                                            text: "Add to cart",
                                                            onTap: () {
                                                              controller
                                                                  .setProduct(
                                                                product: controller
                                                                    .selectedProduct!,
                                                                onError: (msg) =>
                                                                    overlaySnackBar(
                                                                        message:
                                                                            msg,
                                                                        error:
                                                                            true),
                                                                onItemAdded: (msg) =>
                                                                    overlaySnackBar(
                                                                        message:
                                                                            msg),
                                                              );
                                                              CustomLogger.debug(
                                                                  controller
                                                                      .selectedProduct!
                                                                      .toJson());
                                                            },
                                                            outlineColor:
                                                                // ColorConstants
                                                                //     .bigTextColor
                                                                ColorConstants.primaryColor)),
                                                    SizedBox(width: 20.w),
                                                    Expanded(
                                                        child:
                                                            customElevatedButton(
                                                                isSmall: true,
                                                                text: "Buy Now",
                                                                textColor:
                                                                    ColorConstants
                                                                        .buttonTextcolor, //{kusuma}
                                                                backColor:
                                                                    ColorConstants
                                                                        .buttonBackColor,
                                                                onTap: () => controller.buyProduct(
                                                                    product: controller
                                                                        .selectedProduct!,
                                                                    onError: (msg) => overlaySnackBar(
                                                                        message:
                                                                            msg,
                                                                        error:
                                                                            true),
                                                                    onSuccess: () =>
                                                                        Get.to(() =>
                                                                            const OrderConfirmPage(isBuyNow: true))))),
                                                  ],
                                                )
                                              : Row(children: [
                                                  Expanded(
                                                      child: shimmerElement(
                                                          height: 40.r)),
                                                  SizedBox(width: 10.r),
                                                  Expanded(
                                                      child: shimmerElement(
                                                          height: 40.r))
                                                ]);
                                        }),
                                  )),
                            Obx(() => !controller.isAvailable
                                ? const SizedBox()
                                : Padding(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 10.r, horizontal: 8.r),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding:
                                              EdgeInsets.only(bottom: 14.r),
                                          child: Divider(
                                              height: 3.r,
                                              color: Colors.grey.shade400),
                                        ),
                                        Text("PRODUCT DESCRIPTION",
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium!
                                                .copyWith(
                                                    color: ColorConstants
                                                        .bigTextColor, //{kusuma}
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 0.2.r,
                                                    fontSize: 15.r)),
                                        const SizedBox(height: 8),
                                        GetBuilder<ProductDetailsController>(
                                            id: 'pro-info',
                                            tag: controllerTag,
                                            builder: (_) {
                                              return controller
                                                          .selectedProduct !=
                                                      null
                                                  ? Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        StatefulBuilder(
                                                          builder: (context,
                                                              setState) {
                                                            final description = controller
                                                                        .selectedProduct
                                                                        ?.description !=
                                                                    ""
                                                                ? controller
                                                                    .selectedProduct
                                                                    ?.description
                                                                : 'N/A';
                                                            const trimLines = 4;

                                                            final textSpan =
                                                                TextSpan(
                                                              text: description,
                                                              style: Theme
                                                                      .of(
                                                                          context)
                                                                  .textTheme
                                                                  .bodySmall
                                                                  ?.copyWith(
                                                                      fontSize:
                                                                          12.5
                                                                              .r,
                                                                      height:
                                                                          1.35
                                                                              .r,
                                                                      letterSpacing:
                                                                          0.17
                                                                              .r,
                                                                      color: ColorConstants.isDark
                                                                          ? ColorConstants
                                                                              .textColor
                                                                          : ColorConstants
                                                                              .bigTextColor
                                                                      //  Colors
                                                                      //     .black,
                                                                      ),
                                                            );

                                                            final textPainter =
                                                                TextPainter(
                                                              text: textSpan,
                                                              maxLines:
                                                                  trimLines,
                                                              textDirection:
                                                                  TextDirection
                                                                      .ltr,
                                                            )..layout(
                                                                    maxWidth: MediaQuery.of(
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
                                                                  style: textSpan
                                                                      .style,
                                                                  maxLines:
                                                                      isExpanded
                                                                          ? null
                                                                          : trimLines,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .fade,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .justify,
                                                                ),
                                                                if (isOverflowing)
                                                                  Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerRight,
                                                                    child:
                                                                        GestureDetector(
                                                                      onTap: () =>
                                                                          setState(() =>
                                                                              isExpanded = !isExpanded),
                                                                      child:
                                                                          Text(
                                                                        isExpanded
                                                                            ? 'Show less'
                                                                            : 'Show more',
                                                                        style:
                                                                            TextStyle(
                                                                          color:
                                                                              // ColorConstants.bigTextColor,
                                                                              ColorConstants.primaryColor,
                                                                          decoration:
                                                                              TextDecoration.underline,
                                                                          decorationColor:
                                                                              // ColorConstants.bigTextColor,
                                                                              ColorConstants.primaryColor,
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
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  top: 15),
                                                          child: Divider(
                                                              height: 3.r,
                                                              color: Colors.grey
                                                                  .shade400),
                                                        ),
                                                        SizedBox(
                                                          height: 10.r,
                                                        ),
                                                        Text("PRODUCT DETAILS",
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .titleMedium!
                                                                .copyWith(
                                                                    color: ColorConstants
                                                                        .bigTextColor,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    letterSpacing:
                                                                        0.2.r,
                                                                    fontSize:
                                                                        15.r)),
                                                        SizedBox(
                                                          height: 10.r,
                                                        ),
                                                        StatefulBuilder(
                                                          builder: (context,
                                                              setState) {
                                                            final totalParams =
                                                                controller
                                                                    .selectedProduct!
                                                                    .parameters!
                                                                    .length;
                                                            final itemsToShow =
                                                                isExpanded
                                                                    ? totalParams
                                                                    : min(3,
                                                                        totalParams);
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
                                                                    ? Text(
                                                                        "N/A",
                                                                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                                                            color: ColorConstants
                                                                                .bigTextColor,
                                                                            fontWeight: FontWeight
                                                                                .w500,
                                                                            letterSpacing: 0.2
                                                                                .r,
                                                                            fontSize: 15
                                                                                .r))
                                                                    : ListView
                                                                        .builder(
                                                                        shrinkWrap:
                                                                            true,
                                                                        physics:
                                                                            const NeverScrollableScrollPhysics(),
                                                                        itemCount:
                                                                            itemsToShow,
                                                                        itemBuilder:
                                                                            (context,
                                                                                index) {
                                                                          final param = controller
                                                                              .selectedProduct!
                                                                              .parameters![index];
                                                                          return Padding(
                                                                            padding:
                                                                                const EdgeInsets.only(bottom: 8.0),
                                                                            child:
                                                                                Row(
                                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                Text(
                                                                                  "•",
                                                                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 12.5.r, fontWeight: FontWeight.bold, height: 1.35.r, letterSpacing: 0.17.r, color: ColorConstants.isDark ? ColorConstants.textColor : ColorConstants.bigTextColor
                                                                                      //  Colors.black,
                                                                                      ),
                                                                                ),
                                                                                const SizedBox(width: 8.0),
                                                                                Expanded(
                                                                                  child: Row(
                                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                      SizedBox(
                                                                                        width: 135.r,
                                                                                        child: Text(
                                                                                          "${param.parameterName ?? '-'} ",
                                                                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5.r, height: 1.35.r, fontWeight: FontWeight.bold, letterSpacing: 0.17.r, color: ColorConstants.isDark ? ColorConstants.textColor : ColorConstants.bigTextColor
                                                                                              // Colors.black,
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
                                                                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12.5.r, height: 1.35.r, letterSpacing: 0.17.r, color: ColorConstants.isDark ? ColorConstants.textColor : ColorConstants.bigTextColor
                                                                                              //  Colors.black,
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
                                                                    alignment:
                                                                        Alignment
                                                                            .centerRight,
                                                                    child:
                                                                        GestureDetector(
                                                                      onTap:
                                                                          () {
                                                                        setState(
                                                                            () {
                                                                          isExpanded =
                                                                              !isExpanded;
                                                                        });
                                                                      },
                                                                      child:
                                                                          Text(
                                                                        isExpanded
                                                                            ? "Show less"
                                                                            : "Show more",
                                                                        style:
                                                                            TextStyle(
                                                                          color:
                                                                              //  ColorConstants.bigTextColor,
                                                                              ColorConstants.primaryColor,
                                                                          fontSize:
                                                                              14.0,
                                                                          decoration:
                                                                              TextDecoration.underline,
                                                                          decorationColor:
                                                                              // ColorConstants.bigTextColor
                                                                              ColorConstants.primaryColor,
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
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 15),
                                          child: Divider(
                                              height: 3.r,
                                              color: Colors.grey.shade400),
                                        ),
                                      ],
                                    ),
                                  )),
                            SimilarProductsList(
                              proID: product != null
                                  ? product!.productID
                                  : proPreview!.productID,
                              // categoryID: product != null   ? product!.category : proPreview!.category,
                            ),
                            const SizedBox(height: 70),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ),
        ));
  }
}
