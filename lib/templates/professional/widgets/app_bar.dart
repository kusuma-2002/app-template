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
        ? ColorConstantsThemeT2.backgroundBoxColor
        : ColorConstantsdarkThemeT2.backgroundBoxColor,
    centerTitle: centerTitle,
    titleSpacing: 0,
    leading: showBackButton ? customBackButton(context) : null,
    title: titleWidget ??
        (title != null
            ? Padding(
              padding:  EdgeInsets.only(left: showBackButton ==true? 0:15.h),
              child: Text(
                title,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor,
                  fontSize: 20.r,
                  fontWeight: FontWeight.w700,
                  fontFamily: "Plus Jakarta Sans",
                ),
                overflow: TextOverflow.ellipsis,
              ),
            )
            : SizedBox(height: 55.r)),

    // 👇 Add custom bottom shadow
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(4.0),
      child: Container(
        height: 2.0,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 0,
              blurRadius: 1,
              offset: const Offset(0, 1),
            ),
          ],
        ),
      ),
    ),
  );
}
