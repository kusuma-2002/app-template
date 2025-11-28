import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/templates/luxe/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/luxe/pages/cart/pages/order_confirmation_screen.dart';
import 'package:new_big_boss/templates/luxe/pages/product_details/pages/product_image_page.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/cart_controller.dart';
import '../../../../controller/member_controller.dart';
import '../../../../controller/product_details_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../helper/google_analytics.dart';
import '../../../../models/product_model.dart';
import '../../../../models/product_preview_model.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../address/address_page.dart';
import '../address/pages/pageview.dart';
import '../address/pages/save_address_page.dart';
import '../cart/cart_page.dart';
import '../profile/account_page.dart';
import '../profile/pages/edit_profile_page.dart';
import 'widgets/product_price.dart';
import 'pages/similar_products.dart';

class ProductDetailsPage extends StatelessWidget {
  final ProductPreviewModel? proPreview;
  final ProductModel? product;

  const ProductDetailsPage({
    super.key,
    required this.proPreview,
    this.product,
  });

  @override
  Widget build(BuildContext context) {
    final bool outOfStock = product != null
        ? product!.prices.firstWhereOrNull((price) => price.stock > 0) == null
        : proPreview!.stock == 0
            ? true
            : false;
    CartController cartController = Get.find();

    final RxBool showFullDescription = false.obs;
    final RxBool showFullParameters = false.obs;

    final controllerTag =
        (product != null ? product!.productID : proPreview!.productID)
            .toString();
    final controller = Get.put(ProductDetailsController(), tag: controllerTag);

    Future.delayed(
      const Duration(milliseconds: 100),
      () => controller.setAvailable = !outOfStock,
    );

    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewItem, {
      "productID": product != null ? product!.productID : proPreview!.productID
    });

    CustomLogger.info("<<<<<<<  checking the product $product  >>>>>>>>>");
    controller.selectedProduct = product;

    CustomLogger.info(
        "<<<<<<<  checking the product ${controller.selectedProduct}  >>>>>>>>>");

    controller.getProduct(
      productID: product != null ? product!.productID : proPreview!.productID,
      onError: (msg) => overlaySnackBar(message: msg, error: true),
    );

    Future<void> overLoading(Future<dynamic> future) async {
      await Get.showOverlay(
        opacity: 0.3,
        loadingWidget: customLoading(),
        asyncFunction: () async {
          await future;
        },
      );
    }

