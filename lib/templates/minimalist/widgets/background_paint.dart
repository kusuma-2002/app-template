/// Company: AppifyRetail.
/// Author: Jagadeesh
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// creates a custom blob shape with smooth curves, filled with a radial blue-to-transparent gradient, using quadratic Bézier curves.

/// Modifications:
///
///


import 'dart:math';

import 'package:flutter/material.dart';

class BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..shader = const RadialGradient(
        colors: [Colors.blue, Colors.transparent],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: min(size.width, size.height) / 2,
      ));

    Path path = Path()
      ..moveTo(size.width / 2, size.height / 2)
      ..quadraticBezierTo(
        size.width, size.height, size.width, size.height / 2)
      ..quadraticBezierTo(
        size.width, 0, size.width / 2, 0)
      ..quadraticBezierTo(
        0, 0, 0, size.height / 2)
      ..quadraticBezierTo(
        0, size.height, size.width / 2, size.height)
      ..lineTo(size.width / 2, size.height / 2) // connect the last point to the first point
      ..close(); // close the path

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}