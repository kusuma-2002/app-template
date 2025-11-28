import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../constants/color_constants.dart';

Widget customBackButton(BuildContext context, {bool isWhite = false}) {
  return GestureDetector(
      onTap: () => Get.back(),
      child: Padding(
        padding: EdgeInsets.only(left: 10.w),
        child: IconButton(
          icon: SvgPicture.asset(
            height: 14.h,
            width: 14.h,
            'lib/assets/icons/luxe/arrow_back.svg',
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsThemeT3.subtextColor
                : ColorConstantsdarkThemeT3.textColor,
          ),
          onPressed: () => Get.back(),
        ),
      ));
}
