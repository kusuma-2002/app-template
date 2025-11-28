/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The code defines a custom Flutter widget `OverlaySnackBarWidget` that displays an animated snack bar at the top of the screen.
///  It shows a message with an error or success indication, using an image and text, with animation for appearing and disappearing.
///  The snack bar will automatically hide after a delay of 3.5 seconds.
///
/// Modifications:
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../constants/color_constants.dart';

class OverlaySnackBarWidget extends StatefulWidget {
  final String message;
  final Function exitFm;
  final bool isError;

  const OverlaySnackBarWidget({
    super.key,
    required this.message,
    required this.exitFm,
    required this.isError,
  });

  @override
  State<OverlaySnackBarWidget> createState() => _OverlaySnackBarWidgetState();
}

class _OverlaySnackBarWidgetState extends State<OverlaySnackBarWidget> {
  double top = -100.r;

  void closeSnackBar() {
    Future.delayed(const Duration(seconds: 3, milliseconds: 500), () async {
      if (mounted) {
        setState(() {
          top = -100.r;
        });
      }
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          widget.exitFm();
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      setState(() {
        top = 0;
      });
    });
    closeSnackBar();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! < 0) {
          setState(() {
            top = -100.r;
          });
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) {
              widget.exitFm();
            }
          });
        }
      },
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            top: top,
            left: 0,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: EdgeInsets.only(
                    top: 30.r, left: 10.r, right: 6.r, bottom: 8.r),
                decoration: BoxDecoration(
                  color: widget.isError
                      ? const Color.fromRGBO(233, 49, 54, 1)
                      : Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(18.r),
                    bottomRight: Radius.circular(18.r),
                  ),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      widget.isError
                          ? "lib/assets/images/minimalist/error.gif"
                          : "lib/assets/images/minimalist/double-check.gif",
                      height: 60.r,
                      fit: BoxFit.fitHeight,
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 6.r),
                        child: Semantics(
                          identifier: widget.message,
                          excludeSemantics: true,
                          child: Text(
                            widget.message,
                            softWrap: true,
                            style: TextStyle(
                              color: widget.isError
                                  ? Colors.white
                                  : ColorConstantsThemeT2.primaryColor,
                              fontSize: 18.r,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ModernSnackBarWidget extends StatefulWidget {
  final String message;
  final VoidCallback onDismiss;
  final bool isError;
  final Duration displayDuration;

  const ModernSnackBarWidget({
    super.key,
    required this.message,
    required this.onDismiss,
    required this.isError,
    this.displayDuration = const Duration(seconds: 3, milliseconds: 500),
  });

  @override
  State<ModernSnackBarWidget> createState() => _ModernSnackBarWidgetState();
}

class _ModernSnackBarWidgetState extends State<ModernSnackBarWidget> {
  static const _animationDuration = Duration(milliseconds: 300);
  static const _exitDelay = Duration(milliseconds: 400);
  double top = -100.r;

  void closeSnackBar() {
    Future.delayed(widget.displayDuration, () {
      if (!mounted) return;
      setState(() => top = -100.r);
      Future.delayed(_exitDelay, () {
        if (mounted) widget.onDismiss();
      });
    });
  }

  void _handleDismiss() {
    setState(() => top = -100.r);
    Future.delayed(_exitDelay, widget.onDismiss);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => top = 0);
    });
    closeSnackBar();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! < 0) {
          _handleDismiss();
        }
      },
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: _animationDuration,
            curve: Curves.easeInOut,
            top: top,
            left: 16.r,
            right: 16.r,
            child: Material(
              elevation: 8,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(10.r),
              child: Container(
                  margin: EdgeInsets.only(top: 40.r),
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.r, vertical: 2.r),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white,
                        widget.isError
                            ? const Color(0XFFFFD2D2)
                            : const Color(0XFFD3FFD2),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildStatusIndicator(),
                      SizedBox(width: 12.r),
                      Expanded(
                        child: Text(
                          widget.message,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 12.r,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: 16.r),
                        onPressed: _handleDismiss,
                      ),
                    ],
                  )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator() {
    return SizedBox(
      height: 30.r,
      child: Center(
        child: Container(
          width: 2.w,
          height: 30.r,
          decoration: BoxDecoration(
            color: widget.isError ? Colors.red : Colors.green,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
      ),
    );
  }
}
