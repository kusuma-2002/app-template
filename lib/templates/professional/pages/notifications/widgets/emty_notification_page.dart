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
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: SvgPicture.asset(
            fit: BoxFit.fill,
            Theme.of(context).brightness == Brightness.light
                ? "lib/assets/images/professional/notifications-light.svg"
                : "lib/assets/images/professional/notifications-dark.svg",
          ),
        ),
        const SizedBox(
          height: 40,
        ),
        Text(
          "You're all caught up!",
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 18.r,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT2.textColor
                    : ColorConstantsdarkThemeT2.textColor,
                fontFamily: "Plus Jakarta Sans italic",
              ),
        ),
        Text(
          "Stay Tuned - Exclusive Deals And\nUpdates Coming Soon!",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16.r,
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT2.primaryColor
                  : ColorConstantsdarkThemeT2.primaryColor,
              fontFamily: "Plus Jakarta Sans italic",
              fontWeight: FontWeight.w700),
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
        showBackButton: true,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [emptyWidget()],
      ),
    );
  }
}
