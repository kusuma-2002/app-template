import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/cart_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/modern/pages/address/address_page.dart';
import 'package:new_big_boss/templates/modern/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/modern/pages/product_details/pages/product_image_page.dart';
import 'package:new_big_boss/templates/modern/pages/profile/pages/edit_profile_page.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../controller/product_details_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../helper/google_analytics.dart';
import '../../../../models/product_model.dart';
import '../../../../models/product_preview_model.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import '../cart/pages/order_confirmation_screen.dart';
import 'widgets/product_price.dart';
import 'pages/similar_products.dart';

class ProductDetailsPage extends StatefulWidget {
  final ProductPreviewModel proPreview;
  final ProductModel? product;
  const ProductDetailsPage({super.key, required this.proPreview, this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  bool isDescriptionExpanded = false;
  bool isParametersExpanded = false;
  int _currentImageIndex = 0;
  late PageController _pageController;
  late ProductDetailsController controller;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    final controllerTag = (widget.product != null
            ? widget.product!.productID
            : widget.proPreview.productID)
        .toString();
    controller = Get.put(ProductDetailsController(), tag: controllerTag);

    final bool outOfStock = widget.proPreview.stock == 0 ? true : false;
    Future.delayed(const Duration(milliseconds: 100),
        () => controller.setAvailable = !outOfStock);

    GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.viewItem, {
      "productID": widget.product != null
          ? widget.product!.productID
          : widget.proPreview.productID
    });

    CustomLogger.info(
        "<<<<<<<  checking the product ${widget.product}  >>>>>>>>>");
    controller.selectedProduct = widget.product;

    controller.getProduct(
        productID: widget.product != null
            ? widget.product!.productID
            : widget.proPreview.productID,
        onError: (msg) => overlaySnackBar(message: msg, error: true));
  }

  @override
  void dispose() {
    _pageController.dispose();
    final controllerTag = (widget.product != null
            ? widget.product!.productID
            : widget.proPreview.productID)
        .toString();
    Get.delete<ProductDetailsController>(tag: controllerTag);
    super.dispose();
  }

  Future<void> validateBuyNow() async {
    final memberController = Get.find<MemberController>();
    final CartController cartController = Get.find();
    if (memberController.member?.userId == null ||
        memberController.member == null) {
      Get.to(() => const NewLoginPage());
      return;
    }
    final result = await cartController.checkBeforeOrderConfirmation(
        isBuyNow: true,
        onError: (msg) => overlaySnackBar(message: msg, error: true));
    if (result == OrderValidationResult.missingEmail) {
      Get.to(() => const EditProfilePage());
      return;
    }

    if (result == OrderValidationResult.missingAddress) {
      Get.to(() => const AddressPage(isAddChange: true, isBuyNow: true));
      return;
    }

    await controller.buyProduct(
        product: controller.selectedProduct!,
        onError: (msg) => overlaySnackBar(message: msg, error: true),
        onSuccess: () => Get.to(() => const OrderConfirmPage(isBuyNow: true)));
  }

