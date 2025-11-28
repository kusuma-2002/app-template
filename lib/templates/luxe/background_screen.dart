import 'package:flutter/material.dart';
import '../../constants/color_constants.dart';

class Backgroundscreen extends StatelessWidget {
  final Widget page;
  const Backgroundscreen({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    return Container(
        color: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT3.backgroundBoxColor
            : ColorConstantsdarkThemeT3.backgroundBoxColor,
        child: page);
  }
}
