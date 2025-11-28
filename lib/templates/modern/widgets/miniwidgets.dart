import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';

Widget customElevatedButton(
    {required String text,
    required Function onTap,
    String? leadIcon,
    Color? leadIconColor,
    bool isLeadIconEdge = false,
    String? trailIcon,
    Color? trailIconColor,
    Color? textColor,
    Color? backColor,
    bool isRounded = false,
    bool isTextBold = false,
    isSmall = false}) {
  return Container(
    height: 60.0,
    width: 360,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(isRounded ? 50 : 15.r),
    ),
    child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: backColor ?? ColorConstantsTheme.primaryColor,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: 10.r),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isRounded ? 15 : 10))),
        onPressed: () => onTap(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            if (leadIcon != null)
              Semantics(
                excludeSemantics: true,
                child: SvgPicture.asset(
                  leadIcon,
                  color: leadIconColor,
                  width: 22.w,
                  height: 22.h,
                ),
              ),
            if (isLeadIconEdge) const Spacer(),
            if (leadIcon != null) SizedBox(width: 8.w),
            Text(text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  letterSpacing: 0.5.r,
                  fontWeight: FontWeight.bold,
                  color: textColor ??
                      (ColorConstantsTheme.isDark
                          ? Colors.black
                          : Colors.white.withOpacity(0.95)),
                  fontSize: 14.sp,
                )),
            if (trailIcon != null) SizedBox(width: 8.w),
            if (isLeadIconEdge) const Spacer(),
            if (trailIcon != null)
              SvgPicture.asset(trailIcon,
                  width: 20.w,
                  height: 20.h,
                  color: trailIconColor ?? ColorConstantsTheme.primaryColor),
          ],
        )),
  );
}

Widget pageTitle(String title, BuildContext context) {
  return Text(title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.textColor
                : ColorConstantsdarkTheme.textColor,
          ));
}

Widget customLoading() {
  return Center(
    child: (kIsWeb || Platform.isAndroid)
        ? CircularProgressIndicator(
            color: Theme.of(Get.context!).brightness == Brightness.light
                ? ColorConstantsTheme.primaryColor
                : ColorConstantsdarkTheme.primaryColor,
            strokeWidth: 8.r,
          )
        : CupertinoActivityIndicator(
            color: Theme.of(Get.context!).brightness == Brightness.light
                ? ColorConstantsTheme.primaryColor
                : ColorConstantsdarkTheme.primaryColor,
            radius: 14.r,
          ),
  );
}

Widget? customBackButton(BuildContext context) {
  return Navigator.canPop(context)
      ? IconButton(
          splashRadius: 20.r,
          onPressed: () => Get.back(),
          icon: Semantics(
            excludeSemantics: true,
            identifier: "btn_back",
            child: SvgPicture.asset(
              Theme.of(context).brightness == Brightness.light
                  ? "lib/assets/icons/modern/line-arrow-left1.svg"
                  : "lib/assets/icons/modern/line-arrow-left.svg",
              width: 28.w,
              height: 28.h,
            ),
          ))
      : null;
}

void overlayLoading(Future<dynamic> asynFunction) {
  Get.showOverlay(
      opacity: 0.3,
      loadingWidget: customLoading(),
      asyncFunction: () async => asynFunction);
}

Widget customOutlineButton(
    {required String text,
    required Color outlineColor,
    required Function onTap,
    bool isRounded = false,
    isSmall = false,
    showsmall = false,
    Color? bgColor}) {
  return Semantics(
    button: true,
    identifier: "btn_$text",
    // excludeSemantics: true,
    child: InkWell(
        splashColor: outlineColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(15),
        onTap: () => onTap(),
        child: Container(
          height: showsmall ? 35.r : 60.r,
          width: 360,
          padding: EdgeInsets.symmetric(horizontal: isSmall ? 18.r : 25.r),
          decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(isRounded ? 50 : 10),
              border: Border.all(width: 1.2, color: outlineColor)),
          child: Center(
            child: Text(text,
                textAlign: TextAlign.center,
                softWrap: false,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: outlineColor,
                    fontSize: 15.r,
                    letterSpacing: 0.3.r)),
          ),
        )),
  );
}

Future<bool> showPageExitBottomSheet({
  required BuildContext context,
  required Function onTap,
  String? title,
}) async {
  bool isConfirmed = false;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).brightness == Brightness.light
        ? ColorConstantsTheme.backgroundBoxColor
        : ColorConstantsdarkTheme.backgroundBoxColor,
    builder: (context) {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsTheme.backgroundBoxColor
              : ColorConstantsdarkTheme.backgroundBoxColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 20.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title ?? "Are you sure you want to cancel the order?",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14.r,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
            ),
            SizedBox(height: 20.r),
            customElevatedButton(
              isSmall: true,
              isRounded: true,
              backColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor,
              text: "Yes",
              textColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsdarkTheme.textColor
                  : ColorConstantsTheme.textColor,
              onTap: () {
                isConfirmed = true;
                Navigator.of(context).pop();
                onTap();
              },
            ),
            SizedBox(height: 10.r),
            customOutlineButton(
              isSmall: true,
              text: "No",
              onTap: () {
                isConfirmed = false;
                Navigator.of(context).pop();
              },
              outlineColor: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsTheme.primaryColor
                  : ColorConstantsdarkTheme.primaryColor,
            ),
          ],
        ),
      );
    },
  );

  return isConfirmed;
}
