import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import '../../../../../models/product_model.dart';
import '../pages/product_image_page.dart';

class ProductImagesWidget extends StatefulWidget {
  final List<ProductImages> images;
  const ProductImagesWidget({super.key, required this.images});

  @override
  State<ProductImagesWidget> createState() => _ProductImagesWidgetState();
}

class _ProductImagesWidgetState extends State<ProductImagesWidget> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          identifier: "btn_product_image",
          child: GestureDetector(
            onTap: () => Get.to(() =>
                ProductImagepage(imageUrl: widget.images[index].imageName)),
            child: CachedNetworkImage(
                fit: BoxFit.cover,
                width: double.maxFinite,
                alignment: Alignment.topCenter,
                imageUrl: widget.images[index].imageName,
                cacheManager: GetIt.instance.get<BaseCacheManager>()),
          ),
        ),
        // Positioned(
        //     top: 20,
        //     left: 12,
        //     right: 12,
        //     child: Row(
        //       crossAxisAlignment: CrossAxisAlignment.center,
        //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //       children: [
        //         Container(
        //           decoration: BoxDecoration(
        //               shape: BoxShape.circle,
        //               color: Colors.white38,
        //               boxShadow: ColorConstants.lightBoxShadow),
        //           child: customBackButton(context),
        //         ),
        //         cartItems(),
        //       ],
        //     )),
        // SizedBox(
        //   height: 110.r,
        //   child: ListView.builder(
        //       scrollDirection: Axis.horizontal,
        //       padding: EdgeInsets.symmetric(vertical: 10.r),
        //       itemCount: widget.images.length,
        //       itemBuilder: (_, imgIndex) {
        //         return GestureDetector(
        //           onTap: () => setState(() {
        //             index = imgIndex;
        //           }),
        //           child: Container(
        //             height: 90.r,
        //             width: 90.r,
        //             margin: EdgeInsets.symmetric(horizontal: 10.r),
        //             decoration: BoxDecoration(
        //                 color: Colors.black26,
        //                 border: Border.all(
        //                     width: 2.r,
        //                     color: Color.fromRGBO(
        //                         103, 80, 164, imgIndex == index ? 1 : 0.2)),
        //                 borderRadius: BorderRadius.circular(15.r),
        //                 image: DecorationImage(
        //                     image: CachedNetworkImageProvider(
        //                         widget.images[imgIndex].imageName))),
        //           ),
        //         );
        //       }),
        // ),
      ],
    );
  }
}