  @override
  Widget build(BuildContext context) {
    final bool outOfStock = widget.proPreview.stock == 0 ? true : false;
    final controllerTag = (widget.product != null
            ? widget.product!.productID
            : widget.proPreview.productID)
        .toString();

    return WillPopScope(
      onWillPop: () async {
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
                                        imageName: widget.proPreview.imageName)
                                  ];

                            return SizedBox(
                              height: 290.h,
                              width: double.infinity,
                              child: Stack(
                                children: [
                                  PageView.builder(
                                    controller: _pageController,
                                    itemCount: images.length,
                                    onPageChanged: (index) {
                                      setState(() {
                                        _currentImageIndex = index;
                                      });
                                    },
                                    itemBuilder: (context, index) {
                                      return outOfStock
                                          ? ColorFiltered(
                                              colorFilter: ColorFilter.mode(
                                                Colors.grey.withOpacity(0.9),
                                                BlendMode.saturation,
                                              ),
                                              child: SizedBox(
                                                height: 290.h,
                                                width: double.infinity,
                                                child: ClipRRect(
                                                  child: OverflowBox(
                                                    alignment:
                                                        Alignment.topCenter,
                                                    child: Image.network(
                                                      images[index].imageName,
                                                      fit: BoxFit.cover,
                                                      alignment:
                                                          Alignment.topCenter,
                                                      width: double.infinity,
                                                      height: 290.h,
                                                      errorBuilder: (context,
                                                              error,
                                                              stackTrace) =>
                                                          const Icon(Icons
                                                              .broken_image),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          :
                                          // Image.network(
                                          //     images[index].imageName,
                                          //     fit: BoxFit.cover,
                                          //     width: double.infinity,
                                          //     height: 290.h,
                                          //     errorBuilder: (context, error,
                                          //             stackTrace) =>
                                          //         const Icon(
                                          //             Icons.broken_image),
                                          //   );
                                          GestureDetector(
                                              onTap: () => Get.to(() =>
                                                  ProductImagepage(
                                                      imageUrl: images[index]
                                                          .imageName)),
                                              child: SizedBox(
                                                height: 290.h,
                                                width: double.infinity,
                                                child: ClipRect(
                                                  child: OverflowBox(
                                                    alignment:
                                                        Alignment.topCenter,
                                                    child: Image.network(
                                                      images[index].imageName,
                                                      alignment:
                                                          Alignment.topCenter,
                                                      width: double.infinity,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (context,
                                                              error,
                                                              stackTrace) =>
                                                          const Icon(Icons
                                                              .broken_image),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                    },
                                  ),
                                  if (images.length > 1)
                                    Positioned(
                                      bottom: 20.h,
                                      left: 0,
                                      right: 0,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: List.generate(
                                          images.length,
                                          (index) => Container(
                                            width: _currentImageIndex == index
                                                ? 20.w
                                                : 8.w,
                                            height: 8.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 3.w),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                              color: _currentImageIndex == index
                                                  ? Theme.of(context)
                                                              .brightness ==
                                                          Brightness.light
                                                      ? ColorConstantsTheme
                                                          .primaryColor
                                                      : ColorConstantsdarkTheme
                                                          .primaryColor
                                                  : Colors.grey
                                                      .withOpacity(0.5),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                        // Positioned(
                        //   top: 16.h,
                        //   left: 12.w,
                        //   child: IconButton(
                        //     onPressed: Get.back,
                        //     icon: SvgPicture.asset(
                        //       "lib/assets/icons/modern/arrow-left.svg",
                        //     ),
                        //   ),
                        // ),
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
                                "lib/assets/icons/modern/arrow-left.svg",
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.textColor
                                    : ColorConstantsdarkTheme.textColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    outOfStock
                        ? Container(
                            width: double.maxFinite,
                            padding: EdgeInsets.all(10.r),
                            margin: EdgeInsets.symmetric(
                                horizontal: 12.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Center(
                                        child: Text(
                                          "Out of Stock - But Not for Long!",
                                          style: TextStyle(
                                            color: const Color.fromARGB(
                                                255, 184, 152, 152),
                                            fontWeight: FontWeight.w600,
                                            fontFamily: "Plus Jakarta Sans",
                                            fontSize: 14.r,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 4.r),
                                      Text(
                                        "This popular item is temporarily unavailable but will be back soon.",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          letterSpacing: 0.5,
                                          color: const Color.fromRGBO(
                                              238, 77, 77, 1),
                                          fontWeight: FontWeight.w400,
                                          fontFamily: "Plus Jakarta Sans",
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GetBuilder<ProductDetailsController>(
                              id: 'pro-info',
                              tag: controllerTag,
                              builder: (_) {
                                return ProductPriceWidget(
                                    proPreview: widget.proPreview,
                                    product: controller.selectedProduct);
                              }),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Product Description",
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium!
                                        .copyWith(
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.2.r,
                                            fontSize: 15.r)),
                                GetBuilder<ProductDetailsController>(
                                    id: 'pro-info',
                                    tag: controllerTag,
                                    builder: (_) {
                                      if (controller.selectedProduct == null) {
                                        return shimmerElement(
                                            width: double.maxFinite,
                                            height: 60.r);
                                      }

                                      final description = controller
                                                  .selectedProduct
                                                  ?.description !=
                                              ""
                                          ? controller
                                              .selectedProduct?.description
                                          : 'N/A';
                                      const trimLines = 4;

                                      final textSpan = TextSpan(
                                        text: description,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontSize: 14.sp,
                                              height: 1.35.r,
                                              letterSpacing: 0.17.r,
                                              color: Theme.of(context)
                                                          .brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsTheme
                                                      .greyColor
                                                  : ColorConstantsdarkTheme
                                                      .greyColor,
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
                                          Text(
                                            description!,
                                            style: textSpan.style,
                                            maxLines: isDescriptionExpanded
                                                ? null
                                                : trimLines,
                                            overflow: isDescriptionExpanded
                                                ? TextOverflow.visible
                                                : TextOverflow.ellipsis,
                                            textAlign: TextAlign.justify,
                                          ),
                                          if (isOverflowing)
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: GestureDetector(
                                                onTap: () => setState(() =>
                                                    isDescriptionExpanded =
                                                        !isDescriptionExpanded),
                                                child: Text(
                                                  isDescriptionExpanded
                                                      ? 'Read less'
                                                      : 'Read more',
                                                  style: TextStyle(
                                                    color: Theme.of(context)
                                                                .brightness ==
                                                            Brightness.light
                                                        ? ColorConstantsTheme
                                                            .primaryColor
                                                        : ColorConstantsdarkTheme
                                                            .primaryColor,
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor: Theme.of(
                                                                    context)
                                                                .brightness ==
                                                            Brightness.light
                                                        ? ColorConstantsTheme
                                                            .primaryColor
                                                        : ColorConstantsdarkTheme
                                                            .primaryColor,
                                                    fontSize: 14.sp,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          SizedBox(height: 10.r),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text("Product Details",
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium!
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          letterSpacing: 0.2.r,
                                                          fontSize: 15.r)),
                                              const SizedBox(height: 2),
                                              _buildProductParameters(context),
                                            ],
                                          ),
                                        ],
                                      );
                                    }),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 5.h,
                          ),
                          Divider(
                            color: Theme.of(context).brightness ==
                                    Brightness.light
                                ? ColorConstantsTheme.textColor.withOpacity(0.1)
                                : ColorConstantsdarkTheme.textColor,
                            thickness: 1,
                            height: 16.h,
                          ),
                          SizedBox(
                            height: 5.h,
                          ),
                          SimilarProductsList(
                            proID: widget.product != null
                                ? widget.product!.productID
                                : widget.proPreview.productID,
                            // categoryID: widget.product != null
                            //     ? widget.product!.category
                            //     : widget.proPreview!.category,
                          ),
                          if (!outOfStock) SizedBox(height: 100.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!outOfStock)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20.r),
                          topRight: Radius.circular(20.r)),
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.backgroundBoxColor
                          : ColorConstantsdarkTheme.backgroundBoxColor,
                      border: Border(
                          top: BorderSide(
                              width: 1.r,
                              color: const Color.fromRGBO(0, 0, 0, 0.2)))),

                  // buttons
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            if (!outOfStock) {
                              overlayLoading(validateBuyNow());
                            }
                          },
                          child: Container(
                            height: 60.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.backgroundBoxColor
                                  : ColorConstantsdarkTheme.backgroundBoxColor,
                              border: Border.all(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              outOfStock ? "Out of Stock" : "Buy Now",
                              style: TextStyle(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 6.w,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            controller.setProduct(
                              product: controller.selectedProduct!,
                              onError: (msg) =>
                                  overlaySnackBar(message: msg, error: true),
                              onItemAdded: (msg) =>
                                  overlaySnackBar(message: msg, error: false),
                            );
                          },
                          child: Container(
                            height: 60.h,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? ColorConstantsdarkTheme.primaryColor
                                  : ColorConstantsTheme.primaryColor,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Add To Cart",
                                  style: TextStyle(
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? ColorConstantsTheme.textColor
                                        : ColorConstantsdarkTheme.textColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.r,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                SvgPicture.asset(
                                  "lib/assets/icons/modern/shopping-cart.svg",
                                  colorFilter: ColorFilter.mode(
                                      Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
                                      BlendMode.srcIn),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildProductParameters(BuildContext context) {
    if (controller.selectedProduct == null ||
        controller.selectedProduct!.parameters == null ||
        controller.selectedProduct!.parameters!.isEmpty) {
      return Text("N/A",
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2.r,
              fontSize: 15.r));
    }

    final totalParams = controller.selectedProduct!.parameters!.length;
    final itemsToShow =
        isParametersExpanded ? totalParams : min(3, totalParams);
    final showLoadMore = totalParams > 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: itemsToShow,
          itemBuilder: (context, index) {
            final param = controller.selectedProduct!.parameters![index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "•",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 12.5.r,
                          fontWeight: FontWeight.bold,
                          height: 1.35.r,
                          letterSpacing: 0.17.r,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.greyColor
                                  : ColorConstantsdarkTheme.greyColor,
                        ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 135.w,
                          child: Text(
                            "${param.parameterName ?? '-'} ",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 12.5.sp,
                                  height: 1.35.h,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.17.r,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsTheme.textColor
                                      : ColorConstantsdarkTheme.textColor,
                                ),
                            softWrap: true,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            param.parameterValue ?? '-',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 12.5.sp,
                                      height: 1.35.r,
                                      letterSpacing: 0.17.r,
                                      color: Theme.of(context).brightness ==
                                              Brightness.light
                                          ? ColorConstantsTheme.textColor
                                          : ColorConstantsdarkTheme.textColor,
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
              onTap: () {
                setState(() {
                  isParametersExpanded = !isParametersExpanded;
                });
              },
              child: Text(
                isParametersExpanded ? "Read less" : "Read more",
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.primaryColor
                      : ColorConstantsdarkTheme.primaryColor,
                  fontSize: 14.sp,
                  decoration: TextDecoration.underline,
                  decorationColor:
                      Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.primaryColor
                          : ColorConstantsdarkTheme.primaryColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
