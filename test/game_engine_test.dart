import 'package:flutter_test/flutter_test.dart';
import 'package:l_odyssee/engine/board_generator.dart';
import 'package:l_odyssee/engine/game_engine.dart';
import 'package:l_odyssee/l10n/app_strings.dart';
import 'package:l_odyssee/models/game_models.dart';

void main() {
  const strings = AppStrings('fr');
  final players = [
    const PlayerProfile(id: 'p1', name: 'Joueur 1', colorValue: 0xFF051B5E),
    const PlayerProfile(id: 'p2', name: 'Joueur 2', colorValue: 0xFFE91E63),
  ];

  test('BoardGenerator produces exact size + 1 cells', () {
    for (final size in [30, 42, 60]) {
      final cells = BoardGenerator.generate(size: size, seed: 123);
      expect(cells.length, size + 1);
      expect(cells.first.type, SpecialCellType.normal);
      expect(cells.last.type, SpecialCellType.normal);
    }
  });

  test('Exact finish bounces back when overshooting', () {
    final cells = List.generate(31, (i) => BoardCell(index: i));
    final engine = GameEngine(
      config: GameConfig(
        mode: GameMode.passAndPlay,
        players: players,
        boardSize: 30,
        exactFinishRequired: true,
      ),
      customCells: cells,
    );

    engine.players[0].position = 28;
    final outcome = engine.resolveTurn(5, strings);

    expect(outcome.bounced, isTrue);
    expect(outcome.didWin, isFalse);
    expect(engine.players[0].position, 27); // 28 -> 30 -> 27
    expect(engine.players[0].stepsBackward, 3);
  });

  test('Non-exact finish wins when overshooting', () {
    final cells = List.generate(31, (i) => BoardCell(index: i));
    final engine = GameEngine(
      config: GameConfig(
        mode: GameMode.passAndPlay,
        players: players,
        boardSize: 30,
        exactFinishRequired: false,
      ),
      customCells: cells,
    );

    engine.players[0].position = 28;
    final outcome = engine.resolveTurn(5, strings);

    expect(outcome.didWin, isTrue);
    expect(engine.players[0].position, 30);
    expect(engine.winnerIndex, 0);
  });

  test('Shield blocks malus cell', () {
    final cells = List.generate(31, (i) => BoardCell(index: i));
    cells[5] = const BoardCell(index: 5, type: SpecialCellType.malus, value: -10);

    final engine = GameEngine(
      config: GameConfig(
        mode: GameMode.passAndPlay,
        players: players,
        boardSize: 30,
        exactFinishRequired: true,
      ),
      customCells: cells,
    );

    engine.players[0].hasShield = true;
    final outcome = engine.resolveTurn(5, strings);

    expect(outcome.shielded, isTrue);
    expect(engine.players[0].position, 5);
    expect(engine.players[0].hasShield, isFalse);
  });

  test('ExtraTurn keeps currentPlayerIndex on same player', () {
    final cells = List.generate(31, (i) => BoardCell(index: i));
    cells[4] = const BoardCell(index: 4, type: SpecialCellType.extraTurn);

    final engine = GameEngine(
      config: GameConfig(
        mode: GameMode.passAndPlay,
        players: players,
        boardSize: 30,
        exactFinishRequired: true,
      ),
      customCells: cells,
    );

    final outcome = engine.resolveTurn(4, strings);

    expect(outcome.extraTurn, isTrue);
    expect(engine.currentPlayerIndex, 0);
  });

  test('Odyssey Powers apply +2 turbo, -1 brake, and shield once per match', () {
    final cells = List.generate(31, (i) => BoardCell(index: i));
    final engine = GameEngine(
      config: GameConfig(
        mode: GameMode.passAndPlay,
        players: players,
        boardSize: 30,
        exactFinishRequired: true,
      ),
      customCells: cells,
    );

    // Player 0 arms Turbo (+2) and rolls 3 -> moves 5
    engine.toggleTurbo();
    expect(engine.armedTurbo, isTrue);
    engine.resolveTurn(3, strings);
    expect(engine.players[0].position, 5);
    expect(engine.players[0].hasTurboPower, isFalse);

    // Player 1 activates Shield power and arms Brake (-1) on roll 4 -> moves 3
    expect(engine.activateShieldPower(), isTrue);
    expect(engine.players[1].hasShield, isTrue);
    expect(engine.activateShieldPower(), isFalse); // single-use per match
    engine.toggleBrake();
    engine.resolveTurn(4, strings);
    expect(engine.players[1].position, 3);
    expect(engine.players[1].hasBrakePower, isFalse);
  });

  test('Ludo rules: rolling 6 grants extra turn and 3 sixes forfeits turn', () {
    final cells = List.generate(31, (i) => BoardCell(index: i));
    final engine = GameEngine(
      config: GameConfig(
        mode: GameMode.passAndPlay,
        players: players,
        boardSize: 30,
        exactFinishRequired: true,
      ),
      customCells: cells,
    );

    final r1 = engine.resolveTurn(6, strings);
    expect(r1.extraTurn, isTrue);
    expect(engine.currentPlayerIndex, 0);
    expect(engine.players[0].position, 6);

    final r2 = engine.resolveTurn(6, strings);
    expect(r2.extraTurn, isTrue);
    expect(engine.currentPlayerIndex, 0);
    expect(engine.players[0].position, 12);

    final r3 = engine.resolveTurn(6, strings);
    expect(r3.extraTurn, isFalse);
    expect(engine.currentPlayerIndex, 1);
    expect(engine.players[0].position, 12);
  });

  test('Ludo rules: landing on opponent bumps them back 4 spaces', () {
    final cells = List.generate(31, (i) => BoardCell(index: i));
    final engine = GameEngine(
      config: GameConfig(
        mode: GameMode.passAndPlay,
        players: players,
        boardSize: 30,
        exactFinishRequired: true,
      ),
      customCells: cells,
    );

    engine.players[1].position = 5;
    engine.resolveTurn(5, strings);
    expect(engine.players[0].position, 5);
    expect(engine.players[1].position, 1);
  });
}
