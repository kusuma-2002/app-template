import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/enum.dart';
import 'package:new_big_boss/controller/product_controller.dart';
import 'package:new_big_boss/templates/minimalist/pages/background_screen.dart';

import '../../../widgets/mini_widgets.dart';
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
    return Backgroundscreen(
      page: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              GestureDetector(
                onTap: () => Get.back(),
                child: SvgPicture.asset(
                  'lib/assets/icons/minimalist/Arrow.svg',
                  color: ColorConstants.bigTextColor,
                  height: 15.h,
                  width: 15.w,
                ),
              ),
              SizedBox(width: 20.w),
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 18.r,
                      color: ColorConstants.bigTextColor
                      // color: Colors.black
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        // body: SizedBox(
        //   height: 1.sh,
        //   child: Padding(
        //     padding: EdgeInsets.only(
        //       top: 16.h,
        //       left: 20.w,
        //       right: 20.w,
        //     ),
        //     child: GetBuilder<ProductController>(
        //         id: "banner-products",
        //         builder: (_) {
        //           return GridView.builder(
        //             shrinkWrap: true,
        //             controller: scrollController,
        //             itemCount: controller.hasMoreBannerProducts
        //                 ? controller.getBannerProductList.length + 1
        //                 : controller.getBannerProductList.length,
        //             // padding: EdgeInsets.only(bottom: 16.h),
        //             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        //               crossAxisCount: 2,
        //               crossAxisSpacing: 12,
        //               mainAxisExtent: 270.r,
        //             ),
        //             itemBuilder: (context, index) {
        //               if (index == controller.getBannerProductList.length) {
        //                 if (controller.hasMoreBannerProducts) {
        //                   return Center(child: customLoading());
        //                 }
        //                 return controller.hasMoreBannerProducts
        //                     ? SizedBox(
        //                         height: 5.h,
        //                       )
        //                     : SizedBox(
        //                         height: 0.h,
        //                       );
        //               }

        //               if (controller.getBannerProductList.isEmpty) {
        //                 return const Center(child: Text("No Products Found"));
        //               }

        //               return Padding(
        //                 padding: EdgeInsets.only(bottom: 12.h),
        //                 child: ProductWidget(
        //                     product: controller.getBannerProductList[index]),
        //               );
        //             },
        //           );
        //         }),
        //   ),
        // ),
        body: Padding(
          padding: EdgeInsets.only(top: 24.r, left: 12.w, right: 12.w),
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
                        return ProductWidget(
                          product: controller.getBannerProductList[index],
                        );
                      },
                      childCount: controller.getBannerProductList.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 314.r,
                        crossAxisSpacing: 12.r,
                        mainAxisSpacing: 12.r),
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
      ),
    );
  }
}
