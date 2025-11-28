/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The `SupportPage` provides users with multiple ways to contact support, including email and a customer service number.
///  If the email or phone number launch fails, a custom snack bar is shown with a helpful message.

///
/// Modifications:
///
///

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../constants/color_constants.dart';
import '../../../../constants/string_constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import '../background_screen.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
        page: Scaffold(
            appBar: customAppBar(context),
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.r),
              children: [
                titleText("Support", context),
                // Padding(
                //   padding: EdgeInsets.only(top: 10.r , bottom: 20.r),
                //   child: Link(
                //    uri: Uri.parse(StringConstants.faqs),
                //      target: LinkTarget.self,
                //     builder: (context , openLink) {
                //       return RichText(
                //         text: TextSpan(
                //           text: "Need help? Here are some ",
                //           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                //             fontSize: 17.r , color: ColorConstants.primaryColor
                //           ),
                //           children:  [
                //              TextSpan(
                //               text: "FAQ’s",
                //                recognizer: TapGestureRecognizer()..onTap= ()  => openLink != null ?  openLink() : (){},
                //               style:const  TextStyle(
                //                 fontWeight: FontWeight.bold ,
                //                 decoration: TextDecoration.underline,
                //                 decorationColor: ColorConstants.primaryColor
                //               )
                //             )
                //           ]
                //         )

                //       );
                //     }
                //   ),
                // ),
                SizedBox(height: 15.r),
                Text(
                  "Didn't find what you are looking for?",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 17.r,
                      color: ColorConstants.bigTextColor,
                      // color: Colors.black,
                      fontWeight: FontWeight.bold),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 5.r, bottom: 15.r),
                  child: RichText(
                      text: TextSpan(
                          text:
                              "If you have any inquiries, feel free to contact us at ",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  fontSize: 15.r,
                                  color: ColorConstants.bigTextColor
                                      .withOpacity(0.78),
                                  // color: Colors.black,
                                  height: 1.5.r),
                          children: [
                        TextSpan(
                            text: StringConstants.supportEmail,
                            recognizer: TapGestureRecognizer()
                              ..onTap = () async {
                                final Uri emailLaunchUri = Uri(
                                  scheme: 'mailto',
                                  path: StringConstants.supportEmail,
                                );
                                if (await canLaunch(
                                    emailLaunchUri.toString())) {
                                  await launch(emailLaunchUri.toString());
                                } else {
                                  overlaySnackBar(
                                      message:
                                          "Please use ${StringConstants.supportEmail} to contact Us",
                                      error: false);
                                  // customSnackBar(
                                  //     title: "Contact Us",
                                  //     message:
                                  //         "Please use ${StringConstants.supportEmail} to contact Us",
                                  //     error: false);
                                }
                              },
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: ColorConstants.primaryColor,
                                decoration: TextDecoration.underline,
                                decorationColor: ColorConstants.primaryColor)),
                        const TextSpan(
                            text: "\tor call our customer service number at\t"),
                        TextSpan(
                            text: "+91 ${StringConstants.supportNumber}",
                            recognizer: TapGestureRecognizer()
                              ..onTap = () async {
                                final Uri phoneLaunchUri = Uri(
                                    scheme: 'tel',
                                    path: StringConstants.supportNumber);

                                if (await canLaunch(
                                    phoneLaunchUri.toString())) {
                                  await launch(phoneLaunchUri.toString());
                                } else {
                                  overlaySnackBar(
                                      message:
                                          "Please use ${StringConstants.supportNumber} to contact Us",
                                      error: false);
                                  // customSnackBar(
                                  //     title: "Contact Us",
                                  //     message:
                                  //         "Please use ${StringConstants.supportNumber} to contact Us",
                                  //     error: false);
                                }
                              },
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: ColorConstants.primaryColor,
                                decoration: TextDecoration.underline,
                                decorationColor: ColorConstants.primaryColor)),
                        const TextSpan(
                            text:
                                "\t. Our dedicated team is available to assist you from Monday to Friday, between 10 AM and 7 PM."),
                      ])),
                ),
              ],
            )));
  }
}
