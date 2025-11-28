// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The ColorConstants class stores colors, gradients, and shadow styles for the app.
// It simplifies managing UI colors and effects in one place.

// Modifications:

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/mini_func.dart';

class ColorConstants {
// theme 01 // lemoade
  static Color primaryColor = const Color(0xFF106297); //
  static Color primaryTextColor = const Color(0xFF106297); //

  static Color primaryIconColor = const Color(0xFF106297); //

  static Color primaryLightColor = const Color(0xFF99DBF5); //
  static Color backgroundBoxColor = const Color(0xFFE1E1E1); //
  static Color boxColor = const Color(0xFFFFFFFF); //
  static Color ordersBorderColor = const Color(0xFFD3E1EA);
  static Color textColor = const Color(0xFFFFFFFF); //

  static Color secondaryTextColor = const Color(0xFF7A7A7A); //
  static Color secondaryColor = const Color(0xFFE67E22); //
  static Color scaffoldBgColor = const Color(0xFFF4F7F9); //

  static Color buttonTextcolor = const Color(0xFFFFFFFF); //
  static Color buttonBackColor = const Color(0xFF106297); //

  static Color greyBorder = const Color(0xFFEEEEEE); //
  static bool isDark = false;
  static bool isNewDark = true;
  static Color lightShadowColor = const Color(0xFFF8F4E4); //
  static Color redDark = const Color(0xFFED1B24); //

  static Color redExrtraDark = const Color(0xFFB40000); //
  static Color purpleColor = const Color(0xFF6750A4); //

  static Color bigTextColor = const Color(0xFF0F0F0F); //

  static Color textNeutral = const Color(0xFF0F0F0F); //
  static Color backButtonBackGroundColor = const Color(0xFFFFFFFF); //
  static Color invoiceColor = const Color(0xFF208123); //

  static List<BoxShadow> boxShadow = [
    BoxShadow(blurRadius: 20.r, spreadRadius: 0, color: lightShadowColor),
    BoxShadow(blurRadius: 20.r, spreadRadius: 10, color: lightShadowColor)
  ]; // change for green theme
  static List<BoxShadow> lightBlackShadow = [
    BoxShadow(
        color: textNeutral.withOpacity(0.25),
        blurRadius: 4.r,
        offset: const Offset(0, 4))
  ];
  static LinearGradient whiteGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [textColor, const Color(0x80FFFFFF)]);

  static List<BoxShadow> lightBoxShadow = [
    BoxShadow(
        blurRadius: 2,
        spreadRadius: 1,
        color: lightShadowColor.withOpacity(0.3))
  ];

  static Color redColor = const Color(0xFFC04C51); //

  static Color greenColor = const Color(0xFF208123); //

  static Color priceColor = const Color(0xFF208123); //
}

