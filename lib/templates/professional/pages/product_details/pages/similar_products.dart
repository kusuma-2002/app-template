// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import '../../../../../constants/color_constants.dart';
// import '../../../../../controller/product_controller.dart';
// import '../../../../../models/product_preview_model.dart';
// import '../../home/widgets/product_widget.dart';

// class SimilarProductsList extends GetView<ProductController> {
//   final int proID;
//   final int? categoryID;
//   const SimilarProductsList(
//       {super.key, required this.proID, required this.categoryID});

//   @override
//   Widget build(BuildContext context) {
//     List<ProductPreviewModel> products = [];

//     if (categoryID != null) {
//       products = controller.getProductList
//           .where((pro) => pro.category == categoryID && pro.productID != proID)
//           .toList();
//       if (products.isEmpty) {
//         return const SizedBox();
//       }
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (products.isNotEmpty)
//           Padding(
//             padding: EdgeInsets.only(bottom: 15.r),
//             child: Text("Products similar to this item",
//                 style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                     color: Theme.of(context).brightness == Brightness.light
//                         ? ColorConstantsTheme.iconColor
//                         : ColorConstantsdarkTheme.textColor,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 15.r,
//                     letterSpacing: 0.3.r)),
//           ),
//         GridView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: products.length,
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 2,
//               mainAxisExtent: 250.r,
//             ),
//             itemBuilder: (context, index) {
//               return Align(
//                   alignment: Alignment(index % 2 == 0 ? 0.15 : -0.15, 0),
//                   child: ProductWidget(product: products[index]));
//             }),

//         //  ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../models/product_preview_model.dart';
import '../../home/widgets/product_widget.dart';

class SimilarProductsList extends GetView<ProductController> {
  final int proID;
  //final int? categoryID;
  const SimilarProductsList(
      {super.key, required this.proID});

  @override
  Widget build(BuildContext context) {
    List<ProductPreviewModel> products = [];
    final proViewInfo = controller.getProductList
        .firstWhereOrNull((pro) => pro.productID == proID);

   
    

    if (proViewInfo == null) {
      return const SizedBox.shrink();
    }

    final String? catName = getCategoryName(proViewInfo.breadCrumb);
    if (catName == null || catName.isEmpty) {
      return const SizedBox.shrink();
    }

    products = controller.getProductList
        .where((pro) =>
            pro.categoryName?.toLowerCase().trim() ==
                catName.toLowerCase().trim() &&
            pro.productID != proID)
        .toList();

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final double screenWidth = MediaQuery.of(context).size.width;
    const int crossAxisCount = 2; 
    final double horizontalPadding = 24.r; 
    final double cardSpacing = 15.r; 

    
    final double availableWidth =
        (screenWidth - horizontalPadding - cardSpacing) / crossAxisCount;

    
    final double cardHeight = 250.r;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (products.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 15.r, left: 6.r),
            child: Text(
              "Products similar to this item",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15.r,
                  letterSpacing: 0.3.r),
            ),
          ),
        ProductRow(products: products),

        // Product grid
        // Padding(
        //   padding: EdgeInsets.only(left: 2.r),
        //   child: GridView.builder(
        //     shrinkWrap: true,
        //     physics: const NeverScrollableScrollPhysics(),
        //     itemCount: products.length,
        //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        //       crossAxisCount: 2,
        //       mainAxisExtent: cardHeight,
        //       crossAxisSpacing: 10.r,
        //       mainAxisSpacing: 15.r,
        //     ),
        //     itemBuilder: (context, index) {
        //       return Center(
        //         child: ProductWidget(
        //           product: products[index],
        //           // cardHeight: cardHeight,
        //         ),
        //       );
        //     },
        //   ),
        // ),
      ],
    );
  }
}
