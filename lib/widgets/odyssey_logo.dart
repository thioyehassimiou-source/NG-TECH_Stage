import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class OdysseyLogo extends StatelessWidget {
  final double size;
  const OdysseyLogo({super.key, this.size = 112});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNavy.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.09),
      child: CustomPaint(
        painter: _OdysseyLogoPainter(),
      ),
    );
  }
}

class _OdysseyLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer gold border
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = AppColors.gold,
    );

    // Inner dark navy circle
    canvas.drawCircle(
      center,
      radius * 0.88,
      Paint()..color = AppColors.primaryNavy,
    );

    // Cream/light-gold spiral
    final spiralPaint = Paint()
      ..color = const Color(0xFFF3E4A2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round;

    final path = Path();
    const turns = 1.85;
    const steps = 90;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = -pi * 0.45 + t * turns * 2 * pi;
      final r = radius * (0.14 + 0.64 * t);
      final pt = Offset(
        center.dx + r * cos(angle),
        center.dy + r * sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(path, spiralPaint);

    // Orange-gold Y-compass symbol in center
    final yPaint = Paint()
      ..color = const Color(0xFFE68A00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.round;

    final armLen = radius * 0.36;
    canvas.drawLine(center, Offset(center.dx, center.dy + armLen), yPaint);
    canvas.drawLine(
      center,
      Offset(center.dx - armLen * cos(pi / 6), center.dy - armLen * sin(pi / 6)),
      yPaint,
    );
    canvas.drawLine(
      center,
      Offset(center.dx + armLen * cos(pi / 6), center.dy - armLen * sin(pi / 6)),
      yPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
