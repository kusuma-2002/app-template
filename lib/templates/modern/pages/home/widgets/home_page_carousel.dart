/// Company: ThreadNest Fashions.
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
import 'package:new_big_boss/templates/modern/pages/home/pages/banner_product_page.dart';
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
          160,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );

    return GestureDetector(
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
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            color: ColorConstantsTheme.backgroundBoxColor,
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

    return Column(
      children: [
        CarouselSlider(
            options: CarouselOptions(
              viewportFraction: 0.93,
              height: 128.h,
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
        Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                showAd ? widget.banners.length + 1 : widget.banners.length,
                (i) {
              return Container(
                  height: 6.r,
                  width: 6.r,
                  margin: EdgeInsets.only(top: 13.r, right: 6.r),
                  decoration: BoxDecoration(
                      color: index == i
                          ? Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsTheme.primaryColor
                              : ColorConstantsdarkTheme.primaryColor
                          : Theme.of(context).brightness == Brightness.light
                              ? ColorConstantsTheme.primaryColor
                                  .withOpacity(0.5)
                              : ColorConstantsdarkTheme.primaryColor
                                  .withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8.r)));
            })),
      ],
    );
  }
}
