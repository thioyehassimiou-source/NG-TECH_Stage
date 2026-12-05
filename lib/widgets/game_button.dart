import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum GameButtonVariant { gold, navy }

/// Tactile 3D-bevel primary button inspired by top mobile board games.
class GamePrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final GameButtonVariant variant;
  final double height;

  const GamePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = GameButtonVariant.gold,
    this.height = 58,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final isGold = variant == GameButtonVariant.gold;

    final topColor = !enabled
        ? const Color(0xFFD5D8E0)
        : isGold
            ? const Color(0xFFFFDE59)
            : const Color(0xFF123288);
    final bottomColor = !enabled
        ? const Color(0xFFC2C6D1)
        : isGold
            ? const Color(0xFFF5B400)
            : AppColors.primaryNavy;
    final lipColor = !enabled
        ? const Color(0xFFA7ACB8)
        : isGold
            ? const Color(0xFFC68A00)
            : AppColors.navyDark;
    final textColor = !enabled
        ? const Color(0xFF6B7280)
        : isGold
            ? AppColors.primaryNavy
            : Colors.white;

    return GestureDetector(
      onTap: onPressed,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: enabled ? 1.0 : 0.8,
        child: Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: enabled
                  ? (isGold ? const Color(0xFFE5A400) : AppColors.navyDark)
                  : const Color(0xFFB3B8C4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: lipColor,
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
              if (enabled)
                BoxShadow(
                  color: bottomColor.withValues(alpha: 0.35),
                  offset: const Offset(0, 8),
                  blurRadius: 14,
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: textColor, size: 24),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
