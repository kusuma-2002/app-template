// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:new_big_boss/models/parent_category_model.dart';

// import 'package:new_big_boss/templates/template4/pages/home/widgets/product_widget.dart';
// import '../../../../constants/color_constants.dart';
// import '../../../../controller/product_controller.dart';
// import '../../../../models/featured_categories_model.dart';
// import '../../../../utils/mini_func.dart';
// import '../../widgets/mini_widget.dart';


// class ParentCategoryPage extends GetView<ProductController> {
//   final ParentCategoryModel category;
  
//   const ParentCategoryPage({
//     super.key,
//     required this.category,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           stops: [0.3277, 1.0],
//           colors: [
//             Color(0xFFFFFFFF), 
//             Color(0xFFFFF4D0), 
//           ],
//         ),
//       ),
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           leading: IconButton(
//             icon: SvgPicture.asset("lib/assets/icons/gold/arrowback.svg"),
//             onPressed: () => Get.back(),
//           ),
//           title: Text(
//             category.categoryName,
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 18.sp,
//               fontFamily: "Montserrat",
//               color: Theme.of(context).brightness == Brightness.light
//                   ? ColorConstantsThemeT4.textColor
//                   : ColorConstantsdarkThemeT4.textPrimary,
//             ),
//           ),
//           centerTitle: true,
//         ),
//         body: SafeArea(
//           child: Obx(() {
           
//             final filteredCategories = controller.featuredCategoriesList
//                 .where((featuredCat) {
//               // Add your filtering logic here based on parent category
//               // This depends on how your data structure connects parent categories to featured categories
//               return true; // Modify this condition based on your data structure
//             }).toList();

//             return ListView.builder(
//               padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 10.r),
//               itemCount: filteredCategories.length,
//               itemBuilder: (context, index) {
//                 final featuredCategory = filteredCategories[index];
//                 return _buildCategorySection(context, featuredCategory);
//               },
//             );
//           }),
//         ),
//       ),
//     );
//   }

//   Widget _buildCategorySection(BuildContext context, FeaturedCategoriesModel category) {
//     final catName = getCategoryName(category.categoryBreadCrumb!);
//     final allProducts = controller.getProductList.where((pro) {
//       return pro.categoryName == catName;
//     }).toList();

//     if (allProducts.isEmpty) return const SizedBox();

//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 10.r),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding:  EdgeInsets.only(left: 10.h),
//             child: Text(
//               catName,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 16.sp,
//                 fontFamily: "Montserrat",
//                 color: Theme.of(context).brightness == Brightness.light
//                     ? ColorConstantsThemeT4.textColor
//                     : ColorConstantsdarkThemeT4.textPrimary,
//               ),
//             ),
//           ),
//           SizedBox(height: 14.r),
          
//           ProductWidget(product: allProducts),
//           SizedBox(height: 20.r),
//         ],
//       ),
//     );
//   }
// }