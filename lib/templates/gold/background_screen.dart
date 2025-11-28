import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_big_boss/constants/color_constants.dart';

class Backgroundscreen extends StatelessWidget {
  final Widget page;
  const Backgroundscreen({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT4.backgroundColor
          : ColorConstantsdarkThemeT4
              .backgroundColor, // Set a neutral background
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: isDarkMode
                ? RadialGradient(
                    center: Alignment.center,
                    radius: 0.88,
                    colors: [
                      ColorConstantsdarkThemeT4.primaryColorTop,
                      ColorConstantsdarkThemeT4.primaryColorBottom,
                    ],
                  )
                :  LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                    ColorConstantsThemeT4.primaryColorTop,
                      ColorConstantsThemeT4.primaryColorBottom,
                    ],
                  ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: 0.1,
                  child: Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image:
                            AssetImage("lib/assets/images/gold/logoback.png"),
                        repeat: ImageRepeat.repeat,
                        fit: BoxFit.none,
                      ),
                    ),
                  ),
                ),
              ),
              page,
            ],
          ),
        ),
      ),
    );
  }
}
