/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
///This AboutUs class creates an "About Us" page with styled buttons.
///The buttons link to the Privacy Policy, Terms & Conditions, and an option to share the app.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import 'package:url_launcher/link.dart';

import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../../../utils/mini_func.dart';
import '../../utils/modal_sheets.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import '../background_screen.dart';

class AboutUs extends StatelessWidget {
  const AboutUs({super.key});

  @override
  Widget build(BuildContext context) {
    Widget infoContainer(String icon, String text, Function onTap) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8.r),
        child: Semantics(
          button: true,
          excludeSemantics: true,
          enabled: true,
          identifier: "btn_$text",
          child: GestureDetector(
            onTap: () => onTap(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 25.r, vertical: 15.r),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(40),
                  gradient: ColorConstants.whiteGradient,
                  boxShadow: ColorConstants.boxShadow),
              child: Row(
                children: [
                  SvgPicture.asset(icon, color: Colors.black54, height: 20.r),
                  SizedBox(width: 12.r),
                  Text(text,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.black54, fontSize: 14.r))
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Link(
    //     uri: Uri.parse(StringConstants.aboutUsUrl),
    //     target: LinkTarget.self,
    //     builder: (context, openLink) {
    //       return getMoreProfile("lib/assets/icons/About.svg", "About Us",
    //           () => openLink != null ? openLink() : () {});
    //     }),
    // Link(
    //     uri: Uri.parse(StringConstants.privacyUrl),
    //     target: LinkTarget.self,
    //     builder: (context, openLink) {
    //       return getMoreProfile(
    //           "lib/assets/icons/Shield.svg",
    //           "Account Privacy",
    //           () => openLink != null ? openLink() : () {});
    //     }),

    return Backgroundscreen(
      page: Scaffold(
        appBar: customAppBar(context),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 23.r),
          children: [
            titleText("About us", context),
            SizedBox(height: 20.r),
            Link(
                uri: Uri.parse(StringConstants.privacyUrl),
                target: LinkTarget.self,
                builder: (context, openLink) {
                  return infoContainer(
                      "lib/assets/icons/minimalist/Shield.svg",
                      "Privacy policy",
                      () => openLink != null ? openLink() : () {});
                }),

            Link(
                uri: Uri.parse(StringConstants.termsAndCon),
                target: LinkTarget.self,
                builder: (context, openLink) {
                  return infoContainer(
                      "lib/assets/icons/minimalist/About.svg",
                      "Terms and conditions",
                      () => openLink != null ? openLink() : () {});
                }),
            infoContainer(
                "lib/assets/icons/minimalist/Upload.svg",
                "Share our application",
                () => pageLoading(
                    context,
                    shareApp(
                        onError: (msg) =>
                            overlaySnackBar(message: msg, error: true)))),

            // Link(
            // uri: Uri.parse(StringConstants.faqs),
            // target: LinkTarget.self,
            // builder: (context, openLink) {
            //   return infoContainer("lib/assets/icons/Question.svg" , "FAQ'S" ,
            //       () => openLink != null ? openLink() : () {});
            // }),
          ],
        ),
      ),
    );
  }
}
