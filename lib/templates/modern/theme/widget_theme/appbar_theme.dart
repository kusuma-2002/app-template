import 'package:flutter/material.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class UAppBarTheme {
  UAppBarTheme._();

  static final lightAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: ColorConstantsTheme.backgroundBoxColor,
    iconTheme: IconThemeData(color: ColorConstantsTheme.textColor),
    actionsIconTheme: IconThemeData(
      color: ColorConstantsTheme.textColor,
    ),
    titleTextStyle: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w500,
        color: ColorConstantsTheme.textColor,
        fontFamily: "Plus Jakarta Sans"),
  );
  static final darkAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: ColorConstantsTheme.textColor,
    iconTheme: IconThemeData(color: ColorConstantsTheme.backgroundBoxColor),
    actionsIconTheme:
        IconThemeData(color: ColorConstantsTheme.backgroundBoxColor),
    titleTextStyle: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w500,
        color: ColorConstantsTheme.backgroundBoxColor,
        fontFamily: "Plus Jakarta Sans"),
  );
}