// Green theme
// class ColorConstants {
//   static Color primaryColor = const Color(0xFFFFFFFF);
//   //  const Color.fromRGBO(255, 255, 255, 1);
//   static Color primaryTextColor = const Color(0xFF00603A);
//   //  const Color.fromRGBO(0, 96, 58, 1);
//   static Color primaryIconColor = const Color(0xFF00603A);
//   // const Color.fromRGBO(0, 96, 58, 1);
//   static Color backgroundBoxColor = const Color(0xFFE1E1E1);
//   static Color boxColor = const Color(0xFFFFFFFF);
//   static Color textColor = const Color(0xFFFFFFFF);
//   static Color secondaryTextColor = const Color(0xFF9DAFBB);
//   static Color scaffoldBgColor = const Color(0xFF00603A);
//   static Color buttonTextcolor = const Color(0xFF00603A);
//   static Color buttonBackColor = const Color(0xFFFFFFFF);
//   static Color greyBorder = const Color(0xFFEEEEEE);
//   static Color redDark = const Color(0xFFED1B24);
//   static Color redExrtraDark = const Color(0xFFB40000);
//   static Color bigTextColor = const Color(0xFFFFFFFF);
//   static Color textNeutral = const Color(0xFF0F0F0F);
//   static Color backButtonBackGroundColor = const Color(0xFF0F0F0F);
//   static Color invoiceColor = const Color(0xFFFFFFFF);
//   static Color redColor = const Color(0xFFC04C51);
//   static Color greenColor = const Color(0xFF0B730F);
//   //  const Color.fromARGB(255, 32, 129, 35);
//   static Color priceColor = const Color(0xFFFFFFFF);
//   static bool isDark = false;
//   static bool isNewDark = true;
//   static Color secondaryColor = const Color(0xFFE67E22); //not using in green
//   static Color primaryLightColor = const Color(0xFF99DBF5);
//   static Color lightShadowColor = const Color(0xFFF8F4E4);
//   static Color purpleColor = Color(0xFF6750A4);
//   // const Color.fromRGBO(103, 80, 164, 1)
//   static Color ordersBorderColor = Color(0xFFD3E1EA);
//   static List<BoxShadow> boxShadow = [
//     // BoxShadow(blurRadius: 30.r, spreadRadius: 0, color: lightShadowColor),
//     // BoxShadow(
//     //     blurRadius: 30.r,
//     //     spreadRadius: 5,
//     //     color: const Color.fromARGB(10, 0, 0, 0))
//   ];
//   static List<BoxShadow> lightBlackShadow = [
//     BoxShadow(
//         color: textNeutral.withOpacity(0.25),
//         blurRadius: 4.r,
//         offset: const Offset(0, 4))
//   ];
//   static LinearGradient whiteGradient = const LinearGradient(
//       begin: Alignment.topCenter,
//       end: Alignment.bottomCenter,
//       colors: [Color(0xFFFFFFFF), Color(0x80FFFFFF)]);

//   static List<BoxShadow> lightBoxShadow = [
//     // BoxShadow(
//     //     blurRadius: 2,
//     //     spreadRadius: 1,
//     //     color: lightShadowColor.withOpacity(0.3))
//   ];
// }

class ColorConstantsTheme {
  static bool isDark = false;
  static Color redColor = fromHex("#c04c51");
  static Color redDark = const Color.fromRGBO(237, 27, 36, 1);
  static Color redExrtraDark = const Color.fromRGBO(180, 0, 0, 1);
  static Color greenColor = const Color.fromARGB(255, 32, 129, 35);
  static Color lightShadowColor = const Color.fromRGBO(248, 244, 228, 1);
  static bool isNewDark = true;
  static Color scaffoldBgColor = const Color.fromRGBO(255, 253, 246, 1);

  static List<BoxShadow> lightBoxShadow = [
    BoxShadow(
        blurRadius: 2,
        spreadRadius: 1,
        color: lightShadowColor.withOpacity(0.3))
  ];
  static LinearGradient whiteGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.white, Color.fromRGBO(255, 255, 255, 0.5)]);
  static List<BoxShadow> boxShadow = [
    BoxShadow(blurRadius: 30.r, spreadRadius: 0, color: lightShadowColor),
    BoxShadow(
        blurRadius: 30.r,
        spreadRadius: 5,
        color: const Color.fromARGB(10, 0, 0, 0))
  ];

  static List<BoxShadow> lightBlackShadow = [
    BoxShadow(
        color: Colors.black.withOpacity(0.25),
        blurRadius: 4.r,
        offset: const Offset(0, 4))
  ];

// theme 01 // lemoade
  // static Color primaryColor = const Color.fromRGBO(16, 98, 151, 1);
  static Color backgroundBoxColor = const Color(0xFFFFFFFF);
  static Color primaryColor = const Color(0xFF007C48);

  static Color textColor = const Color(0xFF1C1B1B);
  static Color subtextColor = const Color(0xFF6F7384);
  static Color inputTextcolor = const Color(0xFF030303);
  static Color inputTextBoxBorderColor = const Color(0xFF6F7384);
  static Color iconColor = const Color(0xFF141B34);
  static Color deleteIconColor = const Color(0xFFEE4D4D);
  static Color borderColor = const Color.fromRGBO(244, 245, 253, 1);
  static Color disabledColor = const Color(0xFFC0C0C0);
  static Color greyColor = const Color.fromRGBO(111, 115, 132, 1);
}

