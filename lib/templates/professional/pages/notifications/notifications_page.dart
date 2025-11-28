import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';

import '../../../../controller/notification_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../utils/routes.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';
import '../../widgets/mini_widget.dart';
import 'widgets/notification_widget.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  late ScrollController scrollController;
  final NotificationController controller = Get.find();

  @override
  void initState() {
    controller.resetState();
    controller.getNotificationCount(module: Routes.notificationPage);
    scrollController = ScrollController();
    controller.getPaginatedNotificationList(
        pageNo: 1,
        onError: (msg) => overlaySnackBar(message: msg, error: true));
    scrollController.addListener(() {
      CustomLogger.debug("initated listener");
      if (scrollController.position.maxScrollExtent ==
          scrollController.offset) {
        CustomLogger.debug("trigger pagination");
        if (!controller.isPaginationEnd) {
          final pageNo = (controller.notificationList.length ~/ 10) + 1;
          CustomLogger.debug("<<<current page no : $pageNo");
          controller.getPaginatedNotificationList(
              pageNo: pageNo,
              onError: (msg) => overlaySnackBar(message: msg, error: true));
        }
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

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
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT2.backgroundBoxColor
          : ColorConstantsdarkThemeT2.backgroundBoxColor,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  child: Obx(
                    () => ListView.builder(
                        controller: scrollController,
                        itemCount: controller.notificationList.length + 1,
                        itemBuilder: ((context, index) {
                          if (controller.notificationList.isEmpty) {
                            if (controller.isPaginationEnd) {
                              return emptyWidget();
                            }
                            return SizedBox(
                                height: 0.5.sh, child: customLoading());
                          }

                          if (index == controller.notificationList.length) {
                            if (!controller.isPaginationEnd) {
                              return Center(
                                  child: Padding(
                                      padding: EdgeInsets.only(
                                          top: 20.r, bottom: 70.r),
                                      child: customLoading()));
                            }
                            return SizedBox(height: 60.r);
                          }
                          return NotificationWidget(
                              notification: controller.notificationList[index]);
                        })),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
