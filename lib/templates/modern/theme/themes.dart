import 'package:flutter/material.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/templates/modern/theme/widget_theme/appbar_theme.dart';
import 'package:new_big_boss/templates/modern/theme/widget_theme/checkbox_theme.dart';
import 'package:new_big_boss/templates/modern/theme/widget_theme/text_theme.dart';

class UAppTheme {
  // private constructor
  UAppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    iconTheme: const IconThemeData(),
    fontFamily: 'Plus Jakarta Sans',
    brightness: Brightness.light,
    primaryColor: ColorConstantsTheme.primaryColor,
    disabledColor: ColorConstantsTheme.disabledColor,
    
   
    scaffoldBackgroundColor: ColorConstantsTheme.backgroundBoxColor,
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
    primaryColor: ColorConstantsdarkTheme.primaryColor,
    disabledColor: ColorConstantsTheme.disabledColor,
    textTheme: UTextTheme.darkTextTheme,
    
    scaffoldBackgroundColor: ColorConstantsTheme.textColor,
    appBarTheme: UAppBarTheme.darkAppBarTheme,
    checkboxTheme: UCheckboxTheme.darkCheckboxTheme,
    
    // elevatedButtonTheme: UElevatedButtonTheme.darkElevatedButtonTheme,
    // outlinedButtonTheme: UOutlinedButtonTheme.darkOutlinedButtonTheme,
    // inputDecorationTheme: UTextFormFieldTheme.darkInputDecorationTheme,
  );
}