// yellow color temp ->1
// static Color primaryColor = const Color(0xFFBE8A03);
// red color temp ->1
// static Color primaryColor = const Color(0xFFB60000);
class ColorConstantsdarkTheme {
// theme 02 // lemoade

  static Color backgroundBoxColor = const Color(0xFF1C1B1B);
  static Color primaryColor = const Color(0xFF08E488);

  static Color textColor = const Color(0xFFFFFFFF);
  static Color subtextColor = const Color(0xFFC0C0C0);
  static Color inputTextcolor = const Color(0xFF030303);
  static Color inputTextBoxBorderColor = const Color(0xFF6F7384);
  static Color iconColor = const Color(0xFF141B34);
  static Color deleteIconColor = const Color(0xFFEE4D4D);
  static Color greyColor = const Color.fromRGBO(192, 192, 192, 1);
}

// yellow color dark temp -> 2
// static Color primaryColor = Color(0xFFFCDE0E);
// red color dark temp -> 2
// static Color primaryColor = Color(0xFFE50914);
class ColorConstantsThemeT2 {
  static Color lightShadowColor = const Color.fromRGBO(248, 244, 228, 1);
  static Color scaffoldBgColor = const Color.fromRGBO(255, 253, 246, 1);

  static LinearGradient whiteGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.white, Color.fromRGBO(255, 255, 255, 0.5)]);
  static List<BoxShadow> boxShadow = [
    BoxShadow(blurRadius: 30.r, spreadRadius: 0, color: lightShadowColor),
    BoxShadow(
        blurRadius: 30.r,
        spreadRadius: 5,
        color: const Color.fromARGB(10, 0, 0, 0))
  ];
// theme 01 // lemoade
  // static Color primaryColor = const Color.fromRGBO(16, 98, 151, 1);
  static Color backgroundBoxColor = Colors.white;
  static Color loginColor = const Color(0xFFF4F7F9);

  // primaryColor
  // Purple theme primryclr (Light)
  // static Color primaryColor = const Color(0xFF4F378A);

  // Green theme primryclr (Light)
  static Color primaryColor = const Color(0xFF008807);

  // Brown theme primryclr (light)
  // static Color primaryColor = const Color(0xFF622E00);

  // Pink theme primryclr (light)
  // static Color primaryColor = const Color(0xFFDE0089);

  // Blue theme primryclr (light)
  // static Color primaryColor = const Color(0xFF005475);

  // Productcardcolor
  // Purple theme productCardColor (Light)
  // static Color productCardColor = const Color(0xFFF3EEFF);

  // Green theme productCardColor (Light)
  static Color productCardColor = const Color(0xFFE7F4E8);

  // Brown theme productCardColor (Light)
  // static Color productCardColor = const Color(0xFFF5EEE8);

  // Pink theme productCardColor (Light)
  // static Color productCardColor = const Color(0xFFF3E0EC);

  // Blue theme productCardColor (Light)
  // static Color productCardColor = const Color(0xFFECF4F7);

  static Color blurPrimary = const Color.fromRGBO(79, 55, 138, 0.5);
  static Color textColor = const Color(0xFF1C1B1B);
  static Color subtextColor = const Color(0xFF6F7384);
  static Color inputTextcolor = const Color(0xFF030303);
  static Color buttontextcolor = const Color(0xFFFFFFFF);
  static Color inputTextBoxBorderColor = const Color(0xFF6F7384);
  static Color iconColor = const Color(0xFF141B34);
  static Color deleteIconColor = const Color(0xFFEE4D4D);
  static Color borderColor = const Color.fromRGBO(202, 196, 208, 1);
  static Color disabledColor = const Color(0xFFC0C0C0);
  static Color cardColor = const Color(0xFF79747E);
  static Color redColor = fromHex("#c04c51");
  static Color redDark = const Color.fromRGBO(237, 27, 36, 1);
  static Color greenColor = const Color.fromARGB(255, 32, 129, 35);
}

