import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedDice extends StatelessWidget {
  final int value;
  final bool isRolling;
  final Animation<double> rollAnimation;
  final VoidCallback? onTap;

  const AnimatedDice({
    super.key,
    required this.value,
    required this.isRolling,
    required this.rollAnimation,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: rollAnimation,
        builder: (context, child) {
          final t = rollAnimation.value;
          final angle = isRolling ? sin(t * pi * 6) * 0.25 : 0.0;
          final scale = isRolling ? 1.0 + sin(t * pi) * 0.14 : 1.0;

          return Transform.rotate(
            angle: angle,
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          );
        },
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFE57F),
                AppColors.diceYellow,
                Color(0xFFF5B400),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.diceBorder, width: 2.5),
            boxShadow: [
              const BoxShadow(
                color: Color(0xFFC68A00),
                offset: Offset(0, 4),
                blurRadius: 0,
              ),
              BoxShadow(
                color: AppColors.diceBorder.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _DicePipsPainter(value.clamp(1, 6)),
          ),
        ),
      ),
    );
  }
}

class _DicePipsPainter extends CustomPainter {
  final int value;
  _DicePipsPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1A1A1A);
    final r = size.width * 0.085;
    final c = size.width / 2;
    final lo = size.width * 0.27;
    final hi = size.width * 0.73;

    void pip(double x, double y) => canvas.drawCircle(Offset(x, y), r, paint);

    switch (value) {
      case 1:
        pip(c, c);
        break;
      case 2:
        pip(lo, lo);
        pip(hi, hi);
        break;
      case 3:
        pip(lo, lo);
        pip(c, c);
        pip(hi, hi);
        break;
      case 4:
        pip(lo, lo);
        pip(hi, lo);
        pip(lo, hi);
        pip(hi, hi);
        break;
      case 5:
        pip(lo, lo);
        pip(hi, lo);
        pip(c, c);
        pip(lo, hi);
        pip(hi, hi);
        break;
      case 6:
        pip(lo, lo);
        pip(hi, lo);
        pip(lo, c);
        pip(hi, c);
        pip(lo, hi);
        pip(hi, hi);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _DicePipsPainter oldDelegate) =>
      oldDelegate.value != value;
}
