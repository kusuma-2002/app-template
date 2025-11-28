import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:new_big_boss/constants/color_constants.dart';

import '../../../widgets/app_bar.dart';

class EmtyNotificationPage extends StatefulWidget {
  const EmtyNotificationPage({super.key});

  @override
  State<EmtyNotificationPage> createState() => _EmtyNotificationPageState();
}

class _EmtyNotificationPageState extends State<EmtyNotificationPage> {
  late ScrollController scrollController;

  Widget emptyWidget() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsetsGeometry.only(top: 20),
          child: SizedBox(
            width: 311.w,
            child: SvgPicture.asset(
              fit: BoxFit.contain,
              Theme.of(context).brightness == Brightness.light
                  ? "lib/assets/icons/gold/notificationlight.svg"
                  : "lib/assets/icons/gold/notificationdark.svg",
            ),
          ),
        ),
        const SizedBox(
          height: 40,
        ),
        Text(
          "You're all caught up!",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 18.r,
                fontStyle: FontStyle.italic,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT4.subtextColor
                    : ColorConstantsdarkThemeT4.textPrimary,
                fontFamily: "Montserrat",
              ),
        ),
        Text(
          "Stay Tuned - Exclusive Deals And\nUpdates Coming Soon!",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontStyle: FontStyle.italic,
                fontSize: 16.r,
                color: ColorConstantsThemeT4.backgroundColor,
                fontFamily: "Montserrat",
                fontWeight: FontWeight.w700,
              ),
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: customAppBar(
        context,
        title: "Notifications",
        centerTitle: true,
        showBackButton: true,
      ),
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT4.darkGold
          : ColorConstantsdarkThemeT4.darkGold,
      body: Center(
        child: emptyWidget(),
      ),
    );
  }
}
