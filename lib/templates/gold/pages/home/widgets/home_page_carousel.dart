import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/templates/gold/pages/home/pages/banners_product_page.dart';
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
  int index = 0;
  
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
        width: 325.w,
        height: 179.h,
        
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient:  LinearGradient(
            colors: Theme.of(context).brightness==Brightness.light? [
              
              ColorConstantsThemeT4.outlinePrimary,
               ColorConstantsThemeT4.outlineSecondary, 
               
            ] :[
              
              ColorConstantsdarkThemeT4.outlinePrimary,
               ColorConstantsdarkThemeT4.outlineSecondary, 
               
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Container(
          margin: EdgeInsets.all(2.r), // This creates the border width
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r), // Slightly smaller radius
            image: DecorationImage(
              fit: BoxFit.fill,
              image: CachedNetworkImageProvider(
                banner.imageName,
                cacheManager: GetIt.instance.get<BaseCacheManager>(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showBanner = Platform.isAndroid
        ? StringConstants.androidNativeAdUnitID
        : StringConstants.iOSNativeAdUnitAdUnitID;
    final showAd = showBanner.isNotEmpty && BoolConstants.showAds;
    
    final totalItems = showAd ? widget.banners.length + 1 : widget.banners.length;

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
            items: List.generate(totalItems, (itemIndex) {
              return showAd
                  ? itemIndex == 0
                      ? const NativeBannerWidget()
                      : carouselWidget(widget.banners[itemIndex - 1])
                  : carouselWidget(widget.banners[itemIndex]);
            }),
          ),
        ],
      ),
    );
  }
}