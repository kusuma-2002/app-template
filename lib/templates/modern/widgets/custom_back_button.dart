import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../constants/color_constants.dart';

Widget customBackButton(BuildContext context, {bool isWhite = false}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Get.back(),
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          // color: Theme.of(context).brightness == Brightness.light
          //     ? Colors.white
          //     : Colors.grey.shade800,
          borderRadius: BorderRadius.circular(12),
        ),
        child: SvgPicture.asset(
          Theme.of(context).brightness == Brightness.light
              ? 'lib/assets/icons/modern/line-arrow-left.svg'
              : 'lib/assets/icons/modern/line-arrow-left1.svg',
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsTheme.textColor
              : ColorConstantsdarkTheme.textColor,
        ),
      ),
    ),
  );
}
