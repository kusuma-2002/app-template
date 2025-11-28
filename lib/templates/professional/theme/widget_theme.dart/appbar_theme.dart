import 'package:flutter/material.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class UAppBarTheme{
  UAppBarTheme._();

  static final lightAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: ColorConstantsThemeT2.backgroundBoxColor,

    iconTheme: IconThemeData(color:ColorConstantsThemeT2.textColor),
    actionsIconTheme: IconThemeData(color: ColorConstantsThemeT2.textColor, ),
    titleTextStyle: TextStyle(fontSize: 20.0, fontWeight: FontWeight.w500, color: ColorConstantsThemeT2.textColor,fontFamily: "Plus Jakarta Sans"),
  );
  static final darkAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: ColorConstantsThemeT2.textColor,

    iconTheme: IconThemeData(color: ColorConstantsThemeT2.backgroundBoxColor),
    actionsIconTheme: IconThemeData(color: ColorConstantsThemeT2.backgroundBoxColor),
    titleTextStyle: TextStyle(fontSize: 20.0, fontWeight: FontWeight.w500, color:ColorConstantsThemeT2.backgroundBoxColor,fontFamily: "Plus Jakarta Sans"),
  );
}