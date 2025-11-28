import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:new_big_boss/models/product_model.dart';



class ProductImagesCarousel extends StatefulWidget {
  final List<ProductImages> images;
  const ProductImagesCarousel({Key? key, required this.images}) : super(key: key);

  @override
  State<ProductImagesCarousel> createState() => _ProductImagesCarouselState();
}

class _ProductImagesCarouselState extends State<ProductImagesCarousel> {
  late PageController _pageController;
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageController.addListener(_onPageChanged);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged() {
    int page = _pageController.page!.round();
    if (page != currentPage) {
      setState(() {
        currentPage = page;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Main image carousel
        SizedBox(
          height: 400.r,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  
                },
                child: CachedNetworkImage(
                  fit: BoxFit.cover,
                  width: double.maxFinite,
                  alignment: Alignment.topCenter,
                  imageUrl: widget.images[index].imageName,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(color: Colors.teal),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.error, color: Colors.red),
                  ),
                ),
              );
            },
          ),
        ),
        
        // Back button
        Positioned(
          top: 20.r,
          left: 16.r,
          child: IconButton(
            icon: SvgPicture.asset("lib/assets/icons/arrow-left.svg"),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        
       
        Positioned(
          bottom: 20.r,
          left: 0,
          right: 0,
          child: Container(
            alignment: Alignment.center,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 6.r),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  widget.images.length,
                  (index) => GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      width: 8.r,
                      height: 8.r,
                      margin: EdgeInsets.symmetric(horizontal: 4.r),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: currentPage == index 
                            ? Colors.teal 
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}