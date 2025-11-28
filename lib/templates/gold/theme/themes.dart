import 'package:flutter/material.dart';
import 'package:new_big_boss/constants/color_constants.dart';

import 'widget_theme.dart/appbar_theme.dart';
import 'widget_theme.dart/checkbox_theme.dart';
import 'widget_theme.dart/text_theme.dart';

class UAppTheme {
  // private constructor
  UAppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    iconTheme: IconThemeData(),
    fontFamily: 'Plus Jakarta Sans',
    brightness: Brightness.light,
    primaryColor: ColorConstantsThemeT4.primaryColor,
    disabledColor: ColorConstantsThemeT4.disabledColor,

    scaffoldBackgroundColor: ColorConstantsThemeT4.backgroundBoxColor,
    appBarTheme: UAppBarTheme.lightAppBarTheme,
    checkboxTheme: UCheckboxTheme.lightCheckboxTheme,

    // elevatedButtonTheme: UElevatedButtonTheme.lightElevatedButtonTheme,
    // outlinedButtonTheme: UOutlinedButtonTheme.lightOutlinedButtonTheme,
    // inputDecorationTheme: UTextFormFieldTheme.lightInputDecorationTheme,
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Plus Jakarta Sans',
    brightness: Brightness.dark,
    primaryColor: ColorConstantsdarkThemeT4.primaryColor,
    disabledColor: ColorConstantsThemeT4.disabledColor,
    textTheme: UTextTheme.darkTextTheme,

    scaffoldBackgroundColor: ColorConstantsThemeT4.textColor,
    appBarTheme: UAppBarTheme.darkAppBarTheme,
    checkboxTheme: UCheckboxTheme.darkCheckboxTheme,

    // elevatedButtonTheme: UElevatedButtonTheme.darkElevatedButtonTheme,
    // outlinedButtonTheme: UOutlinedButtonTheme.darkOutlinedButtonTheme,
    // inputDecorationTheme: UTextFormFieldTheme.darkInputDecorationTheme,
  );
}
