import 'package:flutter/material.dart';

class AppThemeColors {
  final Color backgroundBoxColor;
  final Color primaryColor;
  final Color scaffoldBgColor;
  final Color primaryLightColor;
  final Color textColor;
  final Color subtextColor;
  final Color inputTextcolor;
  final Color iconColor;
  final Color deleteColor;
  final Color inputTextBoxBorderColor;
  final Color borderColor;
  final Gradient? primaryGradient;

  AppThemeColors({
    required this.scaffoldBgColor,
    required this.primaryColor,
    required this.primaryLightColor,
    required this.textColor,
    required this.subtextColor,
    required this.inputTextcolor,
    required this.iconColor,
    required this.deleteColor,
    required this.inputTextBoxBorderColor,
    required this.backgroundBoxColor,
    required this.borderColor,
    required this.primaryGradient,
  });

  factory AppThemeColors.fromJson(Map<String, dynamic> json) {
    return AppThemeColors(
      backgroundBoxColor: _parseColor(json["backgroundBoxColor"]),
      primaryColor: _parseColor(json["primaryColor"]),
      scaffoldBgColor: _parseColor(json["scaffoldBgColor"]),
      primaryLightColor: _parseColor(json["primaryLightColor"]),
      textColor: _parseColor(json["textColor"]),
      subtextColor: _parseColor(json["subtextColor"]),
      inputTextcolor: _parseColor(json["inputTextcolor"]),
      iconColor: _parseColor(json["iconColor"]),
      deleteColor: _parseColor(json["deleteColor"]),
      inputTextBoxBorderColor: _parseColor(json["inputTextBoxBorderColor"]),
      borderColor: _parseColor(json["borderColor"]),
      primaryGradient: _parseGradient(json["primaryGradient"]),
    );
  }

  static Color _parseColor(String? colorString) {
    if (colorString == null || colorString.isEmpty) return Colors.transparent;
    if (colorString.startsWith("rgba")) {
      final values = colorString
          .replaceAll(RegExp(r'rgba|\(|\)|\s'), '')
          .split(',')
          .map((e) => int.parse(e))
          .toList();
      return Color.fromRGBO(values[0], values[1], values[2], values[2] / 255.0);
    }
    return Color(int.parse(colorString.replaceAll("0x", ""), radix: 16));
  }

  static Gradient? _parseGradient(Map<String, dynamic>? json) {
    if (json == null) return null;

    Alignment begin = _parseAlignment(json['begin']);
    Alignment end = _parseAlignment(json['end']);
    List<Color> colors = (json['colors'] as List).map((e) => _parseColor(e)).toList();
    List<double> stops = (json['stops'] as List).map((e) => (e as num).toDouble()).toList();

    return LinearGradient(
      begin: begin,
      end: end,
      colors: colors,
      stops: stops,
    );
  }

  static Alignment _parseAlignment(String direction) {
    switch (direction) {
      case "topCenter":
        return Alignment.topCenter;
      case "bottomCenter":
        return Alignment.bottomCenter;
      case "center":
        return Alignment.center;
      case "top":
        return Alignment.topCenter;
      default:
        return Alignment.center;
    }
  }

}