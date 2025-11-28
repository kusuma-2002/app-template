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
            ? ColorConstantsTheme.backgroundBoxColor
            : ColorConstantsdarkTheme.backgroundBoxColor,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: SvgPicture.asset(
                'lib/assets/icons/modern/line-arrow-left.svg',
                height: 24.h,
                width: 24.w,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.subtextColor
                    : ColorConstantsdarkTheme.textColor,
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Text(
                widget.title,
                style: TextStyle(
                  fontFamily: "Lato",
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 18.r,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(top: 24.r, left: 10.w, right: 10.w),
        child: GetBuilder<ProductController>(
          id: "banner-products",
          builder: (_) {
            if (controller.getBannerProductList.isEmpty) {
              if (controller.hasMoreBannerProducts) {
                return Center(child: customLoading());
              } else {
                return const Center(child: Text("No Products Found"));
              }
            }

            return CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(
                            bottom: 12.h, left: 5.w, right: 5.w),
                        child: ProductWidget(
                          product: controller.getBannerProductList[index],
                        ),
                      );
                    },
                    childCount: controller.getBannerProductList.length,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisExtent: 310.r,
                  ),
                ),
                if (controller.hasMoreBannerProducts)
                  SliverToBoxAdapter(
                      child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: customLoading(),
                  ))
                else
                  SliverToBoxAdapter(
                    child: SizedBox(height: 5.h),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
