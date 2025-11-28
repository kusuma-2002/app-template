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
  final isLight = Theme.of(context).brightness == Brightness.light;

  return AppBar(
    backgroundColor: isLight
        ? ColorConstantsThemeT3.backgroundBoxColor
        : ColorConstantsdarkThemeT3.backgroundBoxColor,
    automaticallyImplyLeading: false,
    elevation: 0,
    titleSpacing: 0,
    centerTitle: true, // required for Android (iOS centers automatically)
    title: Stack(
      alignment: Alignment.center,
      children: [
        if (showBackButton)
          Align(
            alignment: Alignment.centerLeft,
            child: customBackButton(context),
          ),
        if (titleWidget != null)
          titleWidget
        else if (title != null)
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isLight
                  ? ColorConstantsThemeT3.textColor
                  : ColorConstantsdarkThemeT3.textColor,
              fontSize: 18.r,
              fontWeight: FontWeight.w600,
              fontFamily: "Lato",
            ),
            overflow: TextOverflow.ellipsis,
          )
        else
          SizedBox(height: 55.h),
      ],
    ),
    actions: additionalActions,
  );
}
