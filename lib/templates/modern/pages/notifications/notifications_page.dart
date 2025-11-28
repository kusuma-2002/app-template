import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';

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
  ScrollController? scrollController;
  final NotificationController controller = Get.find();
  final MemberController memberController = Get.find();
  bool isUserAuthenticated = false;
  @override
  void initState() {
    super.initState();

    isUserAuthenticated = memberController.member != null;

    if (!isUserAuthenticated) return;

    controller.resetState();
    controller.getNotificationCount(module: Routes.notificationPage);
    scrollController = ScrollController();

    controller.getPaginatedNotificationList(
      pageNo: 1,
      onError: (msg) => overlaySnackBar(message: msg, error: true),
    );

    scrollController!.addListener(() {
      if (scrollController!.position.maxScrollExtent ==
          scrollController!.offset) {
        if (!controller.isPaginationEnd) {
          final pageNo = (controller.notificationList.length ~/ 10) + 1;
          controller.getPaginatedNotificationList(
            pageNo: pageNo,
            onError: (msg) => overlaySnackBar(message: msg, error: true),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController?.dispose();
    super.dispose();
  }

  Widget emptyWidget() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize:
            MainAxisSize.min, // Added this to prevent taking full height
        children: [
          SvgPicture.asset(
            "lib/assets/images/modern/notifications.svg",
            color: Theme.of(context).brightness == Brightness.dark
                ? ColorConstantsdarkTheme.textColor
                : ColorConstantsTheme.greyColor,
          ),
          SizedBox(
            height: 20.h,
          ),
          Text(
            "You're all caught up!",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.textColor
                      : ColorConstantsdarkTheme.textColor,
                  fontFamily: "Plus Jakarta Sans italic",
                ),
          ),
          Text(
            "Stay Tuned - Exclusive Deals And\nUpdates Coming Soon!",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 18.sp,
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsTheme.primaryColor
                    : ColorConstantsdarkTheme.primaryColor,
                fontFamily: "Plus Jakarta Sans italic",
                fontWeight: FontWeight.bold),
          )
        ],
      ),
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
      body: !isUserAuthenticated
          ? emptyWidget()
          : Padding(
              padding: EdgeInsets.only(top: 50.r),
              child: Column(
                children: [
                  Expanded(
                    child: Obx(
                      () {
                        if (controller.notificationList.isEmpty &&
                            controller.isPaginationEnd) {
                          return emptyWidget();
                        }

                        if (controller.notificationList.isEmpty) {
                          return Center(child: customLoading());
                        }

                        return ListView.builder(
                            controller: scrollController,
                            itemCount: controller.notificationList.length + 1,
                            itemBuilder: ((context, index) {
                              if (index == controller.notificationList.length) {
                                if (!controller.isPaginationEnd) {
                                  return Center(
                                      child: Padding(
                                          padding: EdgeInsets.only(
                                              top: 20.r, bottom: 70.r),
                                          child: customLoading()));
                                }
                                return SizedBox(height: 60.h);
                              }
                              return NotificationWidget(
                                  notification:
                                      controller.notificationList[index]);
                            }));
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
