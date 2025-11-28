import 'package:flutter/material.dart';

import '../../../../../constants/color_constants.dart';
import '../../../widgets/mini_widget.dart';
import 'image_magnifer.dart';

class ProductImagepage extends StatelessWidget {
  final String imageUrl;
  const ProductImagepage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT2.backgroundBoxColor:ColorConstantsdarkThemeT2.backgroundBoxColor,
      appBar: AppBar(leading: customBackButton(context)),
      body: Center(
        child: MagnifierImage(imageUrl: imageUrl),
      ),
    );
  }
}
