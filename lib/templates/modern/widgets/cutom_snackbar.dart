/// Company: ThreadNest Fashions.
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

OverlayEntry? _currentOverlay;
String? _currentMessage;
String? template = "1";
// void overlaySnackBar({
//   required String message,
//   bool error = false,
// }) {
//   try {
//     if (_currentMessage == message && _currentOverlay != null) {
//       return;
//     }

//     Get.showOverlay(
//       asyncFunction: () async {
//         final context = Get.overlayContext;
//         if (context == null) return;

//         if (_currentOverlay != null) {
//           _currentOverlay!.remove();
//           _currentOverlay = null;
//         }

//         _currentMessage = message;
//         OverlayEntry? overlayEntry;
//         overlayEntry = OverlayEntry(
//           builder: (builderContext) => OverlaySnackBarWidget(
//             message: message,
//             exitFm: () {
//               overlayEntry!.remove();
//               _currentOverlay = null;
//               _currentMessage = null;
//             },
//             isError: error,
//           ),
//         );

//         _currentOverlay = overlayEntry;
//         Overlay.of(context).insert(overlayEntry);
//       },
//     );
//   } catch (e) {
//     CustomLogger.error(e);
//   }
// }

void overlaySnackBar({
  required String message,
  bool error = false,
}) {
  try {
    // Avoid showing duplicate messages
    if (_currentMessage == message && _currentOverlay != null) {
      return;
    }

    Get.showOverlay(
      asyncFunction: () async {
        final context = Get.overlayContext;
        if (context == null) return;

        // Remove existing overlay if present
        if (_currentOverlay != null) {
          _currentOverlay!.remove();
          _currentOverlay = null;
        }

        _currentMessage = message;
        OverlayEntry? overlayEntry;
        overlayEntry = OverlayEntry(
          builder: (builderContext) => template == "1"
              ? ModernSnackBarWidget(
                  message: message,
                  onDismiss: () {
                    overlayEntry!.remove();
                    _currentOverlay = null;
                    _currentMessage = null;
                  },
                  isError: error,
                )
              : OverlaySnackBarWidget(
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