class ColorConstantsdarkThemeT2 {
// theme 02 // lemoade
  static Color borderColor = const Color.fromRGBO(121, 116, 126, 1);
  static Color backgroundBoxColor = const Color.fromRGBO(50, 47, 53, 1);

  // primaryColor
  // Purple theme primryclr (dark)
  // static Color primaryColor = const Color(0xFFD0BCFF);

  // Green theme primryclr (dark)
  static Color primaryColor = const Color(0xFF80FF86);

  //  Brown theme primryclr (dark)
  // static Color primaryColor = const Color(0xFFFFBC81);

  // Pink theme primryclr (dark)
  // static Color primaryColor = const Color(0xFFFF94D6);

  // Blue theme primryclr (dark)
  // static Color primaryColor = const Color(0xFF80DBFF);

  // Blue theme primryclr (dark)
  // static Color primaryColor = const Color(0xFF80DBFF);

  // Productcardcolor
  // Purple theme productCardColor (dark)
  // static Color productCardColor = const Color(0xFF6750A4);

  // Green theme productCardColor (dark)
  static Color productCardColor = const Color(0xFF80FF86);

  // Brown theme productCardColor (dark)
  // static Color productCardColor = const Color(0xFFFFBC81);

  // Pink theme productCardColor (dark)
  // static Color productCardColor = const Color(0xFFFF94D6);

  // Blue theme primryclr (dark)
  // static Color productCardColor = const Color(0xFF80DBFF);

  static Color textColor = const Color(0xFFFFFFFF);
  static Color subtextColor = const Color(0xFFC0C0C0);
  static Color inputTextcolor = const Color(0xFF030303);
  static Color buttontextcolor = const Color(0xFF322F35);
  static Color inputTextBoxBorderColor = const Color(0xFF6F7384);
  static Color iconColor = const Color(0xFF141B34);
  static Color deleteIconColor = const Color(0xFFEE4D4D);
  static Color cardColor = const Color(0xFF79747E);
}

// Green theme (Light)

class ColorConstantsThemeT3 {
  static Color lightShadowColor = const Color.fromRGBO(248, 244, 228, 1);
  static Color scaffoldBgColor = const Color.fromRGBO(255, 253, 246, 1);
  static Color redExrtraDark = const Color.fromRGBO(180, 0, 0, 1);

  static List<BoxShadow> lightBlackShadow = [
    BoxShadow(
        color: Colors.black.withOpacity(0.25),
        blurRadius: 4.r,
        offset: const Offset(0, 4))
  ];
  static LinearGradient whiteGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.white, Color.fromRGBO(255, 255, 255, 0.5)]);
  static List<BoxShadow> boxShadow = [
    BoxShadow(blurRadius: 30.r, spreadRadius: 0, color: lightShadowColor),
    BoxShadow(
        blurRadius: 30.r,
        spreadRadius: 5,
        color: const Color.fromARGB(10, 0, 0, 0))
  ];
  static Color redColor = fromHex("#c04c51");
  static Color redDark = const Color.fromRGBO(237, 27, 36, 1);
  static Color greenColor = const Color.fromARGB(255, 32, 129, 35);

  static Color backgroundBoxColor = const Color(0xFFFFFFFF);
  // static Color primaryColor = const Color(0xFF008A7F);

  // static LinearGradient primaryGradient = const LinearGradient(
  //   begin: Alignment.topCenter,
  //   end: Alignment.bottomCenter,
  //   colors: [Color(0xFFFFFFFF), Color(0xFFA9F4D7)],
  // );

  // static LinearGradient loginGradient = const LinearGradient(
  //   // CHECK
  //   begin: Alignment.topCenter,
  //   end: Alignment.bottomCenter,
  //   colors: [Color(0xFF65EBB7), Color(0xFF0079A6)],
  // );

  static LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryGradientStartingColor, primaryGradientEndingColor],
  );
  static LinearGradient loginGradient = LinearGradient(
    // CHECK
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [loginGradientStartingColor, loginGradientEndingColor],
  );
  static Color primaryColor = const Color(0xFF008A7F);
  static Color primaryGradientStartingColor =
      const Color(0xFFFFFFFF); //are colors same
  static Color primaryGradientEndingColor = const Color(0xFF65EBB7);
  static Color loginGradientStartingColor = const Color(0xFF65EBB7);
  static Color loginGradientEndingColor = const Color(0xFF0079A6);

  static Color emptyscreenColor = const Color(0xFFF6F6F6); // CHECK
  static Color textColor = const Color(0xFF1C1B1B);
  static Color subtextColor = const Color(0xFF5D5A59);
  static Color smalltextColor = const Color(0xFFA2A2A2); // CHECK
  static Color inputTextcolor = const Color(0xFF030303); // CHECK
  static Color buttontextcolor = const Color(0xFFFFFFFF); // CHECK
  static Color inputTextBoxBorderColor = const Color(0xFF6F7384);
  static Color iconColor = const Color(0xFF5D5A59);
  static Color deleteIconColor = const Color(0xFFB3261E);
  static Color borderColor = const Color(0xFFD4D4D4);
  static Color dividerColor = const Color(0xFFE4E4E4); // CHECK
  static Color disabledColor = const Color(0xFFC0C0C0); // CHECK
}

