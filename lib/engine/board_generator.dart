import 'dart:math';
import '../models/game_models.dart';

class BoardGenerator {
  static List<BoardCell> generate({
    required int size,
    bool enableEvents = true,
    bool enableShortcuts = true,
    SpecialDensity density = SpecialDensity.medium,
    int? seed,
  }) {
    final rng = Random(seed);
    final cells = List<BoardCell>.generate(
      size + 1, // 0 = Start, size = FINISH
      (i) => BoardCell(index: i),
    );

    // Classic balanced ratio based on screenshot (42 cases had ~4 bonuses & ~3 maluses)
    final double ratio;
    switch (density) {
      case SpecialDensity.low:
        ratio = 0.14;
        break;
      case SpecialDensity.medium:
        ratio = 0.24;
        break;
      case SpecialDensity.high:
        ratio = 0.34;
        break;
    }

    final targetSpecials = max(4, (size * ratio).round());
    final candidateIndices = <int>[
      for (int i = 2; i < size - 1; i++) i,
    ]..shuffle(rng);

    final chosen = <int>[];
    for (final idx in candidateIndices) {
      if (chosen.length >= targetSpecials) break;
      // Avoid clustering two special cells right next to each other
      if (chosen.any((c) => (c - idx).abs() <= 1)) continue;
      chosen.add(idx);
    }

    final bonusValues = [5, 7, 10];
    final malusValues = [-5, -10];

    for (int i = 0; i < chosen.length; i++) {
      final idx = chosen[i];
      final roll = rng.nextDouble();

      if (enableShortcuts && roll < 0.14 && idx < size - 8) {
        final jump = idx + 6 + rng.nextInt(5);
        cells[idx] = BoardCell(
          index: idx,
          type: SpecialCellType.shortcut,
          value: jump.clamp(idx + 3, size - 1),
        );
      } else if (enableEvents && roll < 0.24) {
        cells[idx] = BoardCell(
          index: idx,
          type: SpecialCellType.extraTurn,
        );
      } else if (enableEvents && roll < 0.33) {
        cells[idx] = BoardCell(
          index: idx,
          type: SpecialCellType.shield,
        );
      } else if (enableEvents && roll < 0.40 && idx > 5 && idx < size - 5) {
        // Portal: can teleport forward or backward! ("Tous les pas en arrière ne sont pas une perte")
        final delta = (rng.nextBool() ? 1 : -1) * (4 + rng.nextInt(5));
        final target = (idx + delta).clamp(1, size - 2);
        cells[idx] = BoardCell(
          index: idx,
          type: SpecialCellType.portal,
          value: target,
        );
      } else if (roll < 0.72) {
        final val = bonusValues[rng.nextInt(bonusValues.length)];
        cells[idx] = BoardCell(
          index: idx,
          type: SpecialCellType.bonus,
          value: val,
        );
      } else {
        // Malus only if it doesn't push far below 0
        final val = idx <= 6 ? -5 : malusValues[rng.nextInt(malusValues.length)];
        cells[idx] = BoardCell(
          index: idx,
          type: SpecialCellType.malus,
          value: val,
        );
      }
    }

    return cells;
  }
}
