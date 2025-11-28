/// Company: ThreadNest Fashions.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The `MagnifierImage` widget allows users to tap and drag to view a magnified section of an image, providing a detailed, interactive zoom feature with a smooth, circular magnifier effect.

/// Modifications:
///
///Changed magnifier color

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/num_constants.dart';

class MagnifierImage extends StatefulWidget {
  final String imageUrl;

  const MagnifierImage({Key? key, required this.imageUrl}) : super(key: key);

  @override
  MagnifierImageState createState() => MagnifierImageState();
}

class MagnifierImageState extends State<MagnifierImage> {
  bool showMagnifier = false;
  late Offset tapPosition;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        setState(() {
          tapPosition = details.localPosition;
          showMagnifier = true;
        });
      },
      // onTap: () => Get.to(() => ProductImagepage(imageUrl: widget.imageUrl)),
      onTapUp: (details) {
        setState(() {
          showMagnifier = false;
        });
      },
      onPanUpdate: (details) {
        setState(() {
          tapPosition += details.delta;
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          StreamBuilder<Object>(
              stream: null,
              builder: (context, snapshot) {
                return Container(
                  width: 1.sw > NumConstants.foldBreakPoint
                      ? 0.8.sw
                      : double.maxFinite,
                  decoration: BoxDecoration(
                    //  color: Colors.black12,
                    image: DecorationImage(
                      fit: BoxFit.fitWidth,
                      image: CachedNetworkImageProvider(widget.imageUrl),
                    ),
                  ),
                );
              }),
          if (showMagnifier)
            Positioned(
              top: tapPosition.dy - 75,
              left: tapPosition.dx - 75,
              child: RawMagnifier(
                decoration: MagnifierDecoration(
                  shadows: const [
                    BoxShadow(
                        offset: Offset(0, 0),
                        spreadRadius: 2,
                        blurRadius: 8,
                        // color: Color.fromARGB(104, 8, 8, 8),
                        // Changed magnifier color {kusuma}
                        color: Colors.transparent)
                  ],
                  opacity: 1.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(150),
                  ),
                ),
                focalPointOffset: Offset.zero,
                magnificationScale: 2.2,
                size: Size(150.r, 150.r),
              ),
            ),
        ],
      ),
    );
  }
}