// orange color temp -> 3

//   static Color primaryColor = const Color(0xFFE46031);
//   static Color primaryGradientStartingColor = const Color(0xFFFFFFFF);
//   static Color primaryGradientEndingColor = const Color(0xFFFFAC37);
//   static Color loginGradientStartingColor = const Color(0xFFFFCD37);
//   static Color loginGradientEndingColor = const Color(0xFFFF6C37);

// blue color  temp -> 3

// static Color primaryColor = const Color(0xFF0056B3);
// static Color primaryGradientStartingColor = const Color(0xFFFFFFFF);
// static Color primaryGradientEndingColor = const Color(0xFF007BFF);
// static Color loginGradientStartingColor = const Color(0xFF6FB4FF);
// static Color loginGradientEndingColor = const Color(0xFF0052AA);
class ColorConstantsdarkThemeT3 {
// theme 02 // lemoade

  static Color backgroundBoxColor = const Color(0xFF1C1B1B);
  static Color primaryColor = const Color(0xFF18FFBA);

  static Color backColor = const Color(0xFF00B26D);

  static Color primartdarkColor = const Color(0xFF003C25);

  static LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      // Color(0xFF003C25), // Start at ~52%
      // Color(0xFF00B26D), // End at ~96%

      primartdarkColor,
      backColor,
    ],
    stops: const [
      0.5186, // 51.86%
      0.9647, // 96.47%
    ],
  );

  static Color textColor = const Color(0xFFFFFFFF);
  static Color subtextColor = const Color(0xFFC0C0C0);
  static Color subColor = const Color(0xFFD4D4D4);
  static Color subtexdarktColor = const Color(0xFF5D5A59);
  static Color inputTextcolor = const Color(0xFF030303);
  static Color buttontextcolor = const Color(0xFF1C1B1B);
  static Color inputTextBoxBorderColor = const Color(0xFF6F7384);
  static Color iconColor = const Color(0xFFF6F6F6);
  static Color deleteIconColor = const Color(0xFFFF6057);
}

//dark orange theme temp ->3
// static Color primaryColor = const Color(0xFFF8B750);
// static Color backColor = const Color(0xFFAF6B00);
// static Color primartdarkColor = Color(0xFF613C00);

// dark blue theme temp ->3
//  static Color primaryColor = const Color(0xFF009BD8);
// static Color backColor = const Color(0xFF007C9B);
// static Color primartdarkColor = const Color(0xFF004D76);

class ColorConstantsThemeT4 {
  // static Color primaryColorTop = Color(0xFFF0E089);
  // static Color primaryColorBottom = Color(0xFFA5995A);
  // static Color Cardbackground1 = Color.fromRGBO(250, 215, 91, 1);
  // static Color Cardbacground2 = Color.fromRGBO(125, 104, 36, 1);

