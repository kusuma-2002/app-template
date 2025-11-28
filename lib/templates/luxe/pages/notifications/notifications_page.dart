import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/luxe/widgets/mini_widget.dart';
import '../../../../controller/notification_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../utils/routes.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';
import 'widgets/notification_widget.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  late final ScrollController scrollController;
  final NotificationController controller = Get.find();
  final MemberController memberController = Get.find();
  late bool isUserAuthenticated;

  @override
  void initState() {
    super.initState();

    isUserAuthenticated = memberController.member != null;

    if (!isUserAuthenticated) {
      CustomLogger.debug(
          "🔍  User not authenticated, skipping notification init");
      return;
    }

    controller.resetState();
    controller.getNotificationCount(module: Routes.notificationPage);

    scrollController = ScrollController();

    controller.getPaginatedNotificationList(
      pageNo: 1,
      onError: (msg) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          overlaySnackBar(message: msg, error: true);
        });
      },
    );

    scrollController.addListener(() {
      if (scrollController.position.pixels ==
              scrollController.position.maxScrollExtent &&
          !controller.isPaginationEnd) {
        final pageNo = (controller.notificationList.length ~/ 10) + 1;
        controller.getPaginatedNotificationList(
          pageNo: pageNo,
          onError: (msg) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              overlaySnackBar(message: msg, error: true);
            });
          },
        );
      }
    });
  }

  @override
  void dispose() {
    if (isUserAuthenticated) {
      scrollController.dispose();
    }
    super.dispose();
  }

  Widget emptyWidget() {
    return Padding(
      padding: EdgeInsets.only(top: 80.h),
      child: Column(
        // mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            height: 210.h,
            width: 210.w,
            Theme.of(context).brightness == Brightness.light
                ? "lib/assets/images/luxe/empty_notification.svg"
                : "lib/assets/images/luxe/empty_notification_dark.svg",
          ),
          SizedBox(height: 20.h),
          Text(
            "You're all caught up!",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.textColor
                      : ColorConstantsdarkThemeT3.textColor,
                  fontFamily: "Lato Italic",
                ),
          ),
          Text(
            "Stay Tuned - Exclusive Deals And\nUpdates Coming Soon!",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.primaryColor
                      : ColorConstantsdarkThemeT3.primaryColor,
                  fontFamily: "Lato Italic",
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        context,
        title: "Notifications",
        showBackButton: true,
      ),
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? const Color(0xFFF6F6F6)
          : ColorConstantsdarkThemeT3.backgroundBoxColor,
      body: !isUserAuthenticated
          ? Center(child: emptyWidget())
          : Obx(() {
              if (controller.notificationList.isEmpty) {
                if (controller.isPaginationEnd) {
                  return Center(child: emptyWidget());
                } else {
                  return Center(child: customLoading());
                }
              }

              return Padding(
                padding: EdgeInsets.only(top: 10.r),
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: controller.notificationList.length +
                      (controller.isPaginationEnd ? 0 : 1),
                  itemBuilder: (context, index) {
                    if (index < controller.notificationList.length) {
                      return NotificationWidget(
                        notification: controller.notificationList[index],
                      );
                    } else {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.r),
                          child: customLoading(),
                        ),
                      );
                    }
                  },
                ),
              );
            }),
    );
  }
}
