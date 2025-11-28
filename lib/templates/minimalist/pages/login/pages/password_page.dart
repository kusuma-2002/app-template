// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:reactive_forms/reactive_forms.dart';
// import '../../../../../constants/color_constants.dart';
// import '../../../../../constants/string_constants.dart';
// import '../../../widgets/mini_widgets.dart';
// import '../../../widgets/reactive_text_field copy.dart';
// import '../../background_screen.dart';

// class PasswordPage extends StatelessWidget {
//   PasswordPage({super.key});
//   final pwdController = TextEditingController();
//   final form = FormGroup({
//     'password': FormControl<String>(
//       validators: [
//         Validators.required,
//         Validators.pattern(StringConstants.pwdPattern)
//       ],
//     ),
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Backgroundscreen(
//       page: Scaffold(
//           appBar: AppBar(
//               leading: IconButton(
//             icon: Icon(Icons.arrow_back),
//             onPressed: () {
//               Get.back();
//             },
//           )),
//           body: SafeArea(
//             child: Column(
//               children: [
//                 Expanded(
//                   child: ReactiveForm(
//                     formGroup: form,
//                     child: SingleChildScrollView(
//                       child: Padding(
//                         padding: EdgeInsets.symmetric(
//                             horizontal: 21.r, vertical: 21.r),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Padding(
//                               padding: EdgeInsets.only(bottom: 10.r),
//                               child: bigTitle(
//                                   title: "Enter your password",
//                                   fontSize: 28.r,
//                                   context: context),
//                             ),
//                             Semantics(
//                               identifier: "input_password",
//                               child: ReactiveCustomTextFieldCopy(
//                                 label: "Password",
//                                 formControl: form.control("password"),
//                                 isReq: true,
//                                 hintText: "Password",
//                                 hideText: true,
//                                 maxLines: 1,
//                                 controller: pwdController,
//                                 // suffix: const SizedBox(),
//                                 onChange: (v) {
//                                   final value = v.trim();
//                                   pwdController.text = value;
//                                   if (pwdController.text.length > 16) {
//                                     pwdController.text =
//                                         value.substring(0, value.length - 1);
//                                   }
//                                   form.control("password").value =
//                                       pwdController.text;
//                                 },
//                               ),
//                             ),
//                             Align(
//                                 alignment: Alignment.centerRight,
//                                 child: TextButton(
//                                     onPressed: () => Get.to(() =>
//                                         RegisterPageCopy(isRegister: false)),
//                                     child: Text("Forgot Password",
//                                         style: Theme.of(context)
//                                             .textTheme
//                                             .bodyMedium
//                                             ?.copyWith(
//                                                 fontWeight: FontWeight.bold,
//                                                 fontSize: 14.r,
//                                                 decoration:
//                                                     TextDecoration.underline,
//                                                 decorationColor:
//                                                     ColorConstants.primaryColor,
//                                                 color: ColorConstants
//                                                     .primaryColor)))),
//                             SizedBox(height: 20.r),
//                             customElevatedButton(text: "Verify", onTap: () {}),
//                             SizedBox(height: 20.r),
//                             Align(
//                               alignment: Alignment.center,
//                               child: Text(
//                                 "Login via OTP",
//                                 style: TextStyle(
//                                     color: ColorConstants.primaryColor,
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 14.r),
//                               ),
//                             )
//                           ],
//                         ),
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