  // static Color primaryColor = Color(0xFFFFEF99);
  // static Color secondary = Color(0xFFD9B700);
  // static Color borderBtn = Color(0xFFFAD75B);

  // static Color primaryTextColor = Color(0xFF2C2C2C);

  // static Color outlinePrimary = Color(0xFF7D6824);
  // static Color outlineSecondary = Color(0xFFFAD75B);
  // static Color carouselColor = Color(0xFFD4A574);

  // static Color background = Color(0xFFFFD700);

  // static Color border = Color(0xFFBCA800);

  // // Additional colors for the diamond theme
  // static Color goldAccent = Color(0xFFD4AF37);
  // static Color darkGold = Color(0xFFA5995A);
  // static Color textColor = const Color(0xFF1C1B1B);
  // static Color subtextColor = const Color(0xFFC0C0C0);
  // static Color lightColor = Color(0xFFFFF4D0);
  // static Color textbtn = Color(0xFFA5995A);
  // static Color text = const Color(0xFF4E3A08);
  // static Color backgroundBoxColor = Colors.white;

  // static Color deleteIconColor = const Color(0xFFEE4D4D);
  // static Color disabledColor = const Color(0xFFC0C0C0);

  // // Background and UI colors
  // static Color backgroundColor = Color(0xFFFFFFFF);
  // static Color cardBackground = Colors.white;
  // static Color textPrimary = Color(0xFF2C2C2C);
  // static Color textSecondary = Color(0xFF666666);
  // static Color borderColor = Color(0xFFE0E0E0);
  // static Color greyColor = Color(0xFF737373);

  // static Color cardColor = Color(0xFFF6F6F6);

  // // Button colors
  // static Color buttonGradientStart = Color(0xFFF0E089);
  // static Color buttonGradientEnd = Color(0xFFA5995A);
  // static Color buttonTextColor = Color(0xFF2C2C2C);

  // // Status colors
  // static Color errorColor = Color(0xFFE53E3E);
  // static Color successColor = Color(0xFF38A169);
  // static Color warningColor = Color(0xFFD69E2E);

  // // Gradient definitions
  // static LinearGradient primaryGradient = LinearGradient(
  //   begin: Alignment.topCenter,
  //   end: Alignment.bottomCenter,
  //   colors: [primaryColorTop, primaryColorBottom],
  // );
// static Color borderOne =  Color(0x26FFEF99);
  // static Color borderTwo = Color(0x26D9B700);
  // static Color textBody = Color(0xFFB8860B);
  // static LinearGradient buttonGradient = LinearGradient(
  //   begin: Alignment.topCenter,
  //   end: Alignment.bottomCenter,
  //   colors: [buttonGradientStart, buttonGradientEnd],
  // );

// Blue Color Light Theme

  static Color primaryColorTop = Color(0xFFE2FFF8);
  static Color primaryColorBottom = Color(0xFF67A394);
  static Color Cardbackground1 = Color.fromRGBO(266, 255, 248, 1);
  static Color Cardbacground2 = Color.fromRGBO(103, 163, 148, 1);

  static Color primaryColor = Color(0xFF67A394);
  static Color secondary = Color(0xFF007658);
  static Color borderBtn = Color(0xFF007658);

  static Color primaryTextColor = Color(0xFFFFFFFF);

  static Color outlinePrimary = Color(0xFF007658);
  static Color outlineSecondary = Color(0xFF67A394);
  static Color background = Color(0xFF007658);
  static Color border = Color(0xFF007658);
  static Color carouselColor = Color(0xFF007658);

  // Additional colors for the diamond theme
  static Color goldAccent = Color(0xFF67A394);
  static Color darkGold = Color(0xFF67A394);
  static Color textColor = const Color(0xFF1C1B1B);
  static Color subtextColor = const Color(0xFFC0C0C0);
  static Color lightColor = Color(0xFF67A394);
  static Color textbtn = Color(0xFF67A394);
  static Color text = const Color(0xFF000000);
  static Color backgroundBoxColor = Colors.white;

