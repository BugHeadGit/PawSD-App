import 'dart:math' as math;

import 'package:flutter/material.dart';

class PawMark extends StatelessWidget {
  const PawMark({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PawPainter(color)),
    );
  }
}

class _PawPainter extends CustomPainter {
  const _PawPainter(this.color);

  final Color color;

  static const _box = Rect.fromLTRB(393, 421, 1531, 1521);

  static final Path _pad = Path()
    ..moveTo(960, 870)
    ..cubicTo(1040, 870, 1085, 930, 1115, 1000)
    ..cubicTo(1150, 1080, 1190, 1115, 1225, 1140)
    ..cubicTo(1290, 1190, 1327, 1250, 1327, 1330)
    ..cubicTo(1327, 1440, 1250, 1520, 1150, 1520)
    ..cubicTo(1080, 1520, 1020, 1450, 960, 1450)
    ..cubicTo(900, 1450, 840, 1520, 770, 1520)
    ..cubicTo(670, 1520, 597, 1440, 597, 1330)
    ..cubicTo(597, 1250, 640, 1190, 705, 1140)
    ..cubicTo(740, 1115, 780, 1080, 815, 1000)
    ..cubicTo(840, 930, 880, 870, 960, 870)
    ..close();

  void _toe(Canvas canvas, Paint paint, double cx, double cy, double rx,
      double ry, double degrees) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(degrees * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
      paint,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    final scale = math.min(size.width / _box.width, size.height / _box.height);
    canvas.translate(
      (size.width - _box.width * scale) / 2,
      (size.height - _box.height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.translate(-_box.left, -_box.top);
    _toe(canvas, paint, 773, 626, 140, 205, 0);
    _toe(canvas, paint, 1150, 626, 140, 205, 0);
    _toe(canvas, paint, 544, 934, 125, 200, -25);
    _toe(canvas, paint, 1380, 934, 125, 200, 25);
    canvas.drawPath(_pad, paint);
  }

  @override
  bool shouldRepaint(_PawPainter old) => old.color != color;
}
