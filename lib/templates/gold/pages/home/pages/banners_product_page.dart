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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? ColorConstantsdarkThemeT4.backgroundColor
          : ColorConstantsThemeT4.backgroundColor,
      appBar: AppBar(
        backgroundColor: isDarkMode
            ? ColorConstantsdarkThemeT4.backgroundColor
            : ColorConstantsThemeT4.backgroundColor,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: SvgPicture.asset(
                'lib/assets/icons/gold/arrowback.svg',
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.subtextColor
                    : ColorConstantsdarkThemeT4.textPrimary,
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
      body: SafeArea(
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

            return Column(
              children: [
                Expanded(
                  child: Padding(
                    // Same padding as ProductCategoryPage
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                    ),
                    child: GridView.builder(
                      controller: scrollController,
                      itemCount: controller.getBannerProductList.length,
                      // Same grid delegate as ProductCategoryPage
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 12.h,
                        mainAxisExtent: 310,
                      ),
                      itemBuilder: (context, index) {
                        return Container(
                          // Same padding as ProductCategoryPage

                          child: ProductWidget(
                            product: controller.getBannerProductList[index],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                // Loading indicator when fetching more products
                if (controller.hasMoreBannerProducts)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: customLoading(),
                  ),
                SizedBox(
                  height: 20,
                )
              ],
            );
          },
        ),
      ),
    );
  }
}
