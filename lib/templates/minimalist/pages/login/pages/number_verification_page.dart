// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../../../../constants/color_constants.dart';
// import '../../../widgets/mini_widgets.dart';
// import '../../background_screen.dart';
// import '../widgets/otp_boxes.dart';
// import 'timer.dart';

// class NumberVerificationPage extends StatelessWidget {
//   final String phNumber;
//   final TextEditingController textEditingController = TextEditingController();
//   NumberVerificationPage({super.key, required this.phNumber});

//   @override
//   Widget build(BuildContext context) {
//     return Backgroundscreen(
//       page: Scaffold(
//           appBar: AppBar(leading: const Icon(Icons.arrow_back)),
//           body: SafeArea(
//             child: Column(
//               children: [
//                 Expanded(
//                   child: SingleChildScrollView(
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(
//                           horizontal: 21.r, vertical: 21.r),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: EdgeInsets.only(bottom: 10.r),
//                             child: bigTitle(
//                                 title: "Verify your number",
//                                 fontSize: 28.r,
//                                 context: context),
//                           ),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.end,
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   "Please enter the verification code we've sent you on $phNumber",
//                                   style: TextStyle(
//                                     fontSize: 15.r,
//                                     fontWeight: FontWeight.w400,
//                                   ),
//                                 ),
//                               ),
//                               TextButton(
//                                   onPressed: () {},
//                                   child: Text(
//                                     "Edit",
//                                     style: Theme.of(context)
//                                         .textTheme
//                                         .bodyMedium
//                                         ?.copyWith(
//                                             fontSize: 16.r,
//                                             fontWeight: FontWeight.w400,
//                                             color: ColorConstants.primaryColor,
//                                             decoration:
//                                                 TextDecoration.underline,
//                                             decorationColor:
//                                                 ColorConstants.primaryColor),
//                                   )),
//                             ],
//                           ),
//                           OTPTextField(
//                               textEditingController: textEditingController),
//                           // const Align(
//                           //     alignment: Alignment.topRight,
//                           //     child: Text(
//                           //       "Resend code after 60 seconds",
//                           //     )),
//                           ResendCodeTimer(),
//                           SizedBox(height: 20.r),
//                           customElevatedButton(text: "Verify", onTap: () {}),
//                           SizedBox(height: 20.r),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )),
//     );
//   }
// }
