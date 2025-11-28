import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/utils/mini_func.dart';

import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../../widgets/app_bar.dart';
import '../category_products.dart';

class ProductCategoryPage extends StatefulWidget {
  const ProductCategoryPage({super.key});

  @override
  _ProductCategoryPageState createState() => _ProductCategoryPageState();
}

class _ProductCategoryPageState extends State<ProductCategoryPage> {
  final ProductController productController = Get.put(ProductController());
  var categoryMap = <String, List<ProductPreviewModel>>{};

  @override
  void initState() {
    super.initState();
    for (var product in productController.getProductList) {
      categoryMap.putIfAbsent(product.categoryName, () => []).add(product);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: customAppBar(
        context,
        title: 'Categories',
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 24.r, top: 10.r),
              child: Text(
                'Discover from our wide range of\ncategories',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Expanded(
              child: ListView.builder(
                itemCount: categoryMap.length,
                itemBuilder: (context, index) {
                  var categoryName = categoryMap.keys.elementAt(index);
                  var categoryProducts = categoryMap[categoryName]!;
                  return Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.w, vertical: 6.h),
                    child: ListTile(
                      leading: Semantics(
                        enabled: true,
                        identifier: 'img_prod',
                        child: CircleAvatar(
                          radius: 25.r,
                          backgroundImage:
                              NetworkImage(categoryProducts.first.imageName),
                        ),
                      ),
                      title: Semantics(
                        enabled: true,
                        child: Text(
                          categoryName,
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14.sp),
                        ),
                      ),
                      subtitle: Semantics(
                        enabled: true,
                        child: Text(
                          style: TextStyle(
                              fontSize: 10.sp, fontWeight: FontWeight.w400),
                          "${categoryProducts.length} ${categoryProducts.length == 1 ? 'product' : 'products'}",
                        ),
                      ),
                      trailing: Semantics(
                        button: true,
                        identifier: 'btn_arrow_forward_ios',
                        enabled: true,
                        onTap: () =>
                            FocusScope.of(context).requestFocus(FocusNode()),
                        child: SizedBox(
                            height: 24.h,
                            width: 24.w,
                            child: SvgPicture.asset(
                              "lib/assets/icons/modern/arrow-side.svg",
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.textColor
                                  : ColorConstantsdarkTheme.textColor,
                            )),
                      ),
                      onTap: () => Get.to(() => CategoryProductsPage(
                          // products: categoryProducts,
                          categoryName: getFeaturedCategoryName(
                              categoryProducts.first.breadCrumb))),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