    return WillPopScope(
      onWillPop: () async {
        Get.delete<ProductDetailsController>(tag: controllerTag);
        return true;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT3.backgroundBoxColor
            : ColorConstantsdarkThemeT3.backgroundBoxColor,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.only(left: 10.w, bottom: 5.h, right: 7.w),
                      child: IconButton(
                        onPressed: Get.back,
                        icon: SvgPicture.asset(
                          width: 17.w,
                          height: 17.h,
                          "lib/assets/icons/luxe/arrow_back.svg",
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 6.h),
                        child: Text(
                          product != null
                              ? product!.productName
                              : proPreview!.productName,
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                          textAlign: TextAlign.start,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    Stack(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 20.w, bottom: 5.h),
                          child: IconButton(
                            onPressed: () {
                              Get.to(() => const CartPage(
                                  showBackButton: true, fromBottomNav: false));
                            },
                            icon: SvgPicture.asset(
                              "lib/assets/icons/luxe/shopping_cart.svg",
                              height: 20.h,
                              width: 20.w,
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT3.textColor
                                  : ColorConstantsdarkThemeT3.textColor,
                            ),
                          ),
                        ),
                        Obx(() {
                          final count = cartController.totalItems();
                          if (count > 0) {
                            return Positioned(
                              right: 24.w,
                              top: 2.h,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.deleteIconColor
                                      : ColorConstantsdarkThemeT3
                                          .deleteIconColor,
                                  shape: BoxShape.circle,
                                ),
                                constraints: BoxConstraints(
                                  minWidth: 20.w,
                                  minHeight: 20.h,
                                ),
                                child: Center(
                                  child: Text(
                                    '$count',
                                    style: TextStyle(
                                      fontFamily: "Lato",
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3
                                              .backgroundBoxColor
                                          : ColorConstantsdarkThemeT3.textColor,
                                      fontSize: 10.r,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: 6.h,
                ),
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

                    return SizedBox(
                      height: 290.h,
                      width: double.infinity,
                      child: PageView.builder(
                        itemCount: images.length,
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(25.r),
                              bottomRight: Radius.circular(25.r),
                            ),
                            child: outOfStock
                                ? ColorFiltered(
                                    colorFilter: ColorFilter.mode(
                                      Colors.grey.withOpacity(0.9),
                                      BlendMode.saturation,
                                    ),
                                    child: Image.network(
                                      images[index].imageName,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: 290.h,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(Icons.broken_image),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: () => Get.to(() => ProductImagepage(
                                        imageUrl: images[index].imageName)),
                                    child: Image.network(
                                      images[index].imageName,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      alignment: Alignment.topCenter,
                                      height: 290.h,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(Icons.broken_image),
                                    ),
                                  ),
                          );
                        },
                      ),
                    );
                  },
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (outOfStock)
                        Container(
                          height: 40.h,
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(
                              vertical: 10.h, horizontal: 7.w),
                          padding: EdgeInsets.symmetric(vertical: 7.h),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? const Color(0XFFFFE8E6)
                                    : ColorConstantsdarkThemeT3.textColor,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Center(
                            child: Text(
                              "Out of stock",
                              style: TextStyle(
                                fontFamily: "Lato",
                                color: const Color(0xFFD32F2F),
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: 6.h),
                      GetBuilder<ProductDetailsController>(
                        id: 'pro-info',
                        tag: controllerTag,
                        builder: (_) {
                          return controller.selectedProduct != null
                              ? controller.selectedProduct!.prices.isEmpty
                                  ? const SizedBox()
                                  : ProductPriceWidget(
                                      proPreview: proPreview,
                                      outOfStock: outOfStock,
                                      product: controller.selectedProduct!,
                                    )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: List.generate(
                                    4,
                                    (_) => Padding(
                                      padding: EdgeInsets.only(
                                        left: 15.w,
                                        top: 10.h,
                                        bottom: 10.h,
                                      ),
                                      child: shimmerElement(),
                                    ),
                                  ),
                                );
                        },
                      ),
                      SizedBox(height: 16.h),
                      Padding(
                        padding: EdgeInsets.all(8.r),
                        child: Row(
                          children: [
                            Expanded(
                                child: InkWell(
                              onTap: outOfStock == false
                                  ? () async {
                                      final memberController =
                                          Get.find<MemberController>();

                                      // Check if user is logged in first
                                      if (memberController.member?.userId ==
                                              null ||
                                          memberController.member == null) {
                                        Get.to(() => const AccountPage());
                                        return;
                                      }

                                      // Check if product is available
                                      if (controller.selectedProduct == null) {
                                        overlaySnackBar(
                                            message:
                                                "Product information not loaded",
                                            error: true);
                                        return;
                                      }

                                      try {
                                        await overLoading(
                                          () async {
                                            // Add product to cart first
                                            await controller.buyProduct(
                                              product:
                                                  controller.selectedProduct!,
                                              onError: (msg) {
                                                throw Exception(msg);
                                              },
                                              onSuccess: () {},
                                            );

                                            // Then validate user information
                                            final CartController
                                                cartController = Get.find();
                                            final result = await cartController
                                                .checkBeforeOrderConfirmation(
                                              isBuyNow: true,
                                              onError: (msg) {
                                                // Parse error message to determine the issue
                                                final errorMsg =
                                                    msg.toLowerCase();
                                                if (errorMsg
                                                    .contains('email')) {
                                                  // Navigate to edit profile for missing email
                                                  Get.to(() =>
                                                      const EditProfilePage());
                                                  return;
                                                } else if (errorMsg
                                                    .contains('address')) {
                                                  // Navigate to address page for missing address
                                                  Get.to(() => AddressPage(
                                                      isBuyNow: true,
                                                      onProceed: () {
                                                        Get.to(() =>
                                                            const OrderFlowPage(
                                                              isBuyNow: true,
                                                            ));
                                                      },
                                                      isAddChange: true,
                                                      showtitle: true));
                                                  return;
                                                } else {
                                                  // Other errors
                                                  throw Exception(msg);
                                                }
                                              },
                                            );

                                            // Handle validation results based on enum
                                            if (result ==
                                                OrderValidationResult
                                                    .missingEmail) {
                                              Get.to(() =>
                                                  const EditProfilePage());
                                            } else if (result ==
                                                OrderValidationResult
                                                    .missingAddress) {
                                              Get.to(() => AddressPage(
                                                  isBuyNow: true,
                                                  onProceed: () {
                                                    Get.to(() =>
                                                        const OrderFlowPage(
                                                          isBuyNow: true,
                                                        ));
                                                  },
                                                  isAddChange: true,
                                                  showtitle: true));
                                            } else if (result ==
                                                OrderValidationResult.success) {
                                              Get.to(() => const OrderFlowPage(
                                                  isBuyNow: true));
                                            }
                                          }(),
                                        );
                                      } catch (e) {
                                        // Final error handling - check error message and redirect appropriately
                                        final errorMsg =
                                            e.toString().toLowerCase();
                                        if (errorMsg.contains('email')) {
                                          Get.to(() => const EditProfilePage());
                                        } else if (errorMsg
                                            .contains('address')) {
                                          Get.to(() => SaveAddressPage(
                                              pageContext: context));
                                        } else {
                                          overlaySnackBar(
                                              message:
                                                  "Failed to process order: ${e.toString()}",
                                              error: true);
                                        }
                                      }
                                    }
                                  : null,
                              child: Container(
                                height: 48.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: outOfStock
                                      ? Colors.grey
                                      : (Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.primaryColor
                                          : ColorConstantsdarkThemeT3
                                              .primaryColor),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Text(
                                  "Buy now",
                                  style: TextStyle(
                                    fontFamily: "Lato",
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? ColorConstantsThemeT3
                                            .backgroundBoxColor
                                        : ColorConstantsdarkThemeT3
                                            .backgroundBoxColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ),
                            )),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: InkWell(
                                onTap: outOfStock
                                    ? null
                                    : () {
                                        controller.setProduct(
                                          product: controller.selectedProduct!,
                                          onError: (msg) => overlaySnackBar(
                                              message: msg, error: true),
                                          onItemAdded: (msg) => overlaySnackBar(
                                              message: msg, error: false),
                                        );
                                      },
                                child: Container(
                                  height: 48.h,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: outOfStock
                                        ? Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT3
                                                .backgroundBoxColor
                                            : ColorConstantsdarkThemeT3
                                                .backgroundBoxColor
                                        : Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT3
                                                .backgroundBoxColor
                                            : ColorConstantsdarkThemeT3
                                                .backgroundBoxColor,
                                    border: Border.all(
                                      color: outOfStock
                                          ? Colors.grey
                                          : (Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? ColorConstantsdarkThemeT3
                                                  .primaryColor
                                              : ColorConstantsThemeT3
                                                  .primaryColor),
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Add to cart",
                                        style: TextStyle(
                                          fontFamily: "Lato",
                                          color: outOfStock
                                              ? Colors.grey
                                              : (Theme.of(context).brightness ==
                                                      Brightness.dark
                                                  ? ColorConstantsdarkThemeT3
                                                      .primaryColor
                                                  : ColorConstantsThemeT3
                                                      .primaryColor),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 20.h,
                          horizontal: 8.w,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "About this item :",
                              style: TextStyle(
                                fontFamily: "Lato",
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3.textColor,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            GetBuilder<ProductDetailsController>(
                              id: 'pro-info',
                              tag: controllerTag,
                              builder: (_) {
                                if (controller.selectedProduct != null) {
                                  final description = controller
                                          .selectedProduct!
                                          .description
                                          .isNotEmpty
                                      ? controller.selectedProduct!.description
                                      : 'N/A';

                                  return StatefulBuilder(
                                    builder: (context, setState) {
                                      const trimLines = 4;
                                      bool isExpanded =
                                          showFullDescription.value;

                                      final textSpan = TextSpan(
                                        text: description,
                                        style: TextStyle(
                                          fontFamily: "Lato",
                                          fontSize: 13.sp,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsThemeT3.textColor
                                              : ColorConstantsdarkThemeT3
                                                  .textColor,
                                        ),
                                      );

                                      final textPainter = TextPainter(
                                        text: textSpan,
                                        maxLines: trimLines,
                                        textDirection: TextDirection.ltr,
                                      )..layout(
                                          maxWidth: MediaQuery.of(context)
                                              .size
                                              .width);

                                      final isOverflowing =
                                          textPainter.didExceedMaxLines;

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Obx(() => Text(
                                                description,
                                                style: textSpan.style,
                                                maxLines:
                                                    showFullDescription.value
                                                        ? null
                                                        : trimLines,
                                                overflow: TextOverflow.fade,
                                                textAlign: TextAlign.justify,
                                              )),
                                          if (isOverflowing)
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: GestureDetector(
                                                onTap: () => showFullDescription
                                                    .toggle(),
                                                child: Obx(() => Text(
                                                      showFullDescription.value
                                                          ? 'Show less'
                                                          : 'Show more',
                                                      style: TextStyle(
                                                        color: Theme.of(context)
                                                                    .brightness ==
                                                                Brightness.light
                                                            ? ColorConstantsThemeT3
                                                                .subtextColor
                                                            : ColorConstantsdarkThemeT3
                                                                .textColor,
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                        decorationColor: Theme.of(
                                                                        context)
                                                                    .brightness ==
                                                                Brightness.light
                                                            ? ColorConstantsThemeT3
                                                                .subtextColor
                                                            : ColorConstantsdarkThemeT3
                                                                .textColor,
                                                        fontSize: 12.5.sp,
                                                      ),
                                                    )),
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  );
                                } else {
                                  return shimmerElement(
                                    width: double.maxFinite,
                                    height: 60.h,
                                  );
                                }
                              },
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              "Product details :",
                              style: TextStyle(
                                fontFamily: "Lato",
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.subtextColor
                                    : ColorConstantsdarkThemeT3.textColor,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            GetBuilder<ProductDetailsController>(
                              id: 'pro-info',
                              tag: controllerTag,
                              builder: (_) {
                                if (controller.selectedProduct != null) {
                                  return StatefulBuilder(
                                    builder: (context, setState) {
                                      final parameters = controller
                                              .selectedProduct!.parameters ??
                                          [];
                                      final totalParams = parameters.length;
                                      final itemsToShow =
                                          showFullParameters.value
                                              ? totalParams
                                              : min(3, totalParams);
                                      final showLoadMore = totalParams > 3;

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          parameters.isEmpty
                                              ? Text(
                                                  "N/A",
                                                  style: TextStyle(
                                                    fontFamily: "Lato",
                                                    fontWeight: FontWeight.w500,
                                                    color: Theme.of(context)
                                                                .brightness ==
                                                            Brightness.light
                                                        ? ColorConstantsThemeT3
                                                            .textColor
                                                        : ColorConstantsdarkThemeT3
                                                            .textColor,
                                                    letterSpacing: 0.2,
                                                    fontSize: 15.sp,
                                                  ),
                                                )
                                              : ListView.builder(
                                                  shrinkWrap: true,
                                                  physics:
                                                      const NeverScrollableScrollPhysics(),
                                                  itemCount: itemsToShow,
                                                  itemBuilder:
                                                      (context, index) {
                                                    final param =
                                                        parameters[index];
                                                    return Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              bottom: 8.0),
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
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  "Lato",
                                                              fontSize: 12.5.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: Theme.of(context)
                                                                          .brightness ==
                                                                      Brightness
                                                                          .light
                                                                  ? ColorConstantsThemeT3
                                                                      .textColor
                                                                  : ColorConstantsdarkThemeT3
                                                                      .textColor,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 8.0),
                                                          Expanded(
                                                            child: Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .center,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                SizedBox(
                                                                  width: 135.w,
                                                                  child: Text(
                                                                    "${param.parameterName ?? '-'} ",
                                                                    style:
                                                                        TextStyle(
                                                                      fontFamily:
                                                                          "Lato",
                                                                      fontSize:
                                                                          12.5.sp,
                                                                      height:
                                                                          1.35,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      letterSpacing:
                                                                          0.17,
                                                                      color: Theme.of(context).brightness ==
                                                                              Brightness
                                                                                  .light
                                                                          ? ColorConstantsThemeT3
                                                                              .textColor
                                                                          : ColorConstantsdarkThemeT3
                                                                              .textColor,
                                                                    ),
                                                                    softWrap:
                                                                        true,
                                                                  ),
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    param.parameterValue ??
                                                                        '-',
                                                                    style:
                                                                        TextStyle(
                                                                      fontFamily:
                                                                          "Lato",
                                                                      fontSize:
                                                                          12.5.sp,
                                                                      height:
                                                                          1.35,
                                                                      letterSpacing:
                                                                          0.17,
                                                                      color: Theme.of(context).brightness ==
                                                                              Brightness
                                                                                  .light
                                                                          ? ColorConstantsThemeT3
                                                                              .subtextColor
                                                                          : ColorConstantsdarkThemeT3
                                                                              .subtextColor,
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
                                              alignment: Alignment.centerRight,
                                              child: GestureDetector(
                                                onTap: () =>
                                                    showFullParameters.toggle(),
                                                child: Obx(() => Text(
                                                      showFullParameters.value
                                                          ? "Show less"
                                                          : "Show more",
                                                      style: TextStyle(
                                                        color: Theme.of(context)
                                                                    .brightness ==
                                                                Brightness.light
                                                            ? ColorConstantsThemeT3
                                                                .subtextColor
                                                            : ColorConstantsdarkThemeT3
                                                                .textColor,
                                                        fontSize: 14.0,
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                        decorationColor: Theme.of(
                                                                        context)
                                                                    .brightness ==
                                                                Brightness.light
                                                            ? ColorConstantsThemeT3
                                                                .subtextColor
                                                            : ColorConstantsdarkThemeT3
                                                                .textColor,
                                                      ),
                                                    )),
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  );
                                } else {
                                  return shimmerElement(
                                    width: double.maxFinite,
                                    height: 60.h,
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      SimilarProductsList(
                        proID: product != null
                            ? product!.productID
                            : proPreview!.productID,
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
