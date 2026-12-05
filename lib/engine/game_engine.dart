import 'dart:math';
import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import 'board_generator.dart';

class MoveOutcome {
  final int diceValue;
  final List<int> stepPath;
  final List<int>? secondaryPath; // For bonus/malus/shortcut/portal jump
  final SpecialCellType? triggeredType;
  final bool extraTurn;
  final bool bounced;
  final bool shielded;
  final bool didWin;
  final String message;

  const MoveOutcome({
    required this.diceValue,
    required this.stepPath,
    this.secondaryPath,
    this.triggeredType,
    this.extraTurn = false,
    this.bounced = false,
    this.shielded = false,
    this.didWin = false,
    required this.message,
  });
}

class GameEngine {
  final GameConfig config;
  final List<BoardCell> cells;
  final List<PlayerState> players;
  final Random _rng;

  int currentPlayerIndex = 0;
  int? winnerIndex;
  int consecutiveSixes = 0;
  bool armedTurbo = false;
  bool armedBrake = false;

  GameEngine({
    required this.config,
    List<BoardCell>? customCells,
    Random? rng,
  })  : _rng = rng ?? Random(),
        cells = customCells ??
            BoardGenerator.generate(
              size: config.boardSize,
              enableEvents: config.enableEvents,
              enableShortcuts: config.enableShortcuts,
              density: config.density,
            ),
        players = config.players
            .map((profile) => PlayerState(profile: profile))
            .toList();

  int get finishIndex => config.boardSize;
  PlayerState get currentPlayer => players[currentPlayerIndex];
  bool get isFinished => winnerIndex != null;

  int rollDice() => _rng.nextInt(6) + 1;

  void toggleTurbo() {
    if (!currentPlayer.hasTurboPower) return;
    armedTurbo = !armedTurbo;
    if (armedTurbo) armedBrake = false;
  }

  void toggleBrake() {
    if (!currentPlayer.hasBrakePower) return;
    armedBrake = !armedBrake;
    if (armedBrake) armedTurbo = false;
  }

  bool activateShieldPower() {
    if (!currentPlayer.hasShieldPower || currentPlayer.hasShield) return false;
    currentPlayer.hasShieldPower = false;
    currentPlayer.hasShield = true;
    return true;
  }

