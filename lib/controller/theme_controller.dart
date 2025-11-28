import 'dart:convert';

import 'package:encrypt_shared_preferences/provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/string_constants.dart';
import 'package:new_big_boss/data/repositories/theme_repo.dart';
import 'package:new_big_boss/models/selected_theme_model.dart';
import 'package:new_big_boss/models/snapshot_model.dart';
import 'package:new_big_boss/utils/custom_logger.dart';
import '../constants/enum.dart';

import '../templates/minimalist/pages/home/home_page.dart' as base;
import '../templates/modern/pages/home/home_page.dart' as ecommerce;
import '../templates/professional/pages/home/home_page.dart' as template2;
import '../templates/luxe/pages/home/home_page.dart' as template3;
import '../templates/gold/pages/home/home_page.dart' as template4;

import '../templates/minimalist/utils/utils.dart' as base_route;
import '../templates/modern/utils/utils.dart' as ecommerce_route;
import '../templates/professional/utils/utils.dart' as template2_route;
import '../templates/luxe/utils/utils.dart' as template3_route;
import '../templates/gold/utils/utils.dart' as template4_route;

import '../templates/minimalist/utils/themes.dart' as base_theme;
import '../templates/modern/theme/themes.dart' as ecommerceTheme;
import '../templates/professional/theme/themes.dart' as template2Theme;
import '../templates/luxe/theme/themes.dart' as template3Theme;
import '../templates/gold/theme/themes.dart' as template4Theme;

// late AppThemeColors lightTheme;
// late AppThemeColors darkTheme;

final dummyThemeResponse = {
  "template": "TEMPLATE_2",
  "light": {
    "scaffoldBgColor": "0xFFF6F6F6",
    "primaryColor": "0xFF2196F3",
    "primaryLightColor": "0xFFBBDEFB",
    "textColor": "0xFF212121",
    "subtextColor": "0xFF757575",
    "inputTextcolor": "0xFF000000",
    "iconColor": "0xFF616161",
    "deleteColor": "0xFFD32F2F",
    "inputTextBoxBorderColor": "0xFFBDBDBD",
    "backgroundBoxColor": "0xFFFFFFFF",
    "borderColor": "0xFF9E9E9E",
    "primaryGradient": {
      "begin": "topCenter",
      "end": "bottomCenter",
      "colors": ["0xFF42A5F5", "0xFF1E88E5"],
      "stops": [0.0, 1.0]
    }
  },
  "dark": {
    "scaffoldBgColor": "rgba(18,18,18)",
    "primaryColor": "0xFF90CAF9",
    "primaryLightColor": "0xFFB3E5FC",
    "textColor": "0xFFFFFFFF",
    "subtextColor": "0xFFBDBDBD",
    "inputTextcolor": "0xFFFFFFFF",
    "iconColor": "0xFFE0E0E0",
    "deleteColor": "0xFFEF5350",
    "inputTextBoxBorderColor": "0xFF424242",
    "backgroundBoxColor": "0xFF121212",
    "borderColor": "0xFF757575",
    "primaryGradient": {
      "begin": "center",
      "end": "top",
      "colors": ["0xFF1E88E5", "0xFF0D47A1"],
      "stops": [0.0, 1.0]
    }
  }
};

class ThemeController extends GetxController {
  final EncryptedSharedPreferencesAsync prefs = Get.find();

  final ThemeRepository _repo = ThemeRepository();
  Templates? globalTemplate;

  //  api integration
  //  we need to create a model and need to assign the templates correspoding starting point
  Future<void> updateTheme(Map<String, dynamic> newThemeJson) async {
    // lightTheme = AppThemeColors.fromJson(newThemeJson['light']);
    // darkTheme = AppThemeColors.fromJson(newThemeJson['dark']);

    // force rebuild
    Get.forceAppUpdate(); // <- make sure GetMaterialApp re-runs
  }

  selectColorSetBasedOnTemplate({required Map<String, dynamic> themeJson}) {
    // final themeModel = SelectedThemeModel.fromJson(themeJson);
    final lightTheme = themeJson['light'];
    final darkTheme = themeJson['dark'];

    if (globalTemplate == Templates.luxe) {
      applyLightThemeLuxe(lightTheme);
      applyDarkThemeLuxe(darkTheme);
    } else if (globalTemplate == Templates.gold) {
      CustomLogger.debug("<<< light mode : $lightTheme >>>>");
      CustomLogger.debug("<<< dark mode : $darkTheme >>>>");

      applyLightThemeGold(lightTheme);
      applyDarkThemeGold(darkTheme);
    } else if (globalTemplate == Templates.professional) {
      applyLightThemeProfessional(lightTheme);
      applyDarkThemeProfessional(darkTheme);
    } else if (globalTemplate == Templates.modern) {
      applyLightThemeModern(lightTheme);
      applyDarkThemeModern(darkTheme);
    } else if (globalTemplate == Templates.minimalist) {
      applyThemeMinimalist(lightTheme);
    }
  }

