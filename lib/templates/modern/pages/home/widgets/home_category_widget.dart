



// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../../controller/product_controller.dart';
// import 'home_banners.dart';


// //Appify@123
// class HomeCategoryWidget extends GetView<ProductController> {
//   final ScrollController scrollController;
//   const HomeCategoryWidget({super.key , required this.scrollController});

//   @override
//   Widget build(BuildContext context) {
//       final categoriesList = [];
//       for (var cat in controller.getCategoryList) { 
//         final pro = controller.getProductList.firstWhereOrNull((pro) => pro.category == cat.lookupID );
//         if(pro != null){
//               categoriesList.add(cat);
//           }
//       } 
//     final ProductController productController = Get.find();
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//        HomeBanners(scrollController: scrollController),
//   //     Padding(
//   //       padding: EdgeInsets.only(left: 15.r , right: 10.r , bottom: 20.r ,top: 10.r), 
//   //       child:Wrap(
//   //         spacing: 7.r,
//   //         runSpacing: 10.r,
//   //         children: categoriesList.map((e) => Obx(
//   //           () =>  GestureDetector(
//   //             onTap: () {
//   //                 if(productController.getFilterCategory  ==  e.lookupID){
//   //                     productController.setFilterCategory = -1;
//   //                 }else{
//   //                     productController.setFilterCategory  =  e.lookupID;
//   //                 }
//   //             },
//   //             child: Container(
//   //               padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
//   //               decoration: BoxDecoration(
//   //                 color:productController.getFilterCategory  ==  e.lookupID ? ColorConstants.primaryColor : Colors.white ,
//   //                 borderRadius: BorderRadius.circular(14),
//   //                 boxShadow:const  [
//   //                     BoxShadow(blurRadius: 3, color: Colors.black12 ,offset: Offset(1, 1))
//   //                 ]
//   //               ),
//   //               child: Text(e.lookupCode  , style: Theme.of(context).textTheme.bodySmall?.copyWith( fontWeight:productController.getFilterCategory  ==  e.lookupID ? FontWeight.bold : FontWeight.w400 , color: productController.getFilterCategory  ==  e.lookupID ? Colors.white : Colors.black   )),
//   // ),
//   //           ),
//   //         )).toList(),
//   //       )
//   //     )
//       ],
//     );
//   }
// }