  static Color deleteIconColor = const Color(0xFFEE4D4D);
  static Color disabledColor = const Color(0xFFC0C0C0);

  // Background and UI colors
  static Color backgroundColor = Color(0xFFFFFFFF);
  static Color cardBackground = Colors.white;
  static Color textPrimary = Color(0xFF2C2C2C);
  static Color textSecondary = Color(0xFF666666);
  static Color borderColor = Color(0xFFE0E0E0);
  static Color greyColor = Color(0xFF737373);

  static Color cardColor = Color(0xFFF6F6F6);

  // Button colors
  static Color buttonGradientStart = Color(0xFF67A394);
  static Color buttonGradientEnd = Color(0xFF007658);
  static Color buttonTextColor = Color(0xFF2C2C2C);

  // Status colors
  static Color errorColor = Color(0xFFE53E3E);
  static Color successColor = Color(0xFF38A169);
  static Color warningColor = Color(0xFFD69E2E);

  // Gradient definitions
  static LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryColorTop, primaryColorBottom],
  );

  static LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [buttonGradientStart, buttonGradientEnd],
  );

  static Color borderOne = Color(0xFFE2FFF8);
  static Color borderTwo = Color(0xFF67A394);
  static Color textBody = Color(0xFFFFFFFF);
}

class ColorConstantsdarkThemeT4 {
  // Dark theme golden colors
  // static Color primaryColorTop = Color(0xFFD4AF37);
  // static Color primaryColorBottom = Color(0xFF8B7355);

  // static Color primaryTextColor=Color(0xFFFFFFFF);
  // static Color outlinePrimary = Color(0xFF7D6824);
  // static Color outlineSecondary = Color(0xFFFAD75B);

  // static Color primaryColor = Color(0xFFFFEF99);
  // static Color carouselColor =  Color(0xFFFFD700);
  // static Color secondary = Color(0xFFD9B700);

  // static const LinearGradient primaryBox = LinearGradient(
  //   begin: Alignment(-1.0, -0.017),
  //   end: Alignment(1.0, 0.017),
  //   colors: [
  //     Color(0xFFB78E22),
  //     Color(0xFFECCB58),
  //     Color(0xFFFFDE6D),
  //     Color(0xFFECCB58),
  //     Color(0xFFB78E22)
  //   ],
  //   stops: [0.0026, 0.2016, 0.50, 0.7984, 0.9974],
  // );

  //  static Color colorOne = Color(0xFFB78E22);
  // static Color colorTwo = Color(0xFFECCB58);
  // static Color colorThree =  Color(0xFFFFDE6D);
  // static Color colorFour = Color(0xFFECCB58);
  // static Color colorFive = Color(0xFFB78E22);

  // static LinearGradient primaryIconColor = LinearGradient(
  //   begin: Alignment(-1.0, -0.017),
  //   end: Alignment(1.0, 0.017),
  //   colors: [
  //     Color(0xFFB78E22),
  //     Color(0xFFECCB58),
  //     Color(0xFFFFDE6D),
  //     Color(0xFFECCB58),
  //     Color(0xFFB78E22),
  //   ],
  //   stops: [0.0026, 0.2016, 0.5, 0.7984, 0.9974],
  // );

// static Color border = Color(0xFFBCA800);
  static Color backgroundBoxColor = const Color.fromRGBO(50, 47, 53, 1);

  // Dark theme colors
  // static Color backgroundColor = const Color(0xFF000000);
  // static Color deleteIconColor = const Color(0xFFEE4D4D);
  // static Color cardBackground = const Color(0xFF2D2D2D);
  // static Color textPrimary = const Color(0xFFFFFFFF);
  // static Color textSecondary = const Color(0xFFB0B0B0);
  // static Color textbtn = const Color(0xFFA5995A);
  // // static Color text = const Color(0xFF4E3A08);
  // static Color darkGold = Color(0xFF584A00);
  // static Color borderColor = Color(0xFF404040);

