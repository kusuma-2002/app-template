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
        ? ColorConstantsThemeT4.backgroundColor
        : ColorConstantsdarkThemeT4.backgroundColor,
    centerTitle: centerTitle,
    titleSpacing: 0,
    leading: showBackButton ? customBackButton(context) : null,
    title: titleWidget ??
        (title != null
            ? Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.textPrimary
                        : ColorConstantsdarkThemeT4.textPrimary,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Montserrat",
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : SizedBox(height: 55.r)),

    // 👇 Add custom bottom shadow
   
  );
}
