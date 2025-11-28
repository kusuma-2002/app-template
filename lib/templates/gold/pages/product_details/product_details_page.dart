import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:marquee/marquee.dart';
import 'package:new_big_boss/templates/gold/pages/product_details/pages/product_image_page.dart';
import 'package:new_big_boss/templates/gold/pages/product_details/widgets/prod_info_widget.dart';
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
import '../cart/pages/order_confirmation_screen.dart';
import 'pages/similar_products.dart';
import 'widgets/product_price.dart';

class ProductDetailsPage extends StatefulWidget {
  final ProductPreviewModel? proPreview;
  final ProductModel? product;
  const ProductDetailsPage({super.key, required this.proPreview, this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  late PageController pageController;
  final RxInt selectedImageIndex = 0.obs;
  final RxInt currentImageIndex = 0.obs; // Moved to class level
  late bool outOfStock;
  late CartController cartController;
  final RxBool showFullDescription = false.obs;
  late String controllerTag;
  late ProductDetailsController controller;
  final RxBool showAddToCartButton = true.obs;
  bool isExpanded = false;
  bool _isOverflowing = false;
  final double maxContainerWidth = 200.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOverflow());

    // Improved out-of-stock logic: check if any price variant has stock
    outOfStock = widget.product != null
        ? widget.product!.prices.firstWhereOrNull((price) => price.stock > 0) ==
            null
        : (widget.proPreview?.stock ?? 0) == 0;

    cartController = Get.find();
    controllerTag =
        (widget.product?.productID ?? widget.proPreview?.productID ?? 0)
            .toString();
    controller = Get.put(ProductDetailsController(), tag: controllerTag);
    pageController = PageController(initialPage: 0);

    Future.delayed(const Duration(milliseconds: 100), () {
      controller.setAvailable = !outOfStock;
      if (mounted) setState(() {});
    });

    // Google Analytics
    final productID = widget.product?.productID ?? widget.proPreview?.productID;
    if (productID != null) {
      GoogleAnalayticsClass.updateGoogleAnalaytics(
        StringConstants.viewItem,
        {"productID": productID},
      );
    }

    CustomLogger.info(
        "<<<<<<<  checking the product ${widget.product}  >>>>>>>>>");
    CustomLogger.info(
        "<<<<<<<  checking the product ${controller.selectedProduct}  >>>>>>>>>");
    CustomLogger.info(
        "<<<<<<<  checking the details ${widget.proPreview}  >>>>>>>>>");
    if (widget.proPreview?.productID != null) {
      CustomLogger.info(
          "<<<<<<<  checking the details ${widget.proPreview!.productID} >>>>>>>>>");
    }
    controller.selectedProduct = widget.product;

    final targetProductID =
        widget.product?.productID ?? widget.proPreview?.productID;
    if (targetProductID != null) {
      controller.getProduct(
        productID: targetProductID,
        onError: (msg) => overlaySnackBar(message: msg, error: true),
      );
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    Get.delete<ProductDetailsController>(tag: controllerTag);
    super.dispose();
  }

  void _checkOverflow() {
    final text = widget.product?.productName ??
        widget.proPreview?.productName ??
        'Product';
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          fontFamily: "Montserrat",
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: double.infinity);

    setState(() {
      _isOverflowing = textPainter.width > maxContainerWidth;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color outOfStockTextColor = const Color(0xFF9E9E9E);
    final textColor = outOfStock
        ? outOfStockTextColor
        : (Theme.of(context).brightness == Brightness.light
            ? Colors.black
            : Colors.white);

    Widget manageCart(bool isAdd) {
      return GestureDetector(
        onTap: outOfStock
            ? null
            : () {
                if (controller.selectedProduct?.prices?.isNotEmpty == true) {
                  cartController.changeCartItem(
                    priceId: controller.selectedProduct!.prices[0].priceID,
                    isAdd: isAdd,
                    showPopup: false,
                    onError: (msg) {
                      if (msg == "Quantity cannot be less than 1") {
                        cartController.removeItem(
                            controller.selectedProduct!.prices[0].priceID);
                      } else {
                        overlaySnackBar(message: msg, error: true);
                      }
                    },
                    onSuccess: (msg) {
                      if (msg == "Quantity cannot be less than 1") {
                        showAddToCartButton.value = true;
                      } else {
                        overlaySnackBar(message: msg);
                      }
                    },
                  );
                }
              },
        child: Icon(
          isAdd ? CupertinoIcons.add : CupertinoIcons.minus,
          size: 16.r,
          color: outOfStock
              ? outOfStockTextColor
              : (Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT4.primaryColorBottom
                  : ColorConstantsdarkThemeT4.primaryColorBottom),
        ),
      );
    }

    Widget addorSubWidget(int priceID) {
      // Only use Obx if product is IN STOCK
      Widget quantityDisplay = outOfStock
          ? Center(
              child: Text(
                "00",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: outOfStockTextColor,
                ),
              ),
            )
          : Obx(() {
              final cartItem = cartController.getCartItems
                  .firstWhereOrNull((item) => item.priceId == priceID);
              final quantity = cartItem?.stock ?? 1;
              return Center(
                child: Text(
                  "$quantity".padLeft(2, '0'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.textPrimary
                        : ColorConstantsdarkThemeT4.textPrimary,
                  ),
                ),
              );
            });

      return Row(
        children: [
          Container(
            width: 120.w,
            height: 53,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              gradient: outOfStock
                  ? null
                  : Theme.of(context).brightness==Brightness.light? LinearGradient(
                      begin: Alignment(-0.999, -0.017),
                      end: Alignment(0.999, 0.017),
                      stops: [0.2224, 0.9977],
                      colors: [
                        ColorConstantsThemeT4.outlinePrimary,
                        ColorConstantsThemeT4.outlineSecondary,
                      ],
                    ):LinearGradient(
                      begin: Alignment(-0.999, -0.017),
                      end: Alignment(0.999, 0.017),
                      stops: [0.2224, 0.9977],
                      colors: [
                        ColorConstantsdarkThemeT4.outlinePrimary,
                        ColorConstantsdarkThemeT4.outlineSecondary,
                      ],
                    ),
              color: outOfStock ? const Color(0xFFE0E0E0) : null,
            ),
            child: Container(
              margin: EdgeInsets.all(0.5),
              decoration: BoxDecoration(
                color: outOfStock
                    ? const Color(0xFFF5F5F5)
                    : Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.backgroundColor
                        : ColorConstantsdarkThemeT4.backgroundColor,
                borderRadius: BorderRadius.circular(19.5.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: outOfStock
                          ? null
                          : () {
                              final cartItem = cartController.getCartItems
                                  .firstWhereOrNull(
                                      (item) => item.priceId == priceID);
                              final currentQuantity = cartItem?.stock ?? 0;
                              if (currentQuantity <= 1) {
                                cartController.removeItem(priceID);
                                showAddToCartButton.value = true;
                              } else {
                                cartController.changeCartItem(
                                  priceId: priceID,
                                  isAdd: false,
                                  showPopup: false,
                                  onError: (msg) => overlaySnackBar(
                                      message: msg, error: true),
                                  onSuccess: (msg) =>
                                      overlaySnackBar(message: msg),
                                );
                              }
                            },
                      child: Center(
                        child: Icon(
                          CupertinoIcons.minus,
                          size: 18.r,
                          color: outOfStock
                              ? outOfStockTextColor
                              : Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.border: ColorConstantsdarkThemeT4.border,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 25.h,
                    color: outOfStock
                        ? outOfStockTextColor
                        : const Color(0xFFD8D2D2),
                  ),
                  Expanded(child: quantityDisplay),
                  Container(
                    width: 1,
                    height: 25.h,
                    color: outOfStock
                        ? outOfStockTextColor
                        : const Color(0xFFD8D2D2),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: outOfStock
                          ? null
                          : () => cartController.changeCartItem(
                                priceId: priceID,
                                isAdd: true,
                                showPopup: false,
                                onError: (msg) =>
                                    overlaySnackBar(message: msg, error: true),
                                onSuccess: (msg) =>
                                    overlaySnackBar(message: msg),
                              ),
                      child: Center(
                        child: Icon(
                          CupertinoIcons.add,
                          size: 18.r,
                          color: outOfStock
                              ? outOfStockTextColor
                              : Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.border: ColorConstantsdarkThemeT4.border,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            height: 53,
            width: 200,
            child: customElevatedButton(
              useGradient: !outOfStock,
              text: "Go to Bag",
              isTextBold: true,
              isRounded: true,
              onTap: outOfStock
                  ? () {}
                  : () {
                      Get.to(() => CartPage());
                    },
            ),
          ),
        ],
      );
    }

    Widget addToCartButton() {
      final bool isDisabled = outOfStock;

      // Define the base background color (same as customElevatedButton)
      final Color backgroundColor = Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.primaryColor: ColorConstantsdarkThemeT4.primaryColor; // Light yellow
      final Color borderColor = Theme.of(context).brightness == Brightness.light?ColorConstantsThemeT4.outlineSecondary:ColorConstantsdarkThemeT4.outlineSecondary; // Border color
      final Color disabledColor =
          const Color.fromARGB(110, 250, 215, 91); // Subtle yellow tint

      return Opacity(
        opacity: isDisabled ? 0.3 : 1.0, // Same dimming effect
        child: InkWell(
          onTap: isDisabled
              ? null // Disable tap
              : () {
                  if (controller.selectedProduct != null &&
                      controller.selectedPrize != null) {
                    controller.setProduct(
                      product: controller.selectedProduct!,
                      onError: (msg) =>
                          overlaySnackBar(message: msg, error: true),
                      onItemAdded: (msg) {
                        showAddToCartButton.value = false;
                        overlaySnackBar(message: msg);
                      },
                    );
                  }
                },
          child: Container(
            height: 53,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: isDisabled ? disabledColor : backgroundColor,
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(
                width: 0.5,
                color: isDisabled ? const Color(0xFFBDBDBD) : borderColor,
              ),
              // Optional: Add subtle gradient when enabled
              gradient: !isDisabled
                  ?  LinearGradient(
                      colors: Theme.of(context).brightness==Brightness.light? [ColorConstantsThemeT4.primaryColor, ColorConstantsThemeT4.secondary]:[ColorConstantsThemeT4.primaryColor, ColorConstantsThemeT4.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
            ),
            child: Text(
              "ADD TO BAG",
              style: TextStyle(
                fontFamily: "Montserrat",
                color: isDisabled ? outOfStockTextColor : Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.primaryTextColor: ColorConstantsdarkThemeT4.primaryTextColor,
                fontWeight: FontWeight.w700,
                fontSize: 14.r,
              ),
            ),
          ),
        ),
      );
    }

    Widget outOfStockBanner() {
      if (!outOfStock) return const SizedBox.shrink();
      return Container(
        height: 40.h,
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
        padding: EdgeInsets.symmetric(vertical: 7.h),
        child: Center(
          child: Text(
            "Out of stock",
            style: TextStyle(
              fontFamily: "Montserrat",
              color: const Color(0xFFD32F2F),
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    final productName = widget.product?.productName ??
        widget.proPreview?.productName ??
        'Product';

    return WillPopScope(
      onWillPop: () async => true,
      child: SafeArea(
        child: Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(70.r),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 8.r),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: Get.back,
                      icon: SvgPicture.asset(
                        'lib/assets/icons/gold/arrowback.svg',
                        color: Theme.of(context).brightness == Brightness.dark
                            ? ColorConstantsdarkThemeT4.textPrimary
                            : null,
                      ),
                    ),
                    SizedBox(width: 20.r),
                    Container(
                      constraints:
                          BoxConstraints(maxWidth: maxContainerWidth.r),
                      height: 24.h,
                      child: _isOverflowing
                          ? Marquee(
                              text: productName,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                fontFamily: "Montserrat",
                                color: textColor,
                              ),
                              scrollAxis: Axis.horizontal,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              blankSpace: 20.0,
                              velocity: 40.0,
                              pauseAfterRound: const Duration(seconds: 1),
                              startPadding: 10.0,
                              accelerationDuration: const Duration(seconds: 1),
                              accelerationCurve: Curves.linear,
                              decelerationDuration:
                                  const Duration(milliseconds: 500),
                              decelerationCurve: Curves.easeOut,
                            )
                          : Text(
                              productName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                fontFamily: "Montserrat",
                                color: textColor,
                              ),
                            ),
                    ),
                    const Spacer(),
                    Obx(() {
                      return Stack(
                        children: [
                          IconButton(
                            onPressed: () =>
                                Get.to(() => CartPage(showBackButton: true)),
                            icon: SvgPicture.asset(
                              "lib/assets/icons/gold/shopping_bag.svg",
                              height: 24.h,
                              width: 24.w,
                              color: outOfStock
                                  ? outOfStockTextColor
                                  : (Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT4.textPrimary
                                      : ColorConstantsdarkThemeT4.textPrimary),
                            ),
                          ),
                          if (cartController.totalItems() > 0)
                            Positioned(
                              right: 8.w,
                              top: 8.h,
                              child: Container(
                                height: 8.h,
                                width: 8.w,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GetBuilder<ProductDetailsController>(
                        id: 'pro-info',
                        tag: controllerTag,
                        builder: (_) {
                          final images = controller
                                      .selectedProduct?.images?.isNotEmpty ==
                                  true
                              ? controller.selectedProduct!.images
                              : [
                                  ProductImages(
                                    imageID: 0,
                                    imageName: widget
                                                .product?.images?.isNotEmpty ==
                                            true
                                        ? widget.product!.images.first.imageName
                                        : widget.proPreview?.imageName ?? '',
                                  ),
                                ];

                          return Column(
                            children: [
                              SizedBox(
                                height: 300.h,
                                width: double.infinity,
                                child: PageView.builder(
                                  itemCount: images.length,
                                  controller: pageController,
                                  onPageChanged: (index) {
                                    currentImageIndex.value = index;
                                  },
                                  itemBuilder: (context, index) {
                                    final imageName = images[index].imageName;
                                    if (imageName.isEmpty) {
                                      return Icon(
                                        Icons.broken_image,
                                        color: outOfStock
                                            ? outOfStockTextColor
                                            : Colors.grey,
                                      );
                                    }
                                    return Stack(
                                      children: [
                                        outOfStock
                                            ? Stack(
                                                children: [
                                                  Image.network(
                                                    imageName,
                                                    fit: BoxFit.cover,
                                                    width: double.infinity,
                                                    height: 290.h,
                                                  ),
                                                ],
                                              )
                                            : GestureDetector(
                                                onTap: () => Get.to(() =>
                                                    ProductImagepage(
                                                        imageUrl: images[index]
                                                            .imageName)),
                                                child: Image.network(
                                                  imageName,
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  height: 290.h,
                                                  alignment:
                                                      Alignment.topCenter,
                                                  errorBuilder: (_, __, ___) =>
                                                      Icon(
                                                    Icons.broken_image,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              SizedBox(
                                height: outOfStock ? 0 : 0,
                              ),
                              if (images.length > 1)
                                Obx(() => CarouselDotsIndicator(
                                      totalDots: images.length,
                                      currentIndex: currentImageIndex.value,
                                      dotSize: 8.r,
                                      spacing: 8.r,
                                      activeColor: outOfStock
                                          ? outOfStockTextColor
                                          : (Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? ColorConstantsThemeT4.carouselColor
                                              : ColorConstantsdarkThemeT4.carouselColor),
                                      inactiveColor: outOfStock
                                          ? const Color(0xFFE0E0E0)
                                          : (Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? const Color(0xFFE0E0E0)
                                              : const Color(0xFF666666)),
                                    )),
                            ],
                          );
                        },
                      ),
                      outOfStockBanner(),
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
                                        proPreview: widget.proPreview,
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
                                              bottom: 10.r,
                                            ),
                                            child: shimmerElement(),
                                          ),
                                        ),
                                      );
                              },
                            ),
                            SizedBox(height: 16.r),
                            GetBuilder<ProductDetailsController>(
                              id: 'pro-info',
                              tag: controllerTag,
                              builder: (_) {
                                if (controller.selectedProduct == null)
                                  return Container();

                                // Only use Obx if product is IN STOCK
                                if (outOfStock) {
                                  return addToCartButton();
                                }

                                return Obx(() {
                                  final selectedPriceId =
                                      controller.selectedPrize?.priceID;
                                  final isCurrentSizeInCart = selectedPriceId !=
                                          null &&
                                      cartController.getCartItems.any((item) =>
                                          item.priceId == selectedPriceId);
                                  return isCurrentSizeInCart
                                      ? addorSubWidget(selectedPriceId!)
                                      : addToCartButton();
                                });
                              },
                            ),
                            SizedBox(height: 16.r),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.r, horizontal: 8.r),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "About this item",
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium!
                                        .copyWith(
                                          color: outOfStock
                                              ? outOfStockTextColor
                                              : (Theme.of(context).brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT4
                                                      .textPrimary
                                                  : ColorConstantsdarkThemeT4
                                                      .textPrimary),
                                          fontWeight: FontWeight.bold,
                                          fontFamily: "Montserrat",
                                          letterSpacing: 0.2.r,
                                          fontSize: 15.r,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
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
                                                  .selectedProduct!
                                                  .description !=
                                              ""
                                          ? controller
                                              .selectedProduct!.description
                                          : 'N/A';

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          StatefulBuilder(
                                            builder: (context, setState) {
                                              const trimLines = 4;
                                              final textSpan = TextSpan(
                                                text: description,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      fontSize: 12.5.r,
                                                      height: 1.35.r,
                                                      letterSpacing: 0.17.r,
                                                      fontFamily: "Montserrat",
                                                      color: outOfStock
                                                          ? outOfStockTextColor
                                                          : (Theme.of(context)
                                                                      .brightness ==
                                                                  Brightness
                                                                      .light
                                                              ? ColorConstantsThemeT4
                                                                  .textPrimary
                                                              : ColorConstantsdarkThemeT4
                                                                  .textPrimary),
                                                    ),
                                              );
                                              final textPainter = TextPainter(
                                                text: textSpan,
                                                maxLines: trimLines,
                                                textDirection:
                                                    TextDirection.ltr,
                                              )..layout(
                                                  maxWidth:
                                                      MediaQuery.of(context)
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
                                                    maxLines: isExpanded
                                                        ? null
                                                        : trimLines,
                                                    overflow: TextOverflow.fade,
                                                    textAlign:
                                                        TextAlign.justify,
                                                  ),
                                                  if (isOverflowing)
                                                    Align(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: GestureDetector(
                                                        onTap: () => setState(
                                                            () => isExpanded =
                                                                !isExpanded),
                                                        child: Text(
                                                          isExpanded
                                                              ? 'Show less'
                                                              : 'Show more',
                                                          style: TextStyle(
                                                            decorationColor: (Theme.of(
                                                                            context)
                                                                        .brightness ==
                                                                    Brightness
                                                                        .light
                                                                ? ColorConstantsThemeT4
                                                                    .text
                                                                : ColorConstantsdarkThemeT4
                                                                    .greyColor),
                                                            color: outOfStock
                                                                ? outOfStockTextColor
                                                                : (Theme.of(context)
                                                                            .brightness ==
                                                                        Brightness
                                                                            .light
                                                                    ? ColorConstantsThemeT4
                                                                        .text
                                                                    : ColorConstantsdarkThemeT4
                                                                        .greyColor),
                                                            decoration:
                                                                TextDecoration
                                                                    .underline,
                                                            fontSize: 12.5.r,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              );
                                            },
                                          ),
                                          const Divider(),
                                          SizedBox(height: 10.r),
                                          Text(
                                            "Product Details",
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium!
                                                .copyWith(
                                                  color: outOfStock
                                                      ? outOfStockTextColor
                                                      : (Theme.of(context)
                                                                  .brightness ==
                                                              Brightness.light
                                                          ? ColorConstantsThemeT4
                                                              .textPrimary
                                                          : ColorConstantsdarkThemeT4
                                                              .textPrimary),
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 0.2.r,
                                                  fontSize: 15.r,
                                                ),
                                          ),
                                          SizedBox(height: 10.r),
                                          StatefulBuilder(
                                            builder: (context, setState) {
                                              final params = controller
                                                      .selectedProduct!
                                                      .parameters ??
                                                  [];
                                              final totalParams = params.length;
                                              final itemsToShow = isExpanded
                                                  ? totalParams
                                                  : min(3, totalParams);
                                              final showLoadMore =
                                                  totalParams > 3;

                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  if (params.isEmpty)
                                                    Text(
                                                      "N/A",
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium!
                                                          .copyWith(
                                                            fontWeight:
                                                                FontWeight.w500,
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
                                                            letterSpacing:
                                                                0.2.r,
                                                            fontSize: 15.r,
                                                          ),
                                                    ),
                                                  if (params.isNotEmpty)
                                                    ListView.builder(
                                                      shrinkWrap: true,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemCount: itemsToShow,
                                                      itemBuilder:
                                                          (context, index) {
                                                        final param =
                                                            params[index];
                                                        return Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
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
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .bodyLarge
                                                                    ?.copyWith(
                                                                      fontSize:
                                                                          12.5.r,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      height:
                                                                          1.35.r,
                                                                      letterSpacing:
                                                                          0.17.r,
                                                                      color: outOfStock
                                                                          ? outOfStockTextColor
                                                                          : (Theme.of(context).brightness == Brightness.light
                                                                              ? ColorConstantsThemeT2.textColor
                                                                              : ColorConstantsdarkThemeT2.textColor),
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
                                                                      width:
                                                                          135.r,
                                                                      child:
                                                                          Text(
                                                                        "${param.parameterName ?? '-'} ",
                                                                        style: Theme.of(context)
                                                                            .textTheme
                                                                            .bodyMedium
                                                                            ?.copyWith(
                                                                              fontSize: 12.5.r,
                                                                              height: 1.35.r,
                                                                              fontWeight: FontWeight.bold,
                                                                              letterSpacing: 0.17.r,
                                                                              color: outOfStock ? outOfStockTextColor : (Theme.of(context).brightness == Brightness.light ? ColorConstantsThemeT2.textColor : ColorConstantsdarkThemeT2.textColor),
                                                                            ),
                                                                        softWrap:
                                                                            true,
                                                                      ),
                                                                    ),
                                                                    Expanded(
                                                                      child:
                                                                          Text(
                                                                        param.parameterValue ??
                                                                            '-',
                                                                        style: Theme.of(context)
                                                                            .textTheme
                                                                            .bodySmall
                                                                            ?.copyWith(
                                                                              fontSize: 12.5.r,
                                                                              height: 1.35.r,
                                                                              fontFamily: "Montserrat",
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
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: GestureDetector(
                                                        onTap: () => setState(
                                                            () => isExpanded =
                                                                !isExpanded),
                                                        child: Text(
                                                          isExpanded
                                                              ? "Show less"
                                                              : "Show more",
                                                          style: TextStyle(
                                                            decorationColor: (Theme.of(
                                                                            context)
                                                                        .brightness ==
                                                                    Brightness
                                                                        .light
                                                                ? ColorConstantsThemeT4
                                                                    .text
                                                                : ColorConstantsdarkThemeT4
                                                                    .greyColor),
                                                            color: outOfStock
                                                                ? outOfStockTextColor
                                                                : (Theme.of(context)
                                                                            .brightness ==
                                                                        Brightness
                                                                            .light
                                                                    ? ColorConstantsThemeT4
                                                                        .text
                                                                    : ColorConstantsdarkThemeT4
                                                                        .greyColor),
                                                            fontSize: 14.0,
                                                            decoration:
                                                                TextDecoration
                                                                    .underline,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              );
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  Divider(),
                                  SimilarProductsList(
                                    proID: widget.product != null
                                        ? widget.product!.productID
                                        : widget.proPreview!.productID,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Carousel Dots Indicator
class CarouselDotsIndicator extends StatelessWidget {
  final int totalDots;
  final int currentIndex;
  final double dotSize;
  final double spacing;
  final Color activeColor;
  final Color inactiveColor;
  final Duration animationDuration;

  const CarouselDotsIndicator({
    Key? key,
    required this.totalDots,
    required this.currentIndex,
    this.dotSize = 8.0,
    this.spacing = 8.0,
    this.activeColor = const Color(0xFFD4A574),
    this.inactiveColor = const Color(0xFFE0E0E0),
    this.animationDuration = const Duration(milliseconds: 300),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        totalDots,
        (index) => AnimatedContainer(
          duration: animationDuration,
          margin: EdgeInsets.symmetric(horizontal: spacing / 2),
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index == currentIndex ? activeColor : inactiveColor,
          ),
        ),
      ),
    );
  }
}
