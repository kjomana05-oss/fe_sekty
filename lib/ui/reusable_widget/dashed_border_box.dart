import 'dart:ui';

import 'package:flutter/material.dart';

/// يرسم إطارًا متقطعًا على شكل مستطيل بحواف دائرية حول [child].
/// لا يوفّر Flutter إطارًا متقطعًا جاهزًا، لذا نستخدم painter صغيرًا
/// بدلًا من إضافة package.
class DashedBorderBox extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  const DashedBorderBox({
    super.key,
    required this.child,
    required this.color,
    this.radius = 14,
    this.strokeWidth = 1.2,
    this.dashLength = 5,
    this.gapLength = 4,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      // نستخدم foregroundPainter حتى يبقى الإطار ظاهرًا فوق خلفية الـ child.
      foregroundPainter: _DashedRRectPainter(
        color: color,
        radius: radius,
        strokeWidth: strokeWidth,
        dashLength: dashLength,
        gapLength: gapLength,
      ),
      child: child,
    );
  }
}

/// الـ painter الذي يرسم شرطات الإطار فعليًا.
class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  const _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    // إزاحة للداخل بمقدار نصف سُمك الخط حتى لا يُقص عند الحواف.
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );

    // نمشي على طول المحيط ونرسم شرطة ثم فراغًا بالتناوب.
    for (final PathMetric metric
        in (Path()..addRRect(rrect)).computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length); // آخر شرطة لا تتجاوز نهاية المسار
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  // إعادة الرسم فقط عند تغيّر أي خاصية تؤثر على الشكل
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.dashLength != dashLength ||
      old.gapLength != gapLength;
}
