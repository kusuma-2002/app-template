import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/gold/get_started.dart';
import 'package:new_big_boss/templates/gold/pages/address/address_page.dart';
import 'package:new_big_boss/templates/gold/pages/profile/pages/edit_profile_page.dart';
import 'package:new_big_boss/templates/gold/pages/profile/pages/no_account_page.dart';
import 'package:new_big_boss/templates/gold/pages/support/support_page.dart';
import 'package:new_big_boss/templates/gold/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/gold/widgets/mini_widget.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' show cos, pi, sin;

import '../../../../constants/string_constants.dart';
import '../../../../utils/mini_func.dart';
import '../../widgets/modal_sheets.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({Key? key}) : super(key: key);

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final MemberController memberController = Get.find();
  MainPageController mainPageController = Get.find();

  void openTermsLink(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch $uri');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GetBuilder<MemberController>(
      builder: (controller) {
        // Check if user has account to determine AppBar color
        final bool hasAccount = controller.member != null;

        return Scaffold(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? const Color(0xFFFFFFFF)
              : ColorConstantsdarkThemeT4.backgroundColor,
          appBar: AppBar(
            leading: IconButton(
              icon: SvgPicture.asset('lib/assets/icons/gold/arrowback.svg',
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT4.backgroundColor
                      : ColorConstantsdarkThemeT4.backgroundColor),
              onPressed: () => Navigator.pop(context),
            ),
            centerTitle: true,
            surfaceTintColor: Colors.transparent,
            backgroundColor: hasAccount
                ? Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.primaryColorBottom:ColorConstantsThemeT4.primaryColorBottom
                : (isDarkMode
                    ? ColorConstantsdarkThemeT4.backgroundColor
                    : ColorConstantsThemeT4.backgroundColor),
            elevation: 0,
            title: title(
                'Profile',
                context,
                hasAccount
                    ? Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.textPrimary
                        : ColorConstantsdarkThemeT4.textPrimary
                    : Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT4.textPrimary
                        : ColorConstantsdarkThemeT4.textPrimary),
          ),
          body: !hasAccount
              ? const NoAccountPage()
              : _buildAccountContent(controller, isDarkMode, context),
        );
      },
    );
  }

  Widget _buildAccountContent(
      MemberController controller, bool isDarkMode, BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Profile Header Section
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 140.h,
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.white
                    : ColorConstantsdarkThemeT4.backgroundColor,
              ),
              Positioned(
                left: 0,
                child: ClipPath(
                  clipper: ReverseDiagonalClipper(),
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    height: 140.h,
                    color: ColorConstantsThemeT4.primaryColorBottom,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                child: Column(
                  children: [
                    SizedBox(height: 20.h),

                    // Profile Picture (without edit icon)
                    Container(
                      height: 120.w,
                      width: 120.w,
                      child: CustomPaint(
                        painter: HexagonPainter(
                          borderColor: ColorConstantsThemeT4. primaryColorTop,
                          strokeWidth: 3.0,
                        ),
                        child: Container(
                          margin: EdgeInsets.all(6.w),
                          child: ClipPath(
                            clipper: HexagonClipper(),
                            child: Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(
                                    0xFFE8E8E8), // Use consistent background color
                              ),
                              child: controller.member!.profilePhoto.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: controller.member!.profilePhoto,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(
                                        color: const Color(0xFFE8E8E8),
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            color: ColorConstantsThemeT4. primaryColorTop,
                                          ),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
                                        color: const Color(0xFFE8E8E8),
                                        child: Center(
                                          child: _buildInitialsOrIcon(
                                              controller.member!),
                                        ),
                                      ),
                                    )
                                  : Container(
                                      color: const Color(0xFFE8E8E8),
                                      child: Center(
                                        child: _buildInitialsOrIcon(
                                            controller.member!),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),
                    Padding(
                      padding: const EdgeInsets.only(right: 46, left: 66),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final displayText = controller
                                        .member!.firstName.isNotEmpty
                                    ? '${controller.member!.firstName} ${controller.member!.lastName}'
                                    : 'Complete your profile';

                                final shouldAddPadding =
                                    displayText.length >= 20;

                                return Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(right: 15),
                                      child: Text(
                                        displayText, // Use full text, let maxLines handle the display
                                        maxLines: 2,
                                        textAlign: TextAlign.center,

                                        style: TextStyle(
                                          overflow: TextOverflow.ellipsis,
                                          color: controller
                                                  .member!.firstName.isNotEmpty
                                              ? ColorConstantsThemeT4.primaryColorBottom
                                              : Colors.grey[600],
                                          fontFamily: "Montserrat",
                                          fontSize: controller
                                                  .member!.firstName.isNotEmpty
                                              ? 24.sp
                                              : 18.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '+91 ${controller.member!.mobileNo}',
                                      style: TextStyle(
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT4.textPrimary
                                            : ColorConstantsdarkThemeT4
                                                .textPrimary,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          // edit
                          GestureDetector(
                            onTap: () =>
                                Get.to(() => const ProfileEditScreen()),
                            child: Container(
                              height: 32.w,
                              width: 32.w,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                shape: BoxShape.rectangle,
                                color: ColorConstantsThemeT4.primaryColorBottom,
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  "lib/assets/icons/gold/edit.svg",
                                  width: 20,
                                  height: 20,
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT4.backgroundColor
                                      : ColorConstantsdarkThemeT4
                                          .backgroundColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 24.h),

          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                _buildMenuItem(
                  'lib/assets/icons/gold/import_contacts.svg',
                  'Address book',
                  () => Get.to(() => const AddressPage()),
                ),
                _buildMenuItem(
                  'lib/assets/icons/gold/notification_settings.svg',
                  'Notification preferences',
                  () => notificationPrefernce(context),
                ),
                _buildMenuItem(
                  'lib/assets/icons/gold/share.svg',
                  'Share our application',
                  () => pageLoading(
                    context,
                    shareApp(
                        onError: (msg) => overlaySnackBar(
                              message: msg,
                              error: true,
                            )),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 10.h),

          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Text(
                    'About us',
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.grey[600]
                          : ColorConstantsThemeT4.primaryColorBottom,
                      fontSize: 16.sp,
                      fontFamily: "Montserrat",
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  child: Column(
                    children: [
                      _buildMenuItem(
                        "lib/assets/icons/gold/article.svg",
                        "Terms and conditions",
                        () => openTermsLink(
                            "https://appi-fy.ai/terms-conditions/"),
                      ),
                      Link(
                        uri: Uri.parse(StringConstants.privacyUrl),
                        target: LinkTarget.self,
                        builder: (context, openLink) {
                          return _buildMenuItem(
                            "lib/assets/icons/gold/policy.svg",
                            "Privacy policy",
                            () => openLink!(),
                          );
                        },
                      ),
                      _buildMenuItem(
                        "lib/assets/icons/gold/help.svg",
                        "Support",
                        () => Get.to(SupportPage()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20.h),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      showPageExitDialog(
                        title:
                            'Are you sure that you want to Logout of your account?',
                        context: context,
                        onTap: () {
                          overlayLoading(controller.logout(
                            onSucces: () =>
                                Get.offAll(() => const GetStarted()),
                          ));
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT4.textPrimary
                            : ColorConstantsThemeT4.primaryColorBottom,
                        width: 0.5.w,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                    child: Text(
                      'Logout',
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsThemeT4.greyColor
                            : ColorConstantsThemeT4.primaryColorBottom,
                        fontSize: 16.sp,
                        fontFamily: "Montserrat",
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 15.h),

          Text(
            "${mainPageController.getAppVersion}",
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12.sp,
              fontStyle: FontStyle.italic,
            ),
          ),

          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildMenuItem(String svgPath, String title, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      height: 50.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        gradient: Theme.of(context).brightness==Brightness.light? LinearGradient(
          colors: [
            ColorConstantsThemeT4.outlineSecondary,
            ColorConstantsThemeT4.outlinePrimary,
          ],
        ):LinearGradient(
          colors: [
            ColorConstantsdarkThemeT4.outlineSecondary,
            ColorConstantsdarkThemeT4.outlinePrimary,
          ],
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: LinearGradient(
            colors: [ColorConstantsThemeT4.outlinePrimary,  ColorConstantsThemeT4.outlineSecondary],
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? const Color(0xFFFFFFFF)
                : ColorConstantsdarkThemeT4.backgroundColor,
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(11.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      color:Theme.of(context).brightness== Brightness.light? ColorConstantsThemeT4.primaryColor: ColorConstantsdarkThemeT4.primaryColor,
                      svgPath,
                      width: 24.w,
                      height: 24.w,
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                            fontSize: 14.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT4.textPrimary
                                    : ColorConstantsThemeT4.primaryColorBottom,
                            fontWeight: FontWeight.w400,
                            fontFamily: "Montserrat"),
                      ),
                    ),
                    SvgPicture.asset(
                      color: Theme.of(context).brightness== Brightness.light? ColorConstantsThemeT4.primaryColor: ColorConstantsdarkThemeT4.primaryColor,
                        "lib/assets/icons/gold/gradientarrowdown.svg"),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitialsOrIcon(member) {
    if (member.firstName.isNotEmpty && member.lastName.isNotEmpty) {
      return Text(
        _getInitials(member),
        style: TextStyle(
          color: const Color(0xFF999999),
          fontWeight: FontWeight.w400,
          fontSize: 30.sp,
        ),
      );
    } else if (member.firstName.isNotEmpty) {
      return Text(
        member.firstName[0].toUpperCase(),
        style: TextStyle(
          color: const Color(0xFF999999),
          fontWeight: FontWeight.w400,
          fontSize: 30.sp,
        ),
      );
    } else {
      return Icon(
        Icons.person,
        color: const Color(0xFF999999),
        size: 50.w,
      );
    }
  }

  String _getInitials(member) {
    String initials = '';
    if (member.firstName.isNotEmpty) {
      initials += member.firstName[0].toUpperCase();
    }
    if (member.lastName.isNotEmpty) {
      initials += member.lastName[0].toUpperCase();
    }
    return initials.isEmpty ? 'U' : initials;
  }
}

class ReverseDiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(size.width, 0);
    path.lineTo(0, size.height);
    path.lineTo(0, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
class HexagonPainter extends CustomPainter {
  final Color borderColor;
  final Color? fillColor;
  final double strokeWidth;

  HexagonPainter({
    Color? borderColor, // Make it nullable
    this.fillColor,
    this.strokeWidth = 3.0,
  }) : borderColor = borderColor ?? const Color(0xFF7D6824); // Use a constant fallback

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    if (fillColor != null) {
      paint.color = fillColor!;
      paint.style = PaintingStyle.fill;
      canvas.drawPath(_createHexagonPath(size), paint);
    }

    paint.color = borderColor;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = strokeWidth;
    canvas.drawPath(_createHexagonPath(size), paint);
  }

  Path _createHexagonPath(Size size) {
    final path = Path();
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = (size.width / 2) - (strokeWidth / 2);

    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 90) * (3.14159 / 180);
      final x = centerX + radius * cos(angle);
      final y = centerY + radius * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    path.close();
    return path;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 2;

    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 90) * (3.14159 / 180);
      final x = centerX + radius * cos(angle);
      final y = centerY + radius * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
