import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/enum.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../widgets/mini_widget.dart';
import '../widgets/product_widget.dart';

class BannerProductsPage extends StatefulWidget {
  final BannerTypes bannerType;
  final String title;
  const BannerProductsPage(
      {super.key, required this.bannerType, required this.title});

  @override
  State<BannerProductsPage> createState() => _BannerProductsPageState();
}

class _BannerProductsPageState extends State<BannerProductsPage> {
  late ScrollController scrollController;
  final ProductController controller = Get.find();

  @override
  void initState() {
    controller.resetBannerProductInfo();
    scrollController = ScrollController();
    controller.getPaginatedBannerProducts(bannerType: widget.bannerType);
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
              scrollController.offset &&
          controller.hasMoreBannerProducts) {
        controller.bannerProPageNo.value = controller.bannerProPageNo.value + 1;
        controller.getPaginatedBannerProducts(bannerType: widget.bannerType);
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT3.backgroundBoxColor
            : ColorConstantsdarkThemeT3.backgroundBoxColor,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: SvgPicture.asset(
                'lib/assets/icons/luxe/arrow_back.svg',
                height: 15.h,
                width: 15.w,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.subtextColor
                    : ColorConstantsdarkThemeT3.textColor,
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Text(
                widget.title,
                style: TextStyle(
                  fontFamily: "Lato",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.textColor
                      : ColorConstantsdarkThemeT3.textColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 18.r,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        height: 1.sh,
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.primaryGradient
              : ColorConstantsdarkThemeT3.primaryGradient,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: 16.h,
            left: 20.w,
            right: 20.w,
          ),
          child: GetBuilder<ProductController>(
              id: "banner-products",
              builder: (_) {
                return GridView.builder(
                  shrinkWrap: true,
                  controller: scrollController,
                  itemCount: controller.hasMoreBannerProducts
                      ? controller.getBannerProductList.length + 1
                      : controller.getBannerProductList.length,
                  // padding: EdgeInsets.only(bottom: 16.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    mainAxisExtent: 140.r,
                  ),
                  itemBuilder: (context, index) {
                    if (index == controller.getBannerProductList.length) {
                      if (controller.hasMoreBannerProducts) {
                        return Center(child: customLoading());
                      }
                      return controller.hasMoreBannerProducts
                          ? SizedBox(
                              height: 5.h,
                            )
                          : SizedBox(
                              height: 0.h,
                            );
                    }

                    if (controller.getBannerProductList.isEmpty) {
                      return const Center(child: Text("No Products Found"));
                    }

                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: ProductWidget(
                          product: controller.getBannerProductList[index]),
                    );
                  },
                );
              }),
        ),
      ),
    );
  }
}
