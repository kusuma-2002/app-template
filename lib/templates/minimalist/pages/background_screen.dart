/// Company: AppifyRetail.
/// Author: Gavin
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The `Backgroundscreen` widget is a stateless widget that takes a `page` as a required parameter and wraps it inside a container with a background color.
/// The `page` widget is rendered on top of this background color.

///
/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:new_big_boss/constants/color_constants.dart';

// gradient page

class Backgroundscreen extends StatelessWidget {
  final Widget page;
  const Backgroundscreen({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    return Container(
        color: ColorConstants.scaffoldBgColor,
        // color: const Color(0xFFF4F7F9),
        child: page);
  }
}

// gradient page
// 
// class Backgroundscreen extends StatelessWidget {
//   final Widget page;
  // const Backgroundscreen({super.key , required this.page});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: ColorConstants.scaffoldBgColor,
//       child: Stack(
//         fit: StackFit.expand,
//         children: [

//       Positioned(
//           right: 0.35.sw,
//           top: 0.45.sh,
//           child: Container(
//             width: 90.r,
//             height: 90.r,
//             decoration:  BoxDecoration(
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                     spreadRadius: 25.r ,
//                     blurRadius: 100.r,
//                     color: const Color.fromRGBO(16, 98, 151, 0.18),
//                 ),
//               ],
//               color: const  Color.fromRGBO(16, 98, 151, 0),
//             ),
//           ),
//         ),
//                 Positioned(
//           top: -10.r,
//           left: -30.r,
//           child: Container(
//             width: 120.r,
//             height: 120.r,
//             decoration:   BoxDecoration(
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                     spreadRadius: 30.r ,
//                     blurRadius: 100.r,
//                     color: const Color.fromRGBO(16, 98, 151, 0.25),
//                 ),
//               ],
//               color: const  Color.fromRGBO(16, 98, 151, 0),
//             ),
//           ),
//         ),

//         Positioned(
//           right: -20.r,
//           top: 50.r,
//           child: Container(
//              width: 120.r,
//             height: 120.r,
//             decoration:   BoxDecoration(
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                     spreadRadius: 30.r ,
//                     blurRadius: 90.r,
//                     color:const  Color.fromRGBO(143,110,212, 0.3),
//                 ),
//               ],
//               color: const Color.fromRGBO(143,110,212, 0),
//             ),
//           ),
//         ),

//         Positioned(
//           bottom: -20.r,
//           left: -10.r,
//           child: Container(
//             width: 100.r,
//             height: 100.r,
//             decoration:   BoxDecoration(
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                     spreadRadius: 30.r ,
//                     blurRadius: 100.r,
//                     color:const  Color.fromRGBO(143,110,212, 0.3),
//                 ),
//               ],
//               color: const  Color.fromRGBO(143,110,212, 0),
//             ),
//           ),
//         ),

//         Positioned(
//           bottom: -20.r,
//           right: -20.r,
//           child: Container(
//             width: 100.r,
//             height: 100.r,
//             decoration:  BoxDecoration(
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                     spreadRadius: 30.r ,
//                     blurRadius: 100.r,
//                     color:const  Color.fromRGBO(16, 98, 151, 0.3),
//                 ),
//               ],
//               color:const  Color.fromRGBO(16, 98, 151, 0),
//             ),
//           ),
//         ),
//         Positioned.fill(
//              left: 0,
//               right: 0,
//               top: 0,
//               bottom: 0,
//           child: page)
//         ],
//       ),
//     );
//   }
// }
