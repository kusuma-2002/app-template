



// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';

// import '../../../constants/color_constants.dart';
// import '../../../controller/member_controller.dart';
// import '../../../functions/modal_sheets.dart';
// import '../../../widgets/custom_text_field.dart';

// class AddMobileNumber extends StatefulWidget {
//   const AddMobileNumber({super.key});

//   @override
//   State<AddMobileNumber> createState() => _AddMobileNumberState();
// }

// class _AddMobileNumberState extends State<AddMobileNumber> {

   
//   MemberController controller =  Get.find();
//   String mobileNo = "";
//   String otp = "";
//    final mobileKey = GlobalKey<FormState>();
//    final otpKey = GlobalKey<FormState>();

//    @override
//   void dispose() {
//     // TODO: implement dispose
//     super.dispose();
//     mobileNo = "";
//     otp = "";
//     mobileKey.currentState?.dispose();
//     otpKey.currentState?.dispose();
//     controller.mobileNo.value = "";
//   }
 

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 6.r),
//       child: Column(
//         children: [
//           Form(
//             key: mobileKey,
//             child: CustomTextField(
//                isReq: true,
//               label: "Mobile Number",
//               hintText: "Enter Mobile Number",
//               validator: (String val) {
//               if ( val.length == 10 && int.tryParse(val) != null ) {
//                       return null;
//                 } 
//                 return "Enter a valid Phone Number";
//               },
//               onSaved: (String value) =>  setState(() { mobileNo = value; }) ,
//               suffixButton: GestureDetector(
//                 onTap: () {
//                    final validate = mobileKey.currentState?.validate();
//                    if(validate == true){
//                       mobileKey.currentState!.save();
//                       pageLoading(context, controller.sendOTP(mobileNo));
//                    }
//                    },
//                 child: Text(
//                   "Send OTP",
//                   textAlign: TextAlign.center,
//                   style: Theme.of(context)
//                       .textTheme
//                       .bodyMedium
//                       ?.copyWith(
//                           color: ColorConstants.primaryColor, 
//                           fontSize: 11.r,
//                           fontWeight: FontWeight.bold),
//                 )),
//             ),
//           ),
//           Obx(
//             () => controller.mobileNo.value.isEmpty
//                 ? const SizedBox()
//                 :
//                  Row(
//                     crossAxisAlignment:
//                         CrossAxisAlignment.center,
//                     children: [
//                       Expanded(
//                         child: Form(
//                           key: otpKey,
//                           child: CustomTextField(
//                              isReq: true,
//                             label: "OTP",
//                             hintText:
//                                 "Enter the 6 digit OTP received",
//                             validator: (String val) {
//                               if (val.isNotEmpty &&
//                                   val.length == 6 &&
//                                   int.tryParse(val) != null) {
//                                 return null;
//                               }
//                               return "Enter a valid OTP";
//                             },
//                             onSaved: (String val) => {
//                               otp = val,
//                             },
//                             suffixButton:GestureDetector(
//                               onTap: () {
//                                 final validate = otpKey.currentState?.validate();
//                                 if(validate == true){
//                                     otpKey.currentState!.save();  
//                                   pageLoading(context,  controller.verifyOTP(otp));
//                                 }
//                                  } ,
//                               child: Text(
//                                 "Verify",
//                                 textAlign: TextAlign.center,
//                                 style: Theme.of(context)
//                                     .textTheme
//                                     .bodyMedium
//                                     ?.copyWith(
//                                         color: ColorConstants
//                                             .primaryColor,
//                                             fontSize: 11.r,
//                                             letterSpacing: 0.2.r,
//                                         fontWeight:
//                                             FontWeight.bold),
//                               )) ,
//                           ),
//                         ),
//                       ),
               
//                     ],
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }