/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The NotificationPage shows a list of notifications that loads more as you scroll.
/// It also displays a header and handles empty states when there are no notifications.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/utils/custom_logger.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
// import 'package:new_big_boss/utils/routes.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/notification_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../utils/routes.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import '../background_screen.dart';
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
    scrollController = ScrollController();
    controller.resetState();
    controller.getNotificationCount(module: Routes.notificationPage);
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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.r),
      child: Column(
        children: [
          SizedBox(height: 20.r),
          Image.asset("lib/assets/images/minimalist/notifications.png",
              width: 140.r, height: 177.r, fit: BoxFit.fitHeight),
          Text("You have no notifications",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 18.r, color: ColorConstants.primaryColor))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final NotificationController controller = Get.find();
    final title = titleText("Notifications", context);

    return Backgroundscreen(
      page: Scaffold(
          appBar: customAppBar(context),
          body: CustomScrollView(
            slivers: [
              // SliverToBoxAdapter(
              //   child: Padding(
              //       padding: EdgeInsets.only(left: 20.r, bottom: 10.r),
              //       child: title),
              // ),
              SliverAppBar(
                pinned: true,
                automaticallyImplyLeading: false,
                toolbarHeight: 60.0,
                backgroundColor: ColorConstants.scaffoldBgColor,
                flexibleSpace: Padding(
                  padding: EdgeInsets.only(left: 20.r, bottom: 10.r),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: title,
                  ),
                ),
              ),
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
          )),
    );
  }
}
