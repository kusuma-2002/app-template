// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The ThemeModel class defines the colors and appearance settings for an app's theme, including primary, secondary, and background colors.
// It also indicates whether the theme is dark mode or light mode.

// Modifications:




class ThemeModel {
  ThemeModel({
    // required this.themeID,
    required this.primaryColor,
    required this.primaryLightColor,
    required this.backgroundBoxColor,
    required this.textColor,
    required this.secondaryColor,
    required this.scaffoldBgColor,
    required this.isDark,
  });
  // late final int themeID;
  late final String primaryColor;
  late final String primaryLightColor;
  late final String backgroundBoxColor;
  late final String textColor;
  late final String secondaryColor;
  late final String scaffoldBgColor;
  late final bool isDark;
  
  ThemeModel.fromJson(Map<String, dynamic> json){
    // themeID = json['themeID'];
    primaryColor = json['primaryColor'];
    primaryLightColor = json['primaryLightColor'];
    backgroundBoxColor = json['backgroundBoxColor'];
    textColor = json['textColor'];
    secondaryColor = json['secondaryColor'];
    scaffoldBgColor = json['scaffoldBgColor'];
    isDark = json['isDark'];
  }

}