  // // static Color lightColor =Color(0xFF4F4B33);
  // static Color subtextColor = const Color(0xFFC0C0C0);
  // static Color greyColor = const Color(0xFF6F7384);
  // // Button colors for dark theme
  // static Color buttonGradientStart = Color(0xFFD4AF37);
  // static Color buttonGradientEnd = Color(0xFF8B7355);
  // static Color buttonTextColor = Color(0xFF1A1A1A);

  // // Gradient definitions
  // static LinearGradient primaryGradient = LinearGradient(
  //   begin: Alignment.topCenter,
  //   end: Alignment.bottomCenter,
  //   colors: [primaryColorTop, primaryColorBottom],
  // );

  // static LinearGradient buttonGradient = LinearGradient(
  //   begin: Alignment.topCenter,
  //   end: Alignment.bottomCenter,
  //   colors: [buttonGradientStart, buttonGradientEnd],
  // );

  //dARK BLUE MODE

  static LinearGradient primaryIconColor = LinearGradient(
    begin: Alignment(-1.0, -0.017),
    end: Alignment(1.0, 0.017),
    colors: [
      Color(0xFF0ACFA4),
      Color(0xFF80FFE3),
      Color(0xFF80FFE3),
      Color(0xFF80FFE3),
      Color(0xFF0ACFA4),
    ],
    stops: [0.0026, 0.2016, 0.5, 0.7984, 0.9974],
  );

  static Color primaryColorTop = Color(0xFFC5FFF2);
  static Color primaryColorBottom = Color(0xFF0ACFA4);

  static Color primaryColor = Color(0xFF80FFE3);
  static Color secondary = Color(0xFF0ACFA4);
  static Color carouselColor = Color(0xFF0ACFA4);

  static Color colorOne = Color(0xFF0ACFA4);
  static Color colorTwo = Color(0xFF80FFE3);
  static Color colorThree = Color(0xFF80FFE3);
  static Color colorFour = Color(0xFF80FFE3);
  static Color colorFive = Color(0xFF0ACFA4);

  static Color primaryTextColor = Color(0xFF1C1B1F);
  static Color lightColor = Color(0xFF80FFE3);

  static Color outlinePrimary = Color(0xFF0ACFA4);
  static Color outlineSecondary = Color(0xFF80FFE3);

  static Color border = Color(0xFF0ACFA4);

  static LinearGradient primaryBox = LinearGradient(
    begin: Alignment(-1.0, -0.017),
    end: Alignment(1.0, 0.017),
    colors: [
      Color(0xFF0ACFA4),
      Color(0xFF80FFE3),
      Color(0xFF80FFE3),
      Color(0xFF80FFE3),
      Color(0xFF0ACFA4)
    ],
    stops: [0.0026, 0.2016, 0.50, 0.7984, 0.9974],
  );

  static Color borderBtn = Color(0xFF80FFE3);

  // static Color backgroundBoxColor = const Color.fromRGBO(50, 47, 53, 1);

  // // Dark theme colors
  static Color backgroundColor = const Color(0xFF000000);
  static Color deleteIconColor = const Color(0xFFEE4D4D);
  static Color cardBackground = const Color(0xFF2D2D2D);
  static Color textPrimary = const Color(0xFFFFFFFF);
  static Color textSecondary = const Color(0xFFB0B0B0);
  static Color textbtn = const Color(0xFF80FFE3);
  static Color text = const Color(0xFF000000);
  static Color darkGold = Color(0xFF0ACFA4);
  static Color borderColor = Color(0xFF404040);
  static Color subtextColor = const Color(0xFFC0C0C0);
  static Color greyColor = const Color(0xFF6F7384);
  // Button colors for dark theme
  static Color buttonGradientStart = Color(0xFF80FFE3);
  static Color buttonGradientEnd = Color(0xFF0ACFA4);
  static Color buttonTextColor = Color(0xFF1A1A1A);

  // // Gradient definitions
  static LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryColorTop, primaryColorBottom],
  );

  static LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [buttonGradientStart, buttonGradientEnd],
  );
}
