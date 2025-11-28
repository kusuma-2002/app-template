// import 'package:flutter/material.dart';
// import 'package:new_big_boss/constants/color_constants.dart';
// import 'package:new_big_boss/templates/template3/theme/widget_theme.dart/appbar_theme.dart';
// import 'package:new_big_boss/templates/template3/theme/widget_theme.dart/checkbox_theme.dart';
// import 'package:new_big_boss/templates/template3/theme/widget_theme.dart/text_theme.dart';

// class UAppTheme {

//   static ThemeData lightTheme = ThemeData(
//     useMaterial3: true,
//     iconTheme: const IconThemeData(),
//     fontFamily: 'Plus Jakarta Sans',
//     brightness: Brightness.light,
//     primaryColor: ColorConstantsTheme.primaryColor,
//     disabledColor: ColorConstantsTheme.disabledColor,

//     scaffoldBackgroundColor: ColorConstantsTheme.backgroundBoxColor,
//    appBarTheme: UAppBarTheme.lightAppBarTheme,
//     checkboxTheme: UCheckboxTheme.lightCheckboxTheme,

//     // elevatedButtonTheme: UElevatedButtonTheme.lightElevatedButtonTheme,
//     // outlinedButtonTheme: UOutlinedButtonTheme.lightOutlinedButtonTheme,
//     // inputDecorationTheme: UTextFormFieldTheme.lightInputDecorationTheme,
//   );

//   static ThemeData darkTheme = ThemeData(
//     useMaterial3: true,
//     fontFamily: 'Plus Jakarta Sans',
//     brightness: Brightness.dark,
//     primaryColor: ColorConstantsdarkTheme.primaryColor,
//     disabledColor: ColorConstantsTheme.disabledColor,
//     textTheme: UTextTheme.darkTextTheme,

//     scaffoldBackgroundColor: ColorConstantsTheme.textColor,
//     appBarTheme: UAppBarTheme.darkAppBarTheme,
//     checkboxTheme: UCheckboxTheme.darkCheckboxTheme,

//     // elevatedButtonTheme: UElevatedButtonTheme.darkElevatedButtonTheme,
//     // outlinedButtonTheme: UOutlinedButtonTheme.darkOutlinedButtonTheme,
//     // inputDecorationTheme: UTextFormFieldTheme.darkInputDecorationTheme,
//   );
// }

import 'package:flutter/material.dart';
import 'package:new_big_boss/templates/modern/theme/widget_theme/checkbox_theme.dart';
import '../../../constants/color_constants.dart';
import 'widget_theme.dart/appbar_theme.dart';

class UAppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Plus Jakarta Sans',
    primaryColor: ColorConstantsThemeT3.primaryColor,
    // disabledColor: ColorConstantsTheme.disabledColor,
    scaffoldBackgroundColor: ColorConstantsThemeT3.backgroundBoxColor,
    appBarTheme: UAppBarTheme.lightAppBarTheme,
    checkboxTheme: UCheckboxTheme.lightCheckboxTheme,
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Plus Jakarta Sans',
    primaryColor: ColorConstantsdarkThemeT3.primaryColor,
    // disabledColor: ColorConstantsTheme.disabledColor,
    scaffoldBackgroundColor: ColorConstantsdarkThemeT3.backgroundBoxColor,
    appBarTheme: UAppBarTheme.darkAppBarTheme,
    checkboxTheme: UCheckboxTheme.darkCheckboxTheme,
  );
}
