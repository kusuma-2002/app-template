import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
                                  : ColorConstants.primaryColor,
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

  Widget _buildStarIcon() {
    return Container(
      width: 24.r,
      height: 24.r,
      decoration: BoxDecoration(
        color:  ColorConstantsThemeT4.primaryColorTop,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(
        Icons.star,
        color: const Color(0xFF1C1B1F),
        size: 16.r,
      ),
    );
  }

  Widget _buildCheckIcon() {
    return Container(
      width: 24.r,
      height: 24.r,
      child: SvgPicture.asset("lib/assets/icons/gold/Vector.svg"),
    );
  }

  Widget _buildErrorIcon() {
    return Container(
      width: 24.r,
      height: 24.r,
      decoration: BoxDecoration(
        color: Colors.red.shade400,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(
        Icons.close,
        color: Colors.white,
        size: 16.r,
      ),
    );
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
            left: 16.r,
            right: 16.r,
            child: Material(
              elevation: 8,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(32.r),
              color: Colors.transparent,
              child: Container(
                margin: EdgeInsets.only(top: 40.r),
                padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 12.r),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1B1F),
                  borderRadius: BorderRadius.circular(32.r),
                  border: Border.all(
                    color: widget.isError
                        ? Colors.red.shade400
                        : ColorConstantsThemeT4.primaryColorTop,
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      offset: const Offset(0, 4),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    widget.isError ? _buildErrorIcon() : _buildCheckIcon(),
                    SizedBox(width: 12.r),
                    Expanded(
                      child: Semantics(
                        identifier: widget.message,
                        excludeSemantics: true,
                        child: Text(
                          widget.message,
                          softWrap: true,
                          style: TextStyle(
                            color: widget.isError
                                ? Colors.red.shade300
                                : ColorConstantsThemeT4.primaryColorTop,
                            fontSize: 14.r,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          top = -100.r;
                        });
                        Future.delayed(const Duration(milliseconds: 400), () {
                          if (mounted) {
                            widget.onDismiss();
                          }
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.all(4.r),
                        child: Icon(
                          Icons.close,
                          color: widget.isError
                              ? Colors.red.shade300
                              : ColorConstantsThemeT4.primaryColorTop,
                          size: 18.r,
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
