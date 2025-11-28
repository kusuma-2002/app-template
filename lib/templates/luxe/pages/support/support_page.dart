import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/custom_snackbar.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final int _selectedIndex = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: customAppBar(
        context,
        title: "Support",
        showBackButton: true,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        children: [
          Text(
            "Didn't find what you are looking for?",
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 15.r,
              fontWeight: FontWeight.w900,
              color: theme.textTheme.bodyMedium?.color,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 5.h, bottom: 15.w),
            child: RichText(
              text: TextSpan(
                text: "If you have any inquiries, feel free to contact us at ",
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13.r,
                  height: 1.4.r,
                ),
                children: [
                  TextSpan(
                    text: StringConstants.supportEmail,
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontWeight: FontWeight.w400,
                      color: isLight
                          ? ColorConstantsThemeT3.textColor
                          : ColorConstantsdarkThemeT3.textColor,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () async {
                        final Uri emailLaunchUri = Uri(
                          scheme: 'mailto',
                          path: StringConstants.supportEmail,
                        );
                        if (await canLaunch(emailLaunchUri.toString())) {
                          await launch(emailLaunchUri.toString());
                        } else {
                          overlaySnackBar(
                            message:
                                "Please use ${StringConstants.supportEmail} to contact us",
                            error: false,
                          );
                        }
                      },
                  ),
                  TextSpan(
                    text: "\tor call our customer service number at\t",
                    style: TextStyle(
                      fontSize: 13.r,
                      fontFamily: "Lato",
                    ),
                  ),
                  TextSpan(
                    text: "+91 ${StringConstants.supportNumber}",
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontWeight: FontWeight.bold,
                      color: isLight
                          ? ColorConstantsThemeT3.primaryColor
                          : ColorConstantsdarkThemeT3.primaryColor,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () async {
                        final Uri phoneLaunchUri = Uri(
                          scheme: 'tel',
                          path: StringConstants.supportNumber,
                        );
                        if (await canLaunch(phoneLaunchUri.toString())) {
                          await launch(phoneLaunchUri.toString());
                        } else {
                          overlaySnackBar(
                            message:
                                "Please use ${StringConstants.supportNumber} to contact us",
                            error: false,
                          );
                        }
                      },
                  ),
                  TextSpan(
                    text:
                        "\t. Our dedicated team is available to assist you from Monday to Friday, between 10 AM and 7 PM.",
                    style: TextStyle(
                      fontSize: 12.r,
                      fontFamily: "Lato",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
