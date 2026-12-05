import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

class SpiralBoard extends StatelessWidget {
  final List<BoardCell> cells;
  final List<PlayerState> players;
  final bool showCellNumbers;
  final int activePlayerIndex;

  const SpiralBoard({
    super.key,
    required this.cells,
    required this.players,
    this.showCellNumbers = false,
    this.activePlayerIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _SpiralBoardPainter(
          cells: cells,
          players: players,
          showCellNumbers: showCellNumbers,
          activePlayerIndex: activePlayerIndex,
        ),
      ),
    );
  }
}

class _SpiralBoardPainter extends CustomPainter {
  final List<BoardCell> cells;
  final List<PlayerState> players;
  final bool showCellNumbers;
  final int activePlayerIndex;

  _SpiralBoardPainter({
    required this.cells,
    required this.players,
    required this.showCellNumbers,
    required this.activePlayerIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final totalPlayable = cells.length - 1; // 0..(N-1) are path, N is FINISH
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = min(size.width, size.height) * 0.485;
    final finishR = maxR * 0.22;

    // 3 turns for 42 cases, ~2.4 for 30, ~3.5 for 60
    final double turns = totalPlayable <= 30
        ? 2.4
        : totalPlayable <= 42
            ? 3.0
            : 3.5;

    final double bandThickness = (maxR - finishR) / (turns + 1);
    final double totalAngle = turns * 2 * pi;
    const double startAngle = -pi / 2; // 12 o'clock
    const int arcSubSteps = 8;

    double outerRAt(double theta) => maxR - (theta / (2 * pi)) * bandThickness;
    double innerRAt(double theta) => outerRAt(theta) - bandThickness;

    // Compute balanced angular spans so inner cells are roomy and outer cells
    // aren't overly stretched (dTheta proportional to 1 / r^0.65).
    final weights = List<double>.generate(totalPlayable, (i) {
      final frac = (i + 0.5) / totalPlayable;
      final estMidR =
          outerRAt(frac * totalAngle) - bandThickness * 0.5;
      return 1.0 / pow(max(estMidR, finishR), 0.65);
    });
    final weightSum = weights.fold<double>(0, (a, b) => a + b);
    final thetas = List<double>.filled(totalPlayable + 1, 0.0);
    for (int i = 0; i < totalPlayable; i++) {
      thetas[i + 1] = thetas[i] + (weights[i] / weightSum) * totalAngle;
    }

    // Fill the seamless FINISH center bounded by the innermost spiral turn
    final finishPath = Path();
    const int finishSteps = 72;
    final double finishStartTheta = max(0.0, totalAngle - 2 * pi);
    for (int s = 0; s <= finishSteps; s++) {
      final th = finishStartTheta +
          (totalAngle - finishStartTheta) * (s / finishSteps);
      final a = startAngle + th;
      final r = innerRAt(th);
      final pt = Offset(center.dx + r * cos(a), center.dy + r * sin(a));
      if (s == 0) {
        finishPath.moveTo(pt.dx, pt.dy);
      } else {
        finishPath.lineTo(pt.dx, pt.dy);
      }
    }
    finishPath.close();

    final finishGradient = const RadialGradient(
      colors: [Color(0xFFFFF8DC), Color(0xFFFAD04E)],
    ).createShader(
      Rect.fromCircle(center: center, radius: finishR + bandThickness),
    );
    canvas.drawPath(finishPath, Paint()..shader = finishGradient);

    final borderPaint = Paint()
      ..color = AppColors.primaryNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;

    final labelFontSize = (bandThickness * 0.30).clamp(9.0, 14.5);
    final numberFontSize = (bandThickness * 0.23).clamp(7.5, 11.5);
    final pawnRadius = (bandThickness * 0.22).clamp(6.5, 11.0);

    final cellCenters = <int, Offset>{};

    for (int i = 0; i < totalPlayable; i++) {
      final th0 = thetas[i];
      final th1 = thetas[i + 1];

      final path = Path();
      for (int s = 0; s <= arcSubSteps; s++) {
        final th = th0 + (th1 - th0) * (s / arcSubSteps);
        final a = startAngle + th;
        final r = outerRAt(th);
        final pt = Offset(center.dx + r * cos(a), center.dy + r * sin(a));
        if (s == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      for (int s = arcSubSteps; s >= 0; s--) {
        final th = th0 + (th1 - th0) * (s / arcSubSteps);
        final a = startAngle + th;
        final r = innerRAt(th);
        path.lineTo(center.dx + r * cos(a), center.dy + r * sin(a));
      }
      path.close();

      final cell = cells[i];
      Color fillColor = Colors.white;
      if (i == 0) {
        fillColor = const Color(0xFFE8F7EE);
      } else {
        switch (cell.type) {
          case SpecialCellType.normal:
            fillColor = Colors.white;
            break;
          case SpecialCellType.bonus:
            fillColor = AppColors.bonusBg;
            break;
          case SpecialCellType.malus:
            fillColor = AppColors.malusBg;
            break;
          case SpecialCellType.extraTurn:
          case SpecialCellType.shield:
          case SpecialCellType.portal:
            fillColor = AppColors.eventBg;
            break;
          case SpecialCellType.shortcut:
            fillColor = AppColors.shortcutBg;
            break;
        }
      }

      canvas.drawPath(path, Paint()..color = fillColor);
      canvas.drawPath(path, borderPaint);

      final midTh = (th0 + th1) / 2;
      final midA = startAngle + midTh;
      final midR = outerRAt(midTh) - bandThickness / 2;
      final cellCenter = Offset(
        center.dx + midR * cos(midA),
        center.dy + midR * sin(midA),
      );
      cellCenters[i] = cellCenter;

      // Draw cell label (Start, +10, -5, emoji, or cell number)
      if (i == 0) {
        _drawText(
          canvas,
          'Start →',
          cellCenter,
          color: AppColors.bonusText,
          fontSize: labelFontSize * 0.92,
          bold: true,
        );
      } else if (cell.type != SpecialCellType.normal) {
        Color textColor = AppColors.primaryNavy;
        if (cell.type == SpecialCellType.bonus) textColor = AppColors.bonusText;
        if (cell.type == SpecialCellType.malus) textColor = AppColors.malusText;
        if (cell.type == SpecialCellType.shortcut) {
          textColor = AppColors.shortcutText;
        }
        _drawText(
          canvas,
          cell.displayLabel,
          cellCenter,
          color: textColor,
          fontSize: labelFontSize,
          bold: true,
        );
      } else if (showCellNumbers) {
        _drawText(
          canvas,
          '$i',
          cellCenter,
          color: AppColors.textMuted,
          fontSize: numberFontSize,
          bold: false,
        );
      }
    }

    cellCenters[totalPlayable] = center;

    // Connected starting bay just before cell 0 so pawns start outside the
    // Start cell without any floating/detached circle.
    final dockSpan = thetas[1] - thetas[0];
    final dockTh0 = -dockSpan;
    const dockTh1 = 0.0;
    final dockOuterR = maxR;
    final dockInnerR = maxR - bandThickness;

    final dockPath = Path();
    for (int s = 0; s <= arcSubSteps; s++) {
      final th = dockTh0 + (dockTh1 - dockTh0) * (s / arcSubSteps);
      final a = startAngle + th;
      final pt = Offset(
        center.dx + dockOuterR * cos(a),
        center.dy + dockOuterR * sin(a),
      );
      if (s == 0) {
        dockPath.moveTo(pt.dx, pt.dy);
      } else {
        dockPath.lineTo(pt.dx, pt.dy);
      }
    }
    for (int s = arcSubSteps; s >= 0; s--) {
      final th = dockTh0 + (dockTh1 - dockTh0) * (s / arcSubSteps);
      final a = startAngle + th;
      dockPath.lineTo(
        center.dx + dockInnerR * cos(a),
        center.dy + dockInnerR * sin(a),
      );
    }
    dockPath.close();

    canvas.drawPath(dockPath, Paint()..color = const Color(0xFFF3F4F8));
    canvas.drawPath(dockPath, borderPaint);

    final dockMidA = startAngle + (dockTh0 + dockTh1) / 2;
    final dockMidR = (dockOuterR + dockInnerR) / 2;
    final startDockCenter = Offset(
      center.dx + dockMidR * cos(dockMidA),
      center.dy + dockMidR * sin(dockMidA),
    );
    _drawText(
      canvas,
      '🚩',
      startDockCenter,
      color: AppColors.primaryNavy,
      fontSize: labelFontSize,
      bold: false,
    );
    // Use the connected starting bay as the visual anchor for pawns at position 0
    cellCenters[0] = startDockCenter;

    // Draw FINISH crown + label in the seamless golden center
    final finishFontSize = (finishR * 0.34).clamp(12.0, 20.0);
    _drawText(
      canvas,
      '🏆',
      center - Offset(0, finishFontSize * 0.72),
      color: AppColors.finishRed,
      fontSize: finishFontSize * 0.95,
      bold: false,
    );
    _drawText(
      canvas,
      'FINISH',
      center + Offset(0, finishFontSize * 0.42),
      color: AppColors.finishRed,
      fontSize: finishFontSize,
      bold: true,
      letterSpacing: 1.5,
    );

    // Draw pawns grouped by cell so overlapping pawns fan out neatly
    final grouped = <int, List<PlayerState>>{};
    for (final p in players) {
      grouped.putIfAbsent(p.position, () => []).add(p);
    }

    for (final entry in grouped.entries) {
      final base = cellCenters[entry.key] ?? center;
      final group = entry.value;
      for (int idx = 0; idx < group.length; idx++) {
        Offset pos = base;
        if (group.length > 1) {
          final angle = (2 * pi * idx) / group.length;
          pos = base +
              Offset(cos(angle) * pawnRadius * 0.85, sin(angle) * pawnRadius * 0.85);
        }
        final player = group[idx];
        final isActive = players.indexOf(player) == activePlayerIndex;
        final color = player.profile.color;
        if (isActive) {
          canvas.drawCircle(
            pos,
            pawnRadius + 3.0,
            Paint()
              ..color = AppColors.diceYellow
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4,
          );
        }
        canvas.drawCircle(
          pos + const Offset(0, 1.5),
          pawnRadius,
          Paint()..color = Colors.black.withValues(alpha: 0.22),
        );
        canvas.drawCircle(pos, pawnRadius, Paint()..color = Colors.white);
        canvas.drawCircle(pos, pawnRadius * 0.72, Paint()..color = color);
        canvas.drawCircle(pos, pawnRadius * 0.27, Paint()..color = Colors.white);
      }
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    required Color color,
    required double fontSize,
    required bool bold,
    double letterSpacing = 0,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          letterSpacing: letterSpacing,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _SpiralBoardPainter oldDelegate) => true;
}
