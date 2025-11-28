import 'dart:convert';

class SelectedThemeModel {
  final int memberID;
  final int templateID;
  final String template;
  final int themeID;
  final int createdBy;
  final int modifiedBy;
  final bool isActive;
  final List<ThemeModel> themes;

  SelectedThemeModel({
    required this.memberID,
    required this.templateID,
    required this.template,
    required this.themeID,
    required this.createdBy,
    required this.modifiedBy,
    required this.isActive,
    required this.themes,
  });

  factory SelectedThemeModel.fromJson(Map<String, dynamic> json) {
    return SelectedThemeModel(
      memberID: json['memberID'],
      templateID: json['templateID'],
      template: json['template'],
      themeID: json['themeID'],
      createdBy: json['createdBy'],
      modifiedBy: json['modifiedBy'],
      isActive: json['isActive'],
      themes: (json['themes'] as List<dynamic>)
          .map((e) => ThemeModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'memberID': memberID,
      'templateID': templateID,
      'template': template,
      'themeID': themeID,
      'createdBy': createdBy,
      'modifiedBy': modifiedBy,
      'isActive': isActive,
      'themes': themes.map((e) => e.toJson()).toList(),
    };
  }
}

class ThemeModel {
  final int themeID;
  final String themeName;
  final String themeColor;
  final String? darkThemeColor;
  final Map<String, dynamic> themeJSON;

  ThemeModel({
    required this.themeID,
    required this.themeName,
    required this.themeColor,
    this.darkThemeColor,
    required this.themeJSON,
  });

  factory ThemeModel.fromJson(Map<String, dynamic> json) {
    return ThemeModel(
      themeID: json['themeID'],
      themeName: json['themeName'],
      themeColor: json['themeColor'],
      darkThemeColor: json['darkThemeColor'],
      themeJSON: jsonDecode(json['themeJSON']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeID': themeID,
      'themeName': themeName,
      'themeColor': themeColor,
      'darkThemeColor': darkThemeColor,
      'themeJSON': jsonEncode(themeJSON),
    };
  }
}