  /// Resolves a full turn for [currentPlayer] with [diceValue].
  /// Updates [currentPlayer] state and stats, and returns [MoveOutcome]
  /// containing the step-by-step animation path.
  MoveOutcome resolveTurn(int diceValue, AppStrings strings) {
    final player = currentPlayer;
    player.rollsCount += 1;

    // Ludo rule: 3 consecutive 6s forfeit the turn
    if (diceValue == 6) {
      consecutiveSixes += 1;
      if (consecutiveSixes >= 3) {
        consecutiveSixes = 0;
        armedTurbo = false;
        armedBrake = false;
        currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
        return MoveOutcome(
          diceValue: diceValue,
          stepPath: const [],
          message: strings.threeSixesMsg(player.profile.name),
        );
      }
    } else {
      consecutiveSixes = 0;
    }

    int effectiveRoll = diceValue;
    if (armedTurbo && player.hasTurboPower) {
      effectiveRoll = diceValue + 2;
      player.hasTurboPower = false;
    } else if (armedBrake && player.hasBrakePower) {
      effectiveRoll = max(1, diceValue - 1);
      player.hasBrakePower = false;
    }
    armedTurbo = false;
    armedBrake = false;

    final startPos = player.position;
    final stepPath = <int>[];
    bool bounced = false;
    int landedPos;

    final rawTarget = startPos + effectiveRoll;
    if (rawTarget <= finishIndex) {
      for (int p = startPos + 1; p <= rawTarget; p++) {
        stepPath.add(p);
      }
      landedPos = rawTarget;
    } else if (config.exactFinishRequired) {
      bounced = true;
      for (int p = startPos + 1; p <= finishIndex; p++) {
        stepPath.add(p);
      }
      final overshoot = rawTarget - finishIndex;
      final bouncedPos = max(0, finishIndex - overshoot);
      for (int p = finishIndex - 1; p >= bouncedPos; p--) {
        stepPath.add(p);
      }
      player.stepsBackward += overshoot;
      landedPos = bouncedPos;
    } else {
      for (int p = startPos + 1; p <= finishIndex; p++) {
        stepPath.add(p);
      }
      landedPos = finishIndex;
    }

    player.position = landedPos;

    if (landedPos == finishIndex) {
      winnerIndex = currentPlayerIndex;
      return MoveOutcome(
        diceValue: diceValue,
        stepPath: stepPath,
        bounced: bounced,
        didWin: true,
        message: strings.winsTheGame(player.profile.name),
      );
    }

    // Check special cell at landedPos
    final cell = cells[landedPos];
    List<int>? secondaryPath;
    bool extraTurn = false;
    bool shielded = false;
    SpecialCellType? triggeredType;
    String msg = bounced
        ? strings.bounceMsg(player.profile.name, landedPos)
        : strings.rolledMsg(player.profile.name, diceValue);

    switch (cell.type) {
      case SpecialCellType.normal:
        break;
      case SpecialCellType.bonus:
        triggeredType = SpecialCellType.bonus;
        player.bonusCount += 1;
        final target = min(finishIndex, landedPos + cell.value);
        secondaryPath = [
          for (int p = landedPos + 1; p <= target; p++) p,
        ];
        player.position = target;
        msg = strings.bonusMsg(player.profile.name, cell.value);
        if (target == finishIndex) {
          winnerIndex = currentPlayerIndex;
        }
        break;
      case SpecialCellType.malus:
        triggeredType = SpecialCellType.malus;
        if (player.hasShield) {
          player.hasShield = false;
          shielded = true;
          msg = strings.shieldBlockedMsg(player.profile.name);
        } else {
          player.malusCount += 1;
          final backAmount = cell.value.abs();
          final target = max(0, landedPos - backAmount);
          secondaryPath = [
            for (int p = landedPos - 1; p >= target; p--) p,
          ];
          player.stepsBackward += (landedPos - target);
          player.position = target;
          msg = strings.malusMsg(player.profile.name, backAmount);
        }
        break;
      case SpecialCellType.extraTurn:
        triggeredType = SpecialCellType.extraTurn;
        player.eventsCount += 1;
        extraTurn = true;
        msg = strings.extraTurnMsg(player.profile.name);
        break;
      case SpecialCellType.shield:
        triggeredType = SpecialCellType.shield;
        player.eventsCount += 1;
        player.hasShield = true;
        msg = strings.shieldGainMsg(player.profile.name);
        break;
      case SpecialCellType.shortcut:
        triggeredType = SpecialCellType.shortcut;
        player.eventsCount += 1;
        final target = cell.value.clamp(0, finishIndex);
        secondaryPath = [target];
        player.position = target;
        msg = strings.shortcutMsg(player.profile.name, target);
        if (target == finishIndex) {
          winnerIndex = currentPlayerIndex;
        }
        break;
      case SpecialCellType.portal:
        triggeredType = SpecialCellType.portal;
        player.eventsCount += 1;
        final target = cell.value.clamp(0, finishIndex);
        secondaryPath = [target];
        if (target < landedPos) {
          player.stepsBackward += (landedPos - target);
        }
        player.position = target;
        msg = strings.portalMsg(player.profile.name, target);
        break;
    }

    final didWin = winnerIndex != null;

    // Ludo rule: rolling a 6 grants an extra turn
    if (!didWin && diceValue == 6) {
      extraTurn = true;
      if (triggeredType == null && !bounced) {
        msg = strings.rollSixExtraMsg(player.profile.name);
      }
    }

    // Ludo rule: landing on an opponent bumps them back 4 spaces (safe on shield/extraTurn)
    final isSafeCell = cell.type == SpecialCellType.shield ||
        cell.type == SpecialCellType.extraTurn;
    if (!didWin &&
        player.position > 0 &&
        player.position < finishIndex &&
        !isSafeCell) {
      for (final other in players) {
        if (other != player && other.position == player.position) {
          if (other.hasShield) {
            other.hasShield = false;
            msg = '$msg\n${strings.captureBlockedMsg(other.profile.name)}';
          } else {
            final backTarget = max(0, other.position - 4);
            other.stepsBackward += (other.position - backTarget);
            other.position = backTarget;
            msg = '$msg\n${strings.captureMsg(player.profile.name, other.profile.name, 4)}';
          }
        }
      }
    }

    if (!didWin && !extraTurn) {
      consecutiveSixes = 0;
      currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
    }

    return MoveOutcome(
      diceValue: diceValue,
      stepPath: stepPath,
      secondaryPath: secondaryPath,
      triggeredType: triggeredType,
      extraTurn: extraTurn,
      bounced: bounced,
      shielded: shielded,
      didWin: didWin,
      message: msg,
    );
  }

  /// Returns players sorted by descending board position (winner first).
  List<PlayerState> get standings {
    final copy = List<PlayerState>.from(players);
    copy.sort((a, b) => b.position.compareTo(a.position));
    return copy;
  }
}
