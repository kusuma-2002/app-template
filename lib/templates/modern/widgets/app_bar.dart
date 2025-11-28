import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import 'custom_back_button.dart';

AppBar customAppBar(
  BuildContext context, {
  String? title,
  Widget? titleWidget,
  bool centerTitle = false,
  VoidCallback? onBackPressed,
  bool showBackButton = false,
  List<Widget>? additionalActions,
  Color backgroundColor = Colors.white,
  Color titleColor = Colors.black,
  Widget? leading,
}) {
  return AppBar(
    backgroundColor: Theme.of(context).brightness == Brightness.light
        ? ColorConstantsTheme.backgroundBoxColor
        : ColorConstantsdarkTheme.backgroundBoxColor,
    centerTitle: centerTitle,
    titleSpacing: 0,
    leading: showBackButton
        ? Padding(
            padding: const EdgeInsets.only(left: 20),
            child: customBackButton(
              context,
            ),
          )
        : null,
    title: titleWidget ??
        (title != null
            ? Padding(
                padding:  EdgeInsets.only(left: 22.w),
                child: Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: "Plus Jakarta Sans",
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : SizedBox(height: 55.r)),
  );
}
