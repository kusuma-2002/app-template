/// Company: AppifyRetail.
/// Author: Jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

///The customSnackBar function displays a customizable snackbar with a title.
///It includes different styles, such as background gradients, icons, text colors, and shadow effects, depending on whether the error flag is true or false.
/// The snackbar appears at the top of the screen for 5 seconds, with smooth animation transitions.

/// Modifications:
///
///

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../utils/custom_logger.dart';

import 'overlay_snackbar.dart';

// void customSnackBar(
//     {required String title, required String message, required bool error}) {
//   Get.snackbar(
//     title, // title
//     message,
//     backgroundGradient: error
//         ? const LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Color.fromARGB(197, 255, 90, 40),
//               Color.fromARGB(182, 255, 62, 9),
//             ],
//             stops: [0.3, 0.7],
//           )
//         : LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: ColorConstants.isDark
//                 ? [
//                     // ColorConstants.scaffoldBgColor.withOpacity(0.8),
//                     // ColorConstants.scaffoldBgColor,
//                     ColorConstants.primaryColor,
//                     ColorConstants.primaryColor.withOpacity(0.8),
//                   ]
//                 : [
//                     ColorConstants.primaryColor,
//                     ColorConstants.primaryColor.withOpacity(0.8),
//                   ],
//             stops: const [0.4, 0.6],
//           ),
//     snackPosition: SnackPosition.TOP,
//     icon: error
//         ? Icon(
//             CupertinoIcons.xmark_circle,
//             size: 20.r,
//             color: CupertinoColors.systemYellow,
//           )
//         : Icon(CupertinoIcons.check_mark_circled,
//             size: 20.r,
//             color:
//                 ColorConstants.isDark ? Colors.black : CupertinoColors.white),
//     backgroundColor: ColorConstants.primaryColor,
//     colorText: CupertinoColors.white,
//     titleText: Semantics(
//       enabled: true,
//       focusable: true,
//       child: Text(
//         title,
//         style: TextStyle(
//             color: error
//                 ? Colors.white
//                 : ColorConstants.isDark
//                     ? Colors.black
//                     : CupertinoColors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 15.r,
//             letterSpacing: 0.23.r),
//       ),
//     ),
//     messageText: Semantics(
//       enabled: true,
//       focusable: true,
//       child: Text(
//         message,
//         style: TextStyle(
//             color: error
//                 ? Colors.white60
//                 : ColorConstants.isDark
//                     ? Colors.black54
//                     : CupertinoColors.white.withOpacity(0.75),
//             fontWeight: FontWeight.w700,
//             height: 1.5,
//             letterSpacing: 0.4.r,
//             fontSize: 12.r),
//       ),
//     ),
//     borderRadius: 15.r,
//     boxShadows: [
//       if (!error)
//         BoxShadow(
//             color: ColorConstants.primaryColor
//                 .withOpacity(0.5), // Color.fromARGB(205, 0, 181, 226) ,
//             blurRadius: 3,
//             spreadRadius: 2),
//       if (error)
//         BoxShadow(
//           color: const Color.fromARGB(255, 255, 152, 126),
//           blurRadius: 10.r,
//           spreadRadius: 2.r,
//         )
//     ],
//     padding: EdgeInsets.symmetric(horizontal: 15.r, vertical: 10.r),
//     margin: EdgeInsets.symmetric(vertical: 22.r, horizontal: 12.r),
//     snackStyle: SnackStyle.FLOATING,
//     duration: const Duration(seconds: 5),
//     animationDuration: const Duration(milliseconds: 500),
//   );
// }

// void overlaySnackBar(
//     {required String message,
//     required BuildContext context,
//     bool error = false}) {
//   try {
//     OverlayEntry? overlayEntry;
//     overlayEntry = OverlayEntry(
//       builder: (context) => OverlaySnackBarWidget(
//           message: message,
//           exitFm: () => overlayEntry?.remove(),
//           isError: error),
//     );
//     Future.delayed(const Duration(milliseconds: 100),
//         () => Overlay.of(context).insert(overlayEntry!));
//   } catch (e) {
//     CustomLogger.error(e);
//   }
// }

OverlayEntry? _currentOverlay;
String? _currentMessage;

void overlaySnackBar({
  required String message,
  bool error = false,
}) {
  try {
    if (_currentMessage == message && _currentOverlay != null) {
      return;
    }

    Get.showOverlay(
      asyncFunction: () async {
        final context = Get.overlayContext;
        if (context == null) return;

        if (_currentOverlay != null) {
          _currentOverlay!.remove();
          _currentOverlay = null;
        }

        _currentMessage = message;
        OverlayEntry? overlayEntry;
        overlayEntry = OverlayEntry(
          builder: (builderContext) => OverlaySnackBarWidget(
            message: message,
            exitFm: () {
              overlayEntry!.remove();
              _currentOverlay = null;
              _currentMessage = null;
            },
            isError: error,
          ),
        );

        _currentOverlay = overlayEntry;
        Overlay.of(context).insert(overlayEntry);
      },
    );
  } catch (e) {
    CustomLogger.error(e);
  }
}




// Get.snackbar(

//   message,
//   "",
//   snackPosition:SnackPosition.BOTTOM ,
//   titleText: Padding(padding : EdgeInsets.only(left : 24.r , right: 24.r, top: 100.r , bottom: 10.r), child: Text(message , style:TextStyle(color: ColorConstants.primaryColor , fontSize: 18.r , fontWeight: FontWeight.w500  ))),
//   // snackPosition: SnackPosition.values,
//   maxWidth: double.maxFinite,
//   icon: Padding(
//     padding: EdgeInsets.only(left: 10.r),
//     child: Image.asset("lib/assets/images/double-check.gif" , width: 70.r , height: 66.r, fit: BoxFit.fitHeight),
//   ) ,
//   backgroundColor: Colors.white,
//   boxShadows: [
//     BoxShadow(
//       color: const Color.fromRGBO(0, 0, 0, 0.2) ,
//       offset: Offset(6.r,24.r),
//       blurRadius: 22.23.r
//     )
//   ],
//   messageText: Text( "",style: TextStyle(fontSize: 0.r)),
//   borderRadius: 18.r,
//   // padding: EdgeInsets.only( left : 24.r , right: 24.r, top: 100.r , bottom: 10.r),
//   margin:  EdgeInsets.only(bottom: 1.sh - 180.r),
//   snackStyle: SnackStyle.FLOATING,
//   duration: const Duration(seconds: 5),
//   animationDuration: const Duration(milliseconds: 500),
// );