  Widget getTemplateWidget() {
    //     String? localStoredTheme = await prefs.getString(StringConstants.APP_THEME);
    //     if(localStoredTheme!=null){
    // SelectedThemeModel theme =
    //       SelectedThemeModel.fromJson(jsonDecode(localStoredTheme));
    if (globalTemplate != null) {
      Templates template = globalTemplate!; //Templates.gold!;

      if (template == Templates.minimalist) {
        return const base.HomePage();
      } else if (template == Templates.modern) {
        return ecommerce.HomePage();
      } else if (template == Templates.professional) {
        return template2.HomePage();
      } else if (template == Templates.luxe) {
        return template3.HomePage();
      } else if (template == Templates.gold) {
        return const template4.HomePage();
      }
      return const base.HomePage();
    } else {
      return const base.HomePage();
    }
  }

  List<GetPage> getTemplateRoutes() {
    if (globalTemplate != null) {
      Templates template = globalTemplate!; //Templates.gold!;

      // globalTemplate!;

      if (template == Templates.minimalist) {
        return base_route.routesList;
      } else if (template == Templates.modern) {
        return ecommerce_route.routesList;
      } else if (template == Templates.professional) {
        return template2_route.routesList;
      } else if (template == Templates.luxe) {
        return template3_route.routesList;
      } else if (template == Templates.gold) {
        return template4_route.routesList;
      }
      return base_route.routesList;
    } else {
      return base_route.routesList;
    }
  }

  ThemeData? getLightTheme() {
    if (globalTemplate != null) {
      Templates template = globalTemplate!; //Templates.gold!;

      // globalTemplate!;

      if (template == Templates.minimalist) {
        return base_theme.UAppTheme.lightTheme;
      } else if (template == Templates.modern) {
        return ecommerceTheme.UAppTheme.lightTheme;
      } else if (template == Templates.professional) {
        return template2Theme.UAppTheme.lightTheme;
      } else if (template == Templates.luxe) {
        return template3Theme.UAppTheme.lightTheme;
      } else if (template == Templates.gold) {
        return template4Theme.UAppTheme.lightTheme;
      }
      return base_theme.UAppTheme.lightTheme;
    } else {
      return base_theme.UAppTheme.lightTheme;
    }
  }

  ThemeData getDarkTheme() {
    if (globalTemplate != null) {
      Templates template = globalTemplate!; //Templates.gold!;

      // globalTemplate!;
      if (template == Templates.minimalist) {
        return base_theme.UAppTheme.darkTheme;
      } else if (template == Templates.modern) {
        return ecommerceTheme.UAppTheme.darkTheme;
      } else if (template == Templates.professional) {
        return template2Theme.UAppTheme.darkTheme;
      } else if (template == Templates.luxe) {
        return template3Theme.UAppTheme.darkTheme;
      } else if (template == Templates.gold) {
        return template4Theme.UAppTheme.darkTheme;
      }
      return base_theme.UAppTheme.darkTheme;
    } else {
      return base_theme.UAppTheme.darkTheme;
    }
  }

  Future<SelectedThemeModel?> getAppTheme() async {
    SelectedThemeModel? theme;
    SnapshotModel response = await _repo.getTheme();
    if (response.statusCode == 200) {
      theme =
          SelectedThemeModel.fromJson(response.data as Map<String, dynamic>);
    }
    return theme;
  }

  setDefualtTheme() {}

  saveThemeLocally({required SelectedThemeModel theme}) {
    prefs.setString(StringConstants.APP_THEME, jsonEncode(theme.toJson()));
  }

  setTheme({required SelectedThemeModel theme}) {
    print(">>>> printing values :::::");
    // print(theme.toJson());
    print(theme.themes
        .where((v) => v.themeID == theme.themeID)
        .toList()
        .first
        .themeJSON);
    selectColorSetBasedOnTemplate(
        themeJson: theme.themes
            .where((v) => v.themeID == theme.themeID)
            .first
            .themeJSON);
    // overlaySnackBar(message: "Theme applied successfully");
  }

