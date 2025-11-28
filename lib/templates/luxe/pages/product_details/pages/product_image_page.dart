/// Company: AppifyRetail.
/// Author: jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// ProductImagepage includes a back button in the app bar and centers the `MagnifierImage` widget, which allows users to view a magnified version of the provided `imageUrl`.
///  The page is wrapped with a `Backgroundscreen` widget for consistent styling.

/// Modifications:
///
///

import 'package:flutter/material.dart';

import '../../../../../constants/color_constants.dart';
import '../../../widgets/custom_back_button.dart';
import 'image_magnifer.dart';

class ProductImagepage extends StatelessWidget {
  final String imageUrl;
  const ProductImagepage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT3.backgroundBoxColor:ColorConstantsdarkThemeT3.backgroundBoxColor,
      appBar: AppBar(leading: customBackButton(context),backgroundColor:Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT3.backgroundBoxColor:ColorConstantsdarkThemeT3.backgroundBoxColor ,),
      body: Center(
        child: MagnifierImage(imageUrl: imageUrl),
      ),
    );
  }
}
