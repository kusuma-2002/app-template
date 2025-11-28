/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The HomeBanners widget displays a carousel of banners on the home page.
/// If the data is loading or an error occurs, it shows a loading placeholder; otherwise, it displays a carousel of banners using the HomePageCarousel widge

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../controller/product_controller.dart';
import 'home_page_carousel.dart';

class HomeBanners extends StatelessWidget {
  final ScrollController scrollController;
  const HomeBanners({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final ProductController productController = Get.find();

    Widget carouselView() {
      return HomePageCarousel(
          banners: productController.bannerUrls,
          scrollController: scrollController);
    }

    return SizedBox(
        height: 162.h,
        child: productController.bannerUrls.isNotEmpty
            ? carouselView()
            : FutureBuilder(
                future: productController.getBannersList(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting ||
                      snapshot.hasError) {
                    return Column(
                      children: [
                        // SizedBox(height: 15.r),
                        Container(
                            margin: EdgeInsets.only(
                                left: 20.r, right: 20.r, top: 5.r, bottom: 5.r),
                            width: double.maxFinite,
                            height: 70.r,
                            decoration: BoxDecoration(
                                color: Colors.black12,
                                borderRadius: BorderRadius.circular(15.r))),
                        // SizedBox(height: 20.r),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(
                                5,
                                (index) => Container(
                                    margin:
                                        EdgeInsets.symmetric(horizontal: 5.r),
                                    width: 3.r,
                                    height: 3.r,
                                    decoration: const BoxDecoration(
                                        color: Colors.black12,
                                        shape: BoxShape.circle)))),
                        // SizedBox(height: 10.r),
                      ],
                    );
                  }
                  return carouselView();
                }));
  }
}
