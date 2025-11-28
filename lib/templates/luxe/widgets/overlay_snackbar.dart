import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../constants/color_constants.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
  double top = -100.h;

  void closeSnackBar() {
    Future.delayed(const Duration(seconds: 3, milliseconds: 500), () async {
      if (mounted) {
        setState(() {
          top = -100.h;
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
    final borderColor = widget.isError
        ? ColorConstantsdarkThemeT3.deleteIconColor.withOpacity(0.2)
        : Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT3.primaryColor.withOpacity(0.2)
            : ColorConstantsdarkThemeT3.primaryColor;

    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! < 0) {
          setState(() {
            top = -100.h;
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
              elevation: 8,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(5.r),
              color: Colors.transparent,
              child: Container(
                margin: EdgeInsets.only(top: 40.h),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 200.w,
                      maxWidth: MediaQuery.of(context).size.width - 32.w,
                    ),
                    child: IntrinsicWidth(
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.85,
                        ),
                        margin: EdgeInsets.only(top: 10.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness ==
                                  Brightness.light
                              ? ColorConstantsThemeT3.backgroundBoxColor
                              : ColorConstantsdarkThemeT3.backgroundBoxColor,
                          border: Border.all(
                            color: borderColor.withOpacity(0.5),
                            width: 0.5.w,
                          ),
                          borderRadius: BorderRadius.circular(40.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 32.w,
                              height: 24.h, // Fixed height for icon container
                              child: Center(
                                child: SvgPicture.asset(
                                  widget.isError
                                      ? "lib/assets/icons/luxe/snackbar_error.svg"
                                      : "lib/assets/icons/luxe/snackbar_success.svg",
                                  height: 16.h,
                                  width: 16.w,
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Flexible(
                              // Changed from Expanded to Flexible
                              child: Text(
                                widget.message,
                                softWrap: true,
                                style: TextStyle(
                                  fontFamily: "Lato",
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.textColor
                                      : ColorConstantsdarkThemeT3.textColor,
                                  fontSize: 13.r,
                                  fontWeight: FontWeight.w600,
                                  height: 1.2, // Reduced line height
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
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
  final Function onDismiss;
  final bool isError;

  const ModernSnackBarWidget({
    super.key,
    required this.message,
    required this.onDismiss,
    required this.isError,
  });

  @override
  State<ModernSnackBarWidget> createState() => _ModernSnackBarWidgetState();
}

class _ModernSnackBarWidgetState extends State<ModernSnackBarWidget> {
  double top = -100.h;

  void closeSnackBar() {
    Future.delayed(const Duration(seconds: 3, milliseconds: 500), () async {
      if (mounted) {
        setState(() {
          top = -100.h;
        });
      }
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          widget.onDismiss();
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
    final borderColor = widget.isError
        ? ColorConstantsdarkThemeT3.deleteIconColor.withOpacity(0.2)
        : Theme.of(context).brightness == Brightness.light
            ? ColorConstantsThemeT3.primaryColor.withOpacity(0.2)
            : ColorConstantsdarkThemeT3.primaryColor;

    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! < 0) {
          setState(() {
            top = -100.h;
          });
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) {
              widget.onDismiss();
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
              elevation: 8,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(5.r),
              color: Colors.transparent,
              child: Container(
                margin: EdgeInsets.only(top: 40.h),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 200.w, // Minimum width for very short messages
                      maxWidth: MediaQuery.of(context).size.width -
                          32.w, // Maximum width with margins
                    ),
                    child: IntrinsicWidth(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness ==
                                  Brightness.light
                              ? ColorConstantsThemeT3.backgroundBoxColor
                              : ColorConstantsdarkThemeT3.backgroundBoxColor,
                          border: Border.all(
                            color: borderColor.withOpacity(0.5),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(40.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize
                              .min, // Makes row shrink to fit content
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 32.w,
                              height: 24.h, // Fixed height for icon container
                              child: Center(
                                child: SvgPicture.asset(
                                  widget.isError
                                      ? "lib/assets/icons/luxe/snackbar_error.svg"
                                      : "lib/assets/icons/luxe/snackbar_success.svg",
                                  height: 16.h,
                                  width: 16.w,
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Flexible(
                              // Changed from Expanded to Flexible
                              child: Text(
                                widget.message,
                                softWrap: true,
                                style: TextStyle(
                                  fontFamily: "Lato",
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.textColor
                                      : ColorConstantsdarkThemeT3.textColor,
                                  fontSize: 13.r,
                                  fontWeight: FontWeight.w600,
                                  height: 1.2, // Reduced line height
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
