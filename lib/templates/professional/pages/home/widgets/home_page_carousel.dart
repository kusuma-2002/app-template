/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The HomePageCarousel widget displays a scrollable carousel of banners on the home page.
///  The carousel also supports displaying native ads on Android and iOS platforms.

/// Modifications:
///
///

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/templates/professional/pages/home/pages/banners_products_page.dart';
import '../../../../../ad_manager.dart';
import '../../../../../constants/bool_constants.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/banner_model.dart';
import '../category_products.dart';

class HomePageCarousel extends StatefulWidget {
  final List<BannerClickModel> banners;
  final ScrollController scrollController;
  const HomePageCarousel(
      {super.key, required this.banners, required this.scrollController});

  @override
  State<HomePageCarousel> createState() => _HomePageCarouselState();
}

class _HomePageCarouselState extends State<HomePageCarousel> {
  Widget carouselWidget(BannerClickModel banner) {
    void moveToBottom() => widget.scrollController.animateTo(
          160.r,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );

    return GestureDetector(
      // onTap: () {
      //   final ProductController productController = Get.find();
      //   if (banner.bannerType == ClickType.none) {
      //     moveToBottom();
      //   } else if (banner.bannerType == ClickType.newArrival) {
      //     final items = productController.getProductList
      //         .where((pro) => pro.isNew == true && pro.stock > 0)
      //         .toList();
      //     Get.to(() => CategoryProductsPage(
      //         categoryName: "New Arrivals", products: items));
      //   } else if (banner.bannerType == ClickType.sale) {
      //     final items = productController.getProductList
      //         .where((pro) => pro.discountValue > 0 && pro.stock > 0)
      //         .toList();
      //     Get.to(() =>
      //         CategoryProductsPage(categoryName: "Sale", products: items));
      //   }
      // },
      onTap: () {
        if (banner.bannerType == ClickType.none) {
          moveToBottom();
        } else if (banner.bannerType == ClickType.newArrival) {
          Get.to(() => const BannerProductsPage(
              bannerType: BannerTypes.newArrival, title: "New Arrivals"));
        } else if (banner.bannerType == ClickType.sale) {
          Get.to(() => const BannerProductsPage(
              bannerType: BannerTypes.sale, title: "Sale"));
        }
      },
      child: Container(
        decoration: BoxDecoration(
            // borderRadius: BorderRadius.circular(12),
            color: ColorConstantsThemeT2.backgroundBoxColor,
            image: DecorationImage(
                fit: BoxFit.fill,
                image: CachedNetworkImageProvider(banner.imageName,
                    cacheManager: GetIt.instance.get<BaseCacheManager>()))),
      ),
    );
  }

  int index = 0;

  @override
  Widget build(BuildContext context) {
    final showBanner = Platform.isAndroid
        ? StringConstants.androidNativeAdUnitID
        : StringConstants.iOSNativeAdUnitAdUnitID;
    final showAd = showBanner.isNotEmpty && BoolConstants.showAds;

    return Padding(
        padding: EdgeInsets.only(top: 4.r),
        child: Column(
          children: [
            CarouselSlider(
                options: CarouselOptions(
                  viewportFraction: 1.0,
                  height: 130.h,
                  reverse: false,
                  autoPlay: true,
                  enableInfiniteScroll: true,
                  autoPlayInterval: const Duration(seconds: 5),
                  enlargeCenterPage: true,
                  enlargeFactor: 0.25,
                  onPageChanged: (currentIndex, reason) {
                    setState(() {
                      index = currentIndex;
                    });
                  },
                ),
                items: List.generate(
                    showAd ? widget.banners.length + 1 : widget.banners.length,
                    (index) {
                  return showAd
                      ? index == 0
                          ? const NativeBannerWidget()
                          : carouselWidget(widget.banners[index - 1])
                      : carouselWidget(widget.banners[index]);
                })),
            Padding(
              padding: EdgeInsets.only(left: 10.r, top: 10.r, bottom: 10.r),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                      showAd
                          ? widget.banners.length + 1
                          : widget.banners.length, (i) {
                    return Container(
                        height: index == i ? 6.r : 6.r,
                        width: index == i ? 6.r : 6.r,
                        margin: EdgeInsets.all(2.r),
                        decoration: BoxDecoration(
                            color: index == i
                                ? ColorConstantsThemeT2.primaryColor
                                : ColorConstantsThemeT2.primaryColor
                                    .withOpacity(0.5),
                            borderRadius: BorderRadius.circular(5)));
                  })),
            ),
          ],
        ));
  }
}
