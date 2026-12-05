import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import 'audio_service.dart';

class SettingsController extends ChangeNotifier {
  GameSettings _settings = const GameSettings();
  final AudioService _audio = AudioService();

  GameSettings get settings => _settings;
  AppStrings get strings => AppStrings(_settings.language);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final speedIndex = prefs.getInt('animationSpeed') ?? 1;
      _settings = GameSettings(
        musicEnabled: prefs.getBool('musicEnabled') ?? true,
        sfxEnabled: prefs.getBool('sfxEnabled') ?? true,
        animationSpeed: AnimationSpeed.values[speedIndex.clamp(0, 2)],
        boardSize: prefs.getInt('boardSize') ?? 42,
        exactFinishRequired: prefs.getBool('exactFinishRequired') ?? true,
        showCellNumbers: prefs.getBool('showCellNumbers') ?? false,
        language: prefs.getString('language') ?? 'fr',
        playerName: prefs.getString('playerName') ?? 'Joueur 1',
        playerColorValue: prefs.getInt('playerColorValue') ?? 0xFF051B5E,
        playerAvatarIndex: prefs.getInt('playerAvatarIndex') ?? 0,
      );
      _audio.updateSettings(
        musicEnabled: _settings.musicEnabled,
        sfxEnabled: _settings.sfxEnabled,
      );
      notifyListeners();
    } catch (_) {
      // Fallback to defaults if SharedPreferences unavailable
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('musicEnabled', _settings.musicEnabled);
      await prefs.setBool('sfxEnabled', _settings.sfxEnabled);
      await prefs.setInt('animationSpeed', _settings.animationSpeed.index);
      await prefs.setInt('boardSize', _settings.boardSize);
      await prefs.setBool('exactFinishRequired', _settings.exactFinishRequired);
      await prefs.setBool('showCellNumbers', _settings.showCellNumbers);
      await prefs.setString('language', _settings.language);
      await prefs.setString('playerName', _settings.playerName);
      await prefs.setInt('playerColorValue', _settings.playerColorValue);
      await prefs.setInt('playerAvatarIndex', _settings.playerAvatarIndex);
    } catch (_) {}
  }

  void update(GameSettings next) {
    _settings = next;
    _audio.updateSettings(
      musicEnabled: _settings.musicEnabled,
      sfxEnabled: _settings.sfxEnabled,
    );
    notifyListeners();
    _save();
  }
}
