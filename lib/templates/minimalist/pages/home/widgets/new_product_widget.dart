

// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:get_it/get_it.dart';
// import 'package:flutter_cache_manager/flutter_cache_manager.dart';
// import '../../../constants/color_constants.dart';
// import '../../../controller/cart_controller.dart';
// import '../../../functions/mini_func.dart';
// import '../../../functions/modal_sheets.dart';
// import '../../../models/product_preview_model.dart';
// import '../../product_details/product_details_page.dart';

// class ProductWidget extends GetView<CartController> {
//   final ProductPreviewModel product;
//   const ProductWidget({super.key, required this.product});

//   @override
//   Widget build(BuildContext context) {
//     return Hero(
//       tag: "product-${product.productID}",
//       child: GestureDetector(
//         onTap: () => Navigator.of(context).push(
//           MaterialPageRoute(builder: (context) =>  ProductDetailsPage(productID: product.productID) )
//         ),
//         child: Container(
//           width: 147.r,
//           height: 248.r,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             boxShadow: ColorConstants.lightBoxShadow ,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 ClipRRect(
//                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(12) , topRight: Radius.circular(12)),
//                   child: CachedNetworkImage(imageUrl: product.imageName,
//                     cacheManager: GetIt.instance.get<BaseCacheManager>(),
//                     height: 120.r, width: double.maxFinite, fit: BoxFit.cover,
//                     alignment: Alignment.topCenter,),
//                 ),
//                   Container(
//                     width: double.maxFinite,
//                     height: 128.r,
//                       padding: EdgeInsets.all(10.r),
//                     decoration: const  BoxDecoration(
//                        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12) , bottomRight: Radius.circular(12)) ,
//                         gradient: LinearGradient(colors: [
//               Colors.white70 ,
//               Colors.white
//             ]),
//                     ),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                      Text(product.brand , maxLines: 1, overflow: TextOverflow.ellipsis ,  style: Theme.of(context).textTheme.bodySmall?.copyWith(color:ColorConstants.isDark ? Colors.white : Colors.grey.shade500 , fontWeight: FontWeight.w500 , fontSize: 10.r  ) ),
//                     Padding(
//                         padding: EdgeInsets.symmetric(vertical: 6.r),
//                         child: Text(product.productName , maxLines: 2 , overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                           color: ColorConstants.isDark ? Colors.white : Colors.black ,
//                           fontWeight: FontWeight.w500,
//                           fontSize: 12.r
//                         ) )),
//                         Text(getIndRupee(product.price) , style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600 , color:ColorConstants.isDark ? Colors.white : ColorConstants.greenColor, fontSize: 14.r )),
//                         const Spacer(),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: GestureDetector(
//                                  onTap: () =>    controller.addToCart(product.productID , context , false ),                        
//                                 child: Container(
//                                   padding: EdgeInsets.all(4.r),
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(30),
//                                     border: Border.all(color: ColorConstants.primaryColor)),
//                                     child: Center(child: Text("Add to Cart" , style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ColorConstants.primaryColor,fontWeight: FontWeight.bold , fontSize: 9.r, ))),
//                                 ),
//                               ),
//                             ),
//                             SizedBox(width: 5.r),
//                             Expanded(
//                               child: GestureDetector(
//                                 onTap: () =>  pageLoading(context,controller.buyNow(product.productID)),
//                                 child: Container(
//                                padding: EdgeInsets.all(4.r),
//                                   decoration: BoxDecoration(
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: ColorConstants.primaryColor.withOpacity(0.1),
//                                         spreadRadius: 3,
//                                         blurRadius: 5
//                                       )
//                                     ],
//                                     borderRadius: BorderRadius.circular(30),
//                                     color: ColorConstants.primaryColor,
//                                     border: Border.all(color: ColorConstants.primaryColor)),
//                                     child: Center(child: Text("Buy Now",softWrap: false   , style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white , fontWeight: FontWeight.bold  , fontSize: 9.5.r , letterSpacing: 0 )))),
//                                 ),
//                             ),
                            
//                           ],
//                         )
//                       ],
//                     ),
//                   ),
        
//               ],
//           ),
//         ),
//       ),
//     );
//   }
// }