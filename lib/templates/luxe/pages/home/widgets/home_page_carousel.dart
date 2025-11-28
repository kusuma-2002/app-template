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
import '../../../../../ad_manager.dart';
import '../../../../../constants/bool_constants.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../constants/string_constants.dart';
import '../../../../../models/banner_model.dart';
import '../pages/banner_products_page.dart';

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
      onTap: () {
        if (banner.bannerType == ClickType.none) {
          moveToBottom();
        } else if (banner.bannerType == ClickType.newArrival) {   
          Get.to(() =>const  BannerProductsPage(bannerType: BannerTypes.newArrival , title: "New Arrivals"));
        } else if (banner.bannerType == ClickType.sale) {
          Get.to(() => const BannerProductsPage(bannerType: BannerTypes.sale , title: "Sale"));
        }
      },
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: ColorConstantsThemeT3.backgroundBoxColor,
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
        padding: EdgeInsets.only(top: 4.h),
        child: Column(
          children: [
            CarouselSlider(
                options: CarouselOptions(
                  viewportFraction: 0.9,
                  height: 120.r,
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
              padding: EdgeInsets.symmetric(vertical: 8.r),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  showAd ? widget.banners.length + 1 : widget.banners.length,
                  (i) {
                    return Container(
                      height: index == i ? 4.h : 4.h,
                      width: index == i ? 20.w : 20.w,
                      margin: EdgeInsets.all(2.r),
                      decoration: BoxDecoration(
                        color: index == i
                            ? Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.primaryColor
                                : ColorConstantsdarkThemeT3.primartdarkColor
                            : Theme.of(context).brightness == Brightness.light
                                ? ColorConstantsThemeT3.subtextColor
                                    .withOpacity(0.4)
                                : ColorConstantsdarkThemeT3.subtextColor
                                    .withOpacity(0.4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ));
  }
}