  void setDefaulTemplate() {
    globalTemplate = Templates.minimalist;
  }

  Future<void> saveThemeFromLocal() async {
    String? localStoredTheme = await prefs.getString(StringConstants.APP_THEME);
    print("localStoredTheme : $localStoredTheme");
    if (localStoredTheme != null) {
      try {
        SelectedThemeModel theme =
            SelectedThemeModel.fromJson(jsonDecode(localStoredTheme));
        Templates template = Templates.fromString(theme.template);
        globalTemplate = template;
        setTheme(theme: theme);
        // getAppTheme().then((v) {
        //     if (v != null) {
        //     saveThemeLocally(theme: v);
        //     // setTheme(theme: v);
        //   }
        // });
      } catch (e) {
        setDefaulTemplate();
      }
    } else {
      setDefaulTemplate();
    }
  }

  Future initTheme() async {
    final bool status = await InternetConnection().hasInternetAccess;
    if (status) {
      SelectedThemeModel? theme = await getAppTheme();
      if (theme != null) {
        Templates template = Templates.fromString(theme.template);
        globalTemplate = template;
        setTheme(theme: theme);
        saveThemeLocally(theme: theme);
      } else {
        saveThemeFromLocal();
      }
    } else {
      saveThemeFromLocal();
    }
  }
}

Color parseColor(String hexColor) {
  return Color(int.parse(hexColor));
}

Alignment parseAlignment(String alignment) {
  switch (alignment) {
    case 'topCenter':
      return Alignment.topCenter;
    case 'bottomCenter':
      return Alignment.bottomCenter;
    case 'topLeft':
      return Alignment.topLeft;
    case 'bottomRight':
      return Alignment.bottomRight;
    case 'center':
      return Alignment.center;
    default:
      return Alignment.topCenter;
  }
}

LinearGradient parseGradient(Map<String, dynamic> json) {
  return LinearGradient(
    begin: parseAlignment(json['begin']),
    end: parseAlignment(json['end']),
    colors: (json['colors'] as List).map((e) => parseColor(e)).toList(),
    stops: json['stops'] != null ? List<double>.from(json['stops']) : null,
  );
}

void applyLightThemeLuxe(Map<String, dynamic> theme) {
  // if (theme['backgroundBoxColor'] != null) {
  //   ColorConstantsThemeT3.backgroundBoxColor =
  //       parseColor(theme['backgroundBoxColor']);
  // }
  if (theme['primaryColor'] != null) {
    ColorConstantsThemeT3.primaryColor = parseColor(theme['primaryColor']);
  }
  if (theme['primaryGradient'] != null) {
    ColorConstantsThemeT3.primaryGradient =
        parseGradient(theme['primaryGradient']);
  }
  if (theme['loginGradient'] != null) {
    ColorConstantsThemeT3.loginGradient = parseGradient(theme['loginGradient']);
  }
  if (theme['primaryGradientStartingColor'] != null) {
    ColorConstantsThemeT3.primaryGradientStartingColor =
        parseColor(theme['primaryGradientStartingColor']);
  }
  if (theme['primaryGradientEndingColor'] != null) {
    ColorConstantsThemeT3.primaryGradientEndingColor =
        parseColor(theme['primaryGradientEndingColor']);
  }
  if (theme['loginGradientStartingColor'] != null) {
    ColorConstantsThemeT3.loginGradientStartingColor =
        parseColor(theme['loginGradientStartingColor']);
  }
  if (theme['loginGradientEndingColor'] != null) {
    ColorConstantsThemeT3.loginGradientEndingColor =
        parseColor(theme['loginGradientEndingColor']);
  }
  // if (theme['scaffoldBgColor'] != null) {
  //   ColorConstantsThemeT3.emptyscreenColor =
  //       parseColor(theme['scaffoldBgColor']);
  // }
  // if (theme['textColor'] != null) {
  //   ColorConstantsThemeT3.textColor = parseColor(theme['textColor']);
  // }
  // if (theme['subtextColor'] != null) {
  //   ColorConstantsThemeT3.subtextColor = parseColor(theme['subtextColor']);
  // }
  // if (theme['inputTextcolor'] != null) {
  //   ColorConstantsThemeT3.inputTextcolor = parseColor(theme['inputTextcolor']);
  // }

  // Hardcoded fallback
  ColorConstantsThemeT3.buttontextcolor = parseColor("0xFFFFFFFF");

  // if (theme['inputTextBoxBorderColor'] != null) {
  //   ColorConstantsThemeT3.inputTextBoxBorderColor =
  //       parseColor(theme['inputTextBoxBorderColor']);
  // }
  // if (theme['iconColor'] != null) {
  //   ColorConstantsThemeT3.iconColor = parseColor(theme['iconColor']);
  // }
  // if (theme['deleteColor'] != null) {
  //   ColorConstantsThemeT3.deleteIconColor = parseColor(theme['deleteColor']);
  // }
  // if (theme['borderColor'] != null) {
  //   ColorConstantsThemeT3.borderColor = parseColor(theme['borderColor']);
  // }

  // Optional defaults
  ColorConstantsThemeT3.dividerColor = parseColor("0xFFE4E4E4");
  ColorConstantsThemeT3.disabledColor = parseColor("0xFFC0C0C0");
}

void applyDarkThemeLuxe(Map<String, dynamic> theme) {
  // if (theme['backgroundBoxColor'] != null) {
  //   ColorConstantsdarkThemeT3.backgroundBoxColor =
  //       parseColor(theme['backgroundBoxColor']);
  // }
  if (theme['primaryColor'] != null) {
    ColorConstantsdarkThemeT3.primaryColor = parseColor(theme['primaryColor']);
  }
  if (theme['primaryGradient'] != null &&
      theme['primaryGradient']['colors'] != null &&
      theme['primaryGradient']['colors'][0] != null) {
    ColorConstantsdarkThemeT3.primartdarkColor =
        parseColor(theme['primaryGradient']['colors'][0]);
  }
  // if (theme['textColor'] != null) {
  //   ColorConstantsdarkThemeT3.textColor = parseColor(theme['textColor']);
  // }
  // if (theme['subtextColor'] != null) {
  //   ColorConstantsdarkThemeT3.subtextColor = parseColor(theme['subtextColor']);
  // }

  // Optional constant
  // ColorConstantsdarkThemeT3.subtexdarktColor = parseColor("0xFF5D5A59");

  // if (theme['inputTextcolor'] != null) {
  //   ColorConstantsdarkThemeT3.inputTextcolor =
  //       parseColor(theme['inputTextcolor']);
  // }

  // Hardcoded fallback
  // ColorConstantsdarkThemeT3.buttontextcolor = parseColor("0xFF1C1B1B");

  // if (theme['inputTextBoxBorderColor'] != null) {
  //   ColorConstantsdarkThemeT3.inputTextBoxBorderColor =
  //       parseColor(theme['inputTextBoxBorderColor']);
  // }
  // if (theme['iconColor'] != null) {
  //   ColorConstantsdarkThemeT3.iconColor = parseColor(theme['iconColor']);
  // }
  // if (theme['deleteColor'] != null) {
  //   ColorConstantsdarkThemeT3.deleteIconColor =
  //       parseColor(theme['deleteColor']);
  // }
  if (theme['backColor'] != null) {
    ColorConstantsdarkThemeT3.backColor = parseColor(theme['backColor']);
  }
  if (theme['primartdarkColor'] != null) {
    ColorConstantsdarkThemeT3.primartdarkColor =
        parseColor(theme['primartdarkColor']);
  }
}

