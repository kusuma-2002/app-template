import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../constants/color_constants.dart';

Widget customBackButton(BuildContext context, {bool isWhite = false}) {
  return GestureDetector(
      onTap: () => Get.back(),
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: IconButton(
          icon: SvgPicture.asset(
            'lib/assets/icons/professional/arrow_back.svg',
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT2.textColor
                : ColorConstantsdarkThemeT2.textColor,
          ),
          onPressed: () => Get.back(),
        ),
      ));
}
