import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CreamBackdrop extends StatelessWidget {
  final Widget child;
  const CreamBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.25),
          radius: 1.15,
          colors: [
            Color(0xFFFFFDF7),
            AppColors.creamBg,
            Color(0xFFF3EBD4),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ConcentricRingsPainter(),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _ConcentricRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    final paint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final maxR = max(size.width, size.height) * 0.85;
    for (double r = 60; r < maxR; r += 40) {
      canvas.drawCircle(center, r, paint);
    }

    // Subtle decorative golden sparkles
    final sparklePaint = Paint()..color = AppColors.gold.withValues(alpha: 0.22);
    final rng = Random(42);
    for (int i = 0; i < 18; i++) {
      final sx = rng.nextDouble() * size.width;
      final sy = rng.nextDouble() * size.height;
      final sr = 1.5 + rng.nextDouble() * 2.2;
      canvas.drawCircle(Offset(sx, sy), sr, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