void applyLightThemeGold(Map<String, dynamic> theme) {
  // if (theme['textColor'] != null) {
  //   ColorConstantsThemeT4.textColor = parseColor(theme['textColor']);
  //   ColorConstantsThemeT4.textPrimary = parseColor(theme['textColor']);
  // }

  // if (theme['subtextColor'] != null) {
  //   ColorConstantsThemeT4.subtextColor = parseColor(theme['subtextColor']);
  //   ColorConstantsThemeT4.textSecondary = parseColor(theme['subtextColor']);
  // }

  // if (theme['backgroundBoxColor'] != null) {
  //   ColorConstantsThemeT4.backgroundBoxColor =
  //       parseColor(theme['backgroundBoxColor']);
  // }

  // if (theme['deleteColor'] != null) {
  //   ColorConstantsThemeT4.deleteIconColor = parseColor(theme['deleteColor']);
  // }

  // ColorConstantsThemeT4.disabledColor = parseColor("0xFFC0C0C0");

  if (theme['primaryGradient'] != null) {
    ColorConstantsThemeT4.primaryGradient =
        parseGradient(theme['primaryGradient']);
  }

  if (theme['borderBtn'] != null) {
    ColorConstantsThemeT4.borderBtn = parseColor(theme['borderBtn']);
  }

  if (theme['borderOne'] != null) {
    ColorConstantsThemeT4.borderOne = parseColor(theme['borderOne']);
  }

  if (theme['borderTwo'] != null) {
    ColorConstantsThemeT4.borderTwo = parseColor(theme['borderTwo']);
  }

  if (theme['textBody'] != null) {
    ColorConstantsThemeT4.textBody = parseColor(theme['textBody']);
  }

  if (theme['primaryTextColor'] != null) {
    ColorConstantsThemeT4.borderBtn = parseColor(theme['primaryTextColor']);
  }

  // ColorConstantsThemeT4.greyColor = parseColor("0xFF737373");
  if (theme['primaryColorTop'] != null) {
    ColorConstantsThemeT4.primaryColorTop =
        parseColor(theme['primaryColorTop']);
  }
  if (theme['primaryColorBottom'] != null) {
    ColorConstantsThemeT4.primaryColorBottom =
        parseColor(theme['primaryColorBottom']);
  }
  if (theme['buttonGradientStart'] != null) {
    ColorConstantsThemeT4.buttonGradientStart =
        parseColor(theme['buttonGradientStart']);
  }
  if (theme['buttonGradientEnd'] != null) {
    ColorConstantsThemeT4.buttonGradientEnd =
        parseColor(theme['buttonGradientEnd']);
  }

  if (theme['primaryColor'] != null && theme['primaryLightColor'] != null) {
    ColorConstantsThemeT4.buttonGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        parseColor(theme['primaryColor']),
        parseColor(theme['primaryLightColor']),
      ],
    );
  }

  // ColorConstantsThemeT4.buttonTextColor = parseColor("0xFF2C2C2C");
  // ColorConstantsThemeT4.errorColor = parseColor("0xFFE53E3E");
  // ColorConstantsThemeT4.successColor = parseColor("0xFF38A169");
  // ColorConstantsThemeT4.warningColor = parseColor("0xFFD69E2E");
}

void applyDarkThemeGold(Map<String, dynamic> theme) {
  if (theme['backgroundBoxColor'] != null) {
    ColorConstantsdarkThemeT4.backgroundBoxColor =
        parseColor(theme['backgroundBoxColor']);
  }

  if (theme['colorOne'] != null) {
    ColorConstantsdarkThemeT4.colorOne = parseColor(theme['colorOne']);
  }
  if (theme['colorTwo'] != null) {
    ColorConstantsdarkThemeT4.colorTwo = parseColor(theme['colorTwo']);
  }
  if (theme['colorThree'] != null) {
    ColorConstantsdarkThemeT4.colorThree = parseColor(theme['colorThree']);
  }
  if (theme['colorFour'] != null) {
    ColorConstantsdarkThemeT4.colorFour = parseColor(theme['colorFour']);
  }
  if (theme['colorFive'] != null) {
    ColorConstantsdarkThemeT4.colorFive = parseColor(theme['colorFive']);
  }

  if (theme['primaryTextColor'] != null) {
    ColorConstantsdarkThemeT4.borderBtn = parseColor(theme['primaryTextColor']);
  }

  if (theme['deleteColor'] != null) {
    ColorConstantsdarkThemeT4.deleteIconColor =
        parseColor(theme['deleteColor']);
  }

  if (theme['subtextColor'] != null) {
    ColorConstantsdarkThemeT4.subtextColor = parseColor(theme['subtextColor']);
    ColorConstantsdarkThemeT4.textSecondary = parseColor(theme['subtextColor']);
  }

  if (theme['primaryBox'] != null) {
    ColorConstantsdarkThemeT4.primaryBox = LinearGradient(
        begin: Alignment(-1.0, -0.017),
        end: Alignment(1.0, 0.017),
        colors: [parseColor(theme['primaryBox'])]);
  }

  if (theme['inputTextBoxBorderColor'] != null) {
    ColorConstantsdarkThemeT4.greyColor =
        parseColor(theme['inputTextBoxBorderColor']);
  }

  if (theme['borderColor'] != null) {
    ColorConstantsdarkThemeT4.borderColor = parseColor(theme['borderColor']);
  }

  if (theme['textColor'] != null) {
    ColorConstantsdarkThemeT4.textPrimary = parseColor(theme['textColor']);
  }

  if (theme['primaryGradient'] != null) {
    ColorConstantsdarkThemeT4.primaryGradient =
        parseGradient(theme['primaryGradient']);
  }

  if (theme['primaryIconColor'] != null) {
    ColorConstantsdarkThemeT4.buttonGradient = LinearGradient(
      begin: Alignment(-1.0, -0.017),
      end: Alignment(1.0, 0.017),
      colors: [
        parseColor(theme['primaryIconColor']),
      ],
    );
  }

  if (theme['primaryColor'] != null && theme['primaryLightColor'] != null) {
    ColorConstantsdarkThemeT4.buttonGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        parseColor(theme['primaryColor']),
        parseColor(theme['primaryLightColor']),
      ],
    );
  }

  ColorConstantsdarkThemeT4.buttonTextColor = parseColor("0xFF1A1A1A");
}

