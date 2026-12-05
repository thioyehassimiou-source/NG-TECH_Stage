import 'package:flutter/material.dart';

enum AnimationSpeed { slow, normal, fast }

extension AnimationSpeedX on AnimationSpeed {
  Duration get stepDuration {
    switch (this) {
      case AnimationSpeed.slow:
        return const Duration(milliseconds: 650);
      case AnimationSpeed.normal:
        return const Duration(milliseconds: 420);
      case AnimationSpeed.fast:
        return const Duration(milliseconds: 220);
    }
  }

  Duration get diceDuration {
    switch (this) {
      case AnimationSpeed.slow:
        return const Duration(milliseconds: 900);
      case AnimationSpeed.normal:
        return const Duration(milliseconds: 600);
      case AnimationSpeed.fast:
        return const Duration(milliseconds: 320);
    }
  }
}

enum GameMode { vsVirtual, passAndPlay, custom }

enum SpecialDensity { low, medium, high }

enum SpecialCellType {
  normal,
  bonus,
  malus,
  extraTurn,
  shield,
  shortcut,
  portal,
}

class BoardCell {
  final int index;
  final SpecialCellType type;
  final int value; // e.g., +10, -5, or target index for shortcut/portal

  const BoardCell({
    required this.index,
    this.type = SpecialCellType.normal,
    this.value = 0,
  });

  String get displayLabel {
    switch (type) {
      case SpecialCellType.normal:
        return '';
      case SpecialCellType.bonus:
        return '+$value';
      case SpecialCellType.malus:
        return '$value'; // already negative, e.g. -5, -10
      case SpecialCellType.extraTurn:
        return '🎲';
      case SpecialCellType.shield:
        return '🛡️';
      case SpecialCellType.shortcut:
        return '⚡$value';
      case SpecialCellType.portal:
        return '🌀';
    }
  }
}

class PlayerProfile {
  final String id;
  final String name;
  final int colorValue;
  final int avatarIndex;
  final bool isBot;

  const PlayerProfile({
    required this.id,
    required this.name,
    required this.colorValue,
    this.avatarIndex = 0,
    this.isBot = false,
  });

  Color get color => Color(colorValue);

  PlayerProfile copyWith({
    String? name,
    int? colorValue,
    int? avatarIndex,
    bool? isBot,
  }) {
    return PlayerProfile(
      id: id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      isBot: isBot ?? this.isBot,
    );
  }
}

class PlayerState {
  final PlayerProfile profile;
  int position;
  bool hasShield;
  bool hasTurboPower;
  bool hasBrakePower;
  bool hasShieldPower;
  int rollsCount;
  int bonusCount;
  int malusCount;
  int eventsCount;
  int stepsBackward;

  PlayerState({
    required this.profile,
    this.position = 0,
    this.hasShield = false,
    this.hasTurboPower = true,
    this.hasBrakePower = true,
    this.hasShieldPower = true,
    this.rollsCount = 0,
    this.bonusCount = 0,
    this.malusCount = 0,
    this.eventsCount = 0,
    this.stepsBackward = 0,
  });
}

class GameSettings {
  final bool musicEnabled;
  final bool sfxEnabled;
  final AnimationSpeed animationSpeed;
  final int boardSize; // 30, 42, or 60
  final bool exactFinishRequired;
  final bool showCellNumbers;
  final String language; // 'fr' or 'en'
  final String playerName;
  final int playerColorValue;
  final int playerAvatarIndex;

  const GameSettings({
    this.musicEnabled = true,
    this.sfxEnabled = true,
    this.animationSpeed = AnimationSpeed.normal,
    this.boardSize = 42,
    this.exactFinishRequired = true,
    this.showCellNumbers = false,
    this.language = 'fr',
    this.playerName = 'Joueur 1',
    this.playerColorValue = 0xFF051B5E,
    this.playerAvatarIndex = 0,
  });

  GameSettings copyWith({
    bool? musicEnabled,
    bool? sfxEnabled,
    AnimationSpeed? animationSpeed,
    int? boardSize,
    bool? exactFinishRequired,
    bool? showCellNumbers,
    String? language,
    String? playerName,
    int? playerColorValue,
    int? playerAvatarIndex,
  }) {
    return GameSettings(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      animationSpeed: animationSpeed ?? this.animationSpeed,
      boardSize: boardSize ?? this.boardSize,
      exactFinishRequired: exactFinishRequired ?? this.exactFinishRequired,
      showCellNumbers: showCellNumbers ?? this.showCellNumbers,
      language: language ?? this.language,
      playerName: playerName ?? this.playerName,
      playerColorValue: playerColorValue ?? this.playerColorValue,
      playerAvatarIndex: playerAvatarIndex ?? this.playerAvatarIndex,
    );
  }
}

class GameConfig {
  final GameMode mode;
  final List<PlayerProfile> players;
  final int boardSize;
  final bool exactFinishRequired;
  final bool enableEvents;
  final bool enableShortcuts;
  final SpecialDensity density;

  const GameConfig({
    required this.mode,
    required this.players,
    required this.boardSize,
    required this.exactFinishRequired,
    this.enableEvents = true,
    this.enableShortcuts = true,
    this.density = SpecialDensity.medium,
  });
}
