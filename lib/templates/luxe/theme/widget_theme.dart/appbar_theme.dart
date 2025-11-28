import 'package:flutter/material.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class UAppBarTheme {
  UAppBarTheme._();

  static final lightAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: ColorConstantsThemeT3.backgroundBoxColor,
    iconTheme: IconThemeData(color: ColorConstantsThemeT3.textColor),
    actionsIconTheme: IconThemeData(
      color: ColorConstantsThemeT3.textColor,
    ),
    titleTextStyle: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w500,
        color: ColorConstantsThemeT3.textColor,
        fontFamily: "Plus Jakarta Sans"),
  );
  static final darkAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: ColorConstantsdarkThemeT3.textColor,
    iconTheme:
        IconThemeData(color: ColorConstantsdarkThemeT3.backgroundBoxColor),
    actionsIconTheme:
        IconThemeData(color: ColorConstantsdarkThemeT3.backgroundBoxColor),
    titleTextStyle: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w500,
        color: ColorConstantsdarkThemeT3.backgroundBoxColor,
        fontFamily: "Plus Jakarta Sans"),
  );
}
