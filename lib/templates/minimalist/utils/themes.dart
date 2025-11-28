import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../constants/color_constants.dart';

class UAppTheme {
  UAppTheme._();

  static ThemeData lightTheme = ThemeData(
              useMaterial3: false,
              appBarTheme: AppBarTheme(
                  systemOverlayStyle: SystemUiOverlayStyle.dark,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  iconTheme: IconThemeData( color: ColorConstants.primaryColor)),
              scaffoldBackgroundColor: Colors.transparent,
              textTheme: GoogleFonts.blinkerTextTheme()
          );

  static ThemeData darkTheme = ThemeData(
          useMaterial3: false,
          appBarTheme: AppBarTheme(
              systemOverlayStyle: SystemUiOverlayStyle.dark,
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: IconThemeData( color: ColorConstants.primaryColor)),
          scaffoldBackgroundColor: Colors.transparent,
          textTheme: GoogleFonts.blinkerTextTheme()
      );
}