void applyLightThemeProfessional(Map<String, dynamic> theme) {
  // if (theme['backgroundBoxColor'] != null) {
  //   ColorConstantsThemeT2.backgroundBoxColor =
  //       parseColor(theme['backgroundBoxColor']);
  // }
  if (theme['primaryColor'] != null) {
    ColorConstantsThemeT2.primaryColor = parseColor(theme['primaryColor']);
  }
  if (theme['productCardColor'] != null) {
    ColorConstantsThemeT2.productCardColor =
        parseColor(theme['productCardColor']);
  }
  // if (theme['blurPrimary'] != null) {
  //   ColorConstantsThemeT2.blurPrimary = parseColor(theme['blurPrimary']);
  // }
  // if (theme['textColor'] != null) {
  //   ColorConstantsThemeT2.textColor = parseColor(theme['textColor']);
  // }
  // if (theme['subtextColor'] != null) {
  //   ColorConstantsThemeT2.subtextColor = parseColor(theme['subtextColor']);
  // }
  // if (theme['inputTextcolor'] != null) {
  //   ColorConstantsThemeT2.inputTextcolor = parseColor(theme['inputTextcolor']);
  // }
  // if (theme['buttontextcolor'] != null) {
  //   ColorConstantsThemeT2.buttontextcolor =
  //       parseColor(theme['buttontextcolor']);
  // }
  // if (theme['inputTextBoxBorderColor'] != null) {
  //   ColorConstantsThemeT2.inputTextBoxBorderColor =
  //       parseColor(theme['inputTextBoxBorderColor']);
  // }
  // if (theme['iconColor'] != null) {
  //   ColorConstantsThemeT2.iconColor = parseColor(theme['iconColor']);
  // }
  // if (theme['deleteIconColor'] != null) {
  //   ColorConstantsThemeT2.deleteIconColor =
  //       parseColor(theme['deleteIconColor']);
  // }
  // if (theme['borderColor'] != null) {
  //   ColorConstantsThemeT2.borderColor = parseColor(theme['borderColor']);
  // }
  // if (theme['disabledColor'] != null) {
  //   ColorConstantsThemeT2.disabledColor = parseColor(theme['disabledColor']);
  // }
  // if (theme['cardColor'] != null) {
  //   ColorConstantsThemeT2.cardColor = parseColor(theme['cardColor']);
  // }
}

void applyDarkThemeProfessional(Map<String, dynamic> theme) {
  // if (theme['backgroundBoxColor'] != null) {
  //   ColorConstantsdarkThemeT2.backgroundBoxColor =
  //       parseColor(theme['backgroundBoxColor']);
  // }
  if (theme['primaryColor'] != null) {
    ColorConstantsdarkThemeT2.primaryColor = parseColor(theme['primaryColor']);
  }
  if (theme['productCardColor'] != null) {
    ColorConstantsdarkThemeT2.productCardColor =
        parseColor(theme['productCardColor']);
  }

  // if (theme['textColor'] != null) {
  //   ColorConstantsdarkThemeT2.textColor = parseColor(theme['textColor']);
  // }
  // if (theme['subtextColor'] != null) {
  //   ColorConstantsdarkThemeT2.subtextColor = parseColor(theme['subtextColor']);
  // }
  // if (theme['inputTextcolor'] != null) {
  //   ColorConstantsdarkThemeT2.inputTextcolor =
  //       parseColor(theme['inputTextcolor']);
  // }
  // if (theme['buttontextcolor'] != null) {
  //   ColorConstantsdarkThemeT2.buttontextcolor =
  //       parseColor(theme['buttontextcolor']);
  // }
  // if (theme['inputTextBoxBorderColor'] != null) {
  //   ColorConstantsdarkThemeT2.inputTextBoxBorderColor =
  //       parseColor(theme['inputTextBoxBorderColor']);
  // }
  // if (theme['iconColor'] != null) {
  //   ColorConstantsdarkThemeT2.iconColor = parseColor(theme['iconColor']);
  // }
  // if (theme['deleteIconColor'] != null) {
  //   ColorConstantsdarkThemeT2.deleteIconColor =
  //       parseColor(theme['deleteIconColor']);
  // }
  // if (theme['cardColor'] != null) {
  //   ColorConstantsdarkThemeT2.cardColor = parseColor(theme['cardColor']);
  // }
}

void applyLightThemeModern(Map<String, dynamic> theme) {
  // if (theme['backgroundBoxColor'] != null) {
  //   ColorConstantsTheme.backgroundBoxColor =
  //       parseColor(theme['backgroundBoxColor']);
  // }
  if (theme['primaryColor'] != null) {
    ColorConstantsTheme.primaryColor = parseColor(theme['primaryColor']);
  }
  // if (theme['textColor'] != null) {
  //   ColorConstantsTheme.textColor = parseColor(theme['textColor']);
  // }
  // if (theme['subtextColor'] != null) {
  //   ColorConstantsTheme.subtextColor = parseColor(theme['subtextColor']);
  // }
  // if (theme['inputTextcolor'] != null) {
  //   ColorConstantsTheme.inputTextcolor = parseColor(theme['inputTextcolor']);
  // }
  // if (theme['inputTextBoxBorderColor'] != null) {
  //   ColorConstantsTheme.inputTextBoxBorderColor =
  //       parseColor(theme['inputTextBoxBorderColor']);
  // }
  // if (theme['iconColor'] != null) {
  //   ColorConstantsTheme.iconColor = parseColor(theme['iconColor']);
  // }
  // if (theme['deleteColor'] != null) {
  //   ColorConstantsTheme.deleteIconColor = parseColor(theme['deleteColor']);
  // }
  // if (theme['borderColor'] != null) {
  //   ColorConstantsTheme.borderColor = parseColor(theme['borderColor']);
  // }
  // if (theme['disabledColor'] != null) {
  //   ColorConstantsTheme.disabledColor = parseColor(theme['disabledColor']);
  // }
  // if (theme['greyColor'] != null) {
  //   ColorConstantsTheme.greyColor = parseColor(theme['greyColor']);
  // }
}

void applyDarkThemeModern(Map<String, dynamic> theme) {
  // if (theme['backgroundBoxColor'] != null) {
  //   ColorConstantsdarkTheme.backgroundBoxColor =
  //       parseColor(theme['backgroundBoxColor']);
  // }
  if (theme['primaryColor'] != null) {
    ColorConstantsdarkTheme.primaryColor = parseColor(theme['primaryColor']);
  }
  // if (theme['textColor'] != null) {
  //   ColorConstantsdarkTheme.textColor = parseColor(theme['textColor']);
  // }
  // if (theme['subtextColor'] != null) {
  //   ColorConstantsdarkTheme.subtextColor = parseColor(theme['subtextColor']);
  // }
  // if (theme['inputTextcolor'] != null) {
  //   ColorConstantsdarkTheme.inputTextcolor =
  //       parseColor(theme['inputTextcolor']);
  // }
  // if (theme['inputTextBoxBorderColor'] != null) {
  //   ColorConstantsdarkTheme.inputTextBoxBorderColor =
  //       parseColor(theme['inputTextBoxBorderColor']);
  // }
  // if (theme['iconColor'] != null) {
  //   ColorConstantsdarkTheme.iconColor = parseColor(theme['iconColor']);
  // }
  // if (theme['deleteColor'] != null) {
  //   ColorConstantsdarkTheme.deleteIconColor = parseColor(theme['deleteColor']);
  // }
  // if (theme['greyColor'] != null) {
  //   ColorConstantsdarkTheme.greyColor = parseColor(theme['greyColor']);
  // }
}

void applyThemeMinimalist(Map<String, dynamic> theme) {
  if (theme['primaryColor'] != null) {
    ColorConstants.primaryColor = parseColor(theme['primaryColor']);
  }
  if (theme['ordersBorderColor'] != null) {
    ColorConstants.ordersBorderColor = parseColor(theme['ordersBorderColor']);
  }
  if (theme['priceColor'] != null) {
    ColorConstants.priceColor = parseColor(theme['priceColor']);
  }
  if (theme['invoiceColor'] != null) {
    ColorConstants.invoiceColor = parseColor(theme['invoiceColor']);
  }
  if (theme['backButtonBackGroundColor'] != null) {
    ColorConstants.backButtonBackGroundColor =
        parseColor(theme['backButtonBackGroundColor']);
  }
  if (theme['textNeutral'] != null) {
    ColorConstants.textNeutral = parseColor(theme['textNeutral']);
  }
  if (theme['bigTextColor'] != null) {
    ColorConstants.bigTextColor = parseColor(theme['bigTextColor']);
  }
  if (theme['greyBorder'] != null) {
    ColorConstants.greyBorder = parseColor(theme['greyBorder']);
  }
  if (theme['buttonBackColor'] != null) {
    ColorConstants.buttonBackColor = parseColor(theme['buttonBackColor']);
  }
  if (theme['buttonTextcolor'] != null) {
    ColorConstants.buttonTextcolor = parseColor(theme['buttonTextcolor']);
  }
  if (theme['secondaryTextColor'] != null) {
    ColorConstants.secondaryTextColor = parseColor(theme['secondaryTextColor']);
  }
  if (theme['primaryTextColor'] != null) {
    ColorConstants.primaryTextColor = parseColor(theme['primaryTextColor']);
  }
  if (theme['primaryIconColor'] != null) {
    ColorConstants.primaryIconColor = parseColor(theme['primaryIconColor']);
  }
  if (theme['primaryLightColor'] != null) {
    ColorConstants.primaryLightColor = parseColor(theme['primaryLightColor']);
  }
  if (theme['boxColor'] != null) {
    ColorConstants.boxColor = parseColor(theme['boxColor']);
  }
  if (theme['backgroundBoxColor'] != null) {
    ColorConstants.backgroundBoxColor = parseColor(theme['backgroundBoxColor']);
  }
  if (theme['textColor'] != null) {
    ColorConstants.textColor = parseColor(theme['textColor']);
  }
  if (theme['secondaryColor'] != null) {
    ColorConstants.secondaryColor = parseColor(theme['secondaryColor']);
  }
  if (theme['scaffoldBgColor'] != null) {
    ColorConstants.scaffoldBgColor = parseColor(theme['scaffoldBgColor']);
  }
  if (theme['greyBorder'] != null) {
    ColorConstants.greyBorder = parseColor(theme['greyBorder']);
  }
  if (theme['lightShadowColor'] != null) {
    ColorConstants.lightShadowColor = parseColor(theme['lightShadowColor']);
  }
  if (theme['redDark'] != null) {
    ColorConstants.redDark = parseColor(theme['redDark']);
  }
  if (theme['redExrtraDark'] != null) {
    ColorConstants.redExrtraDark = parseColor(theme['redExrtraDark']);
  }
  if (theme['purpleColor'] != null) {
    ColorConstants.purpleColor = parseColor(theme['purpleColor']);
  }
  if (theme['redColor'] != null) {
    ColorConstants.redColor = parseColor(theme['redColor']);
  }
  if (theme['greenColor'] != null) {
    ColorConstants.greenColor = parseColor(theme['greenColor']);
  }

  // White gradient
  if (theme['whiteGradientStart'] != null &&
      theme['whiteGradientEnd'] != null) {
    ColorConstants.whiteGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        parseColor(theme['whiteGradientStart']),
        parseColor(theme['whiteGradientEnd']),
      ],
    );
  }

  // // Shadows
  // ColorConstants.boxShadow = [
  //   BoxShadow(
  //     blurRadius: 30.r,
  //     spreadRadius: 0,
  //     color: ColorConstants.lightShadowColor,
  //   ),
  //   BoxShadow(
  //     blurRadius: 30.r,
  //     spreadRadius: 5,
  //     color: const Color.fromARGB(10, 0, 0, 0),
  //   ),
  // ];

  // ColorConstants.lightBlackShadow = [
  //   BoxShadow(
  //     color: Colors.black.withOpacity(0.25),
  //     blurRadius: 4.r,
  //     offset: const Offset(0, 4),
  //   )
  // ];

  // ColorConstants.lightBoxShadow = [
  //   BoxShadow(
  //     blurRadius: 2,
  //     spreadRadius: 1,
  //     color: ColorConstants.lightShadowColor.withOpacity(0.3),
  //   )
  // ];
}
