import 'package:audioplayers/audioplayers.dart';

enum SfxType { click, diceRoll, step, bonus, malus, event, victory }

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool _musicEnabled = true;
  bool _sfxEnabled = true;
  bool _bgmStarted = false;

  void updateSettings({required bool musicEnabled, required bool sfxEnabled}) {
    _musicEnabled = musicEnabled;
    _sfxEnabled = sfxEnabled;
    if (_musicEnabled) {
      startBgm();
    } else {
      stopBgm();
    }
  }

  Future<void> startBgm() async {
    if (!_musicEnabled || _bgmStarted) return;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.35);
      await _bgmPlayer.play(AssetSource('audio/bgm.wav'));
      _bgmStarted = true;
    } catch (_) {
      // Ignore audio backend errors on unsupported/headless environments
    }
  }

  Future<void> stopBgm() async {
    try {
      await _bgmPlayer.stop();
      _bgmStarted = false;
    } catch (_) {}
  }

  Future<void> playSfx(SfxType type) async {
    if (!_sfxEnabled) return;
    final String file;
    switch (type) {
      case SfxType.click:
        file = 'audio/click.wav';
        break;
      case SfxType.diceRoll:
        file = 'audio/dice_roll.wav';
        break;
      case SfxType.step:
        file = 'audio/step.wav';
        break;
      case SfxType.bonus:
        file = 'audio/bonus.wav';
        break;
      case SfxType.malus:
        file = 'audio/malus.wav';
        break;
      case SfxType.event:
        file = 'audio/event.wav';
        break;
      case SfxType.victory:
        file = 'audio/victory.wav';
        break;
    }
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(file));
    } catch (_) {}
  }

  void dispose() {
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
  }
}
