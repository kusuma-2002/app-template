import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/constants/string_constants.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/app_bar.dart';
import '../../widgets/cutom_snackbar.dart';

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
        padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 25.r),
        children: [
          Text(
            "Didn't find what you are looking for?",
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14.r,
              fontWeight: FontWeight.w900,
              color: theme.textTheme.bodyMedium?.color,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 10.r, bottom: 15.r),
            child: RichText(
              text: TextSpan(
                text: "If you have any inquiries, feel free to contact us at ",
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14.r,
                  height: 1.3.r,
                ),
                children: [
                  TextSpan(
                    text: StringConstants.supportEmail,
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: isLight
                          ? ColorConstantsThemeT2.primaryColor
                          : ColorConstantsdarkThemeT2.primaryColor,
                      decoration: TextDecoration.underline,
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
                    style: TextStyle(fontSize: 12.r),
                  ),
                  TextSpan(
                    text: "+91 ${StringConstants.supportNumber}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isLight
                          ? ColorConstantsThemeT2.primaryColor
                          : ColorConstantsdarkThemeT2.primaryColor,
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
                    style: TextStyle(fontSize: 12.r),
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
