import 'dart:math';
import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../models/game_models.dart';
import '../services/audio_service.dart';
import '../services/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_dice.dart';
import '../widgets/cream_backdrop.dart';
import '../widgets/game_button.dart';
import '../widgets/player_avatar.dart';
import '../widgets/spiral_board.dart';
import 'rules_screen.dart';
import 'victory_screen.dart';

class GameScreen extends StatefulWidget {
  final GameConfig config;
  final SettingsController settingsController;

  const GameScreen({
    super.key,
    required this.config,
    required this.settingsController,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameEngine _engine;
  late AnimationController _diceCtrl;
  final AudioService _audio = AudioService();
  final Random _rng = Random();

  int _diceValue = 1;
  bool _isAnimating = false;
  late String _statusMessage;
  final List<String> _history = [];
  String? _activeReaction;

  void _sendReaction(String emoji) {
    _audio.playSfx(SfxType.click);
    setState(() => _activeReaction = '${_engine.currentPlayer.profile.name} $emoji');
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _activeReaction = null);
    });
  }

  @override
  void initState() {
    super.initState();
    _diceCtrl = AnimationController(
      vsync: this,
      duration: widget.settingsController.settings.animationSpeed.diceDuration,
    );
    _initGame();
  }

  void _initGame() {
    _engine = GameEngine(config: widget.config);
    final s = widget.settingsController.strings;
    _diceValue = 1;
    _isAnimating = false;
    _statusMessage = s.gameStarts(_engine.currentPlayer.profile.name);
    _history
      ..clear()
      ..add(_statusMessage);
    _maybeTriggerBotTurn();
  }

  void _toggleAudio() {
    final cur = widget.settingsController.settings;
    final anyOn = cur.sfxEnabled || cur.musicEnabled;
    widget.settingsController.update(
      cur.copyWith(sfxEnabled: !anyOn, musicEnabled: !anyOn),
    );
    setState(() {});
  }

  void _showHistorySheet() {
    final s = widget.settingsController.strings;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.history_rounded, color: AppColors.primaryNavy),
                  const SizedBox(width: 8),
                  Text(
                    s.actionHistory,
                    style: const TextStyle(
                      color: AppColors.primaryNavy,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: _history.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: Text(s.noActionsYet)),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: _history.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 12, color: Color(0xFFEEEEEE)),
                        itemBuilder: (_, i) => Text(
                          _history[i],
                          style: TextStyle(
                            color: i == 0
                                ? AppColors.primaryNavy
                                : AppColors.textBody,
                            fontSize: 13.5,
                            fontWeight:
                                i == 0 ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _diceCtrl.dispose();
    super.dispose();
  }

  void _maybeTriggerBotTurn() {
    if (!mounted || _engine.isFinished || _isAnimating) return;
    final bot = _engine.currentPlayer;
    if (bot.profile.isBot) {
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted && !_isAnimating && !_engine.isFinished) {
          // Smart bot: arm shield if a malus is in dice range (1..6)
          if (bot.hasShieldPower && !bot.hasShield) {
            final malusAhead = _engine.cells.any((c) =>
                c.type == SpecialCellType.malus &&
                c.index > bot.position &&
                c.index <= bot.position + 6);
            if (malusAhead && _rng.nextBool()) {
              _engine.activateShieldPower();
              setState(() {
                _statusMessage =
                    '${bot.profile.name} : ${widget.settingsController.strings.powerShieldUsed}';
              });
            }
          }
          _handleRoll();
        }
      });
    }
  }

  Future<void> _handleRoll() async {
    if (_isAnimating || _engine.isFinished) return;
    final s = widget.settingsController.strings;
    final speed = widget.settingsController.settings.animationSpeed;

    setState(() {
      _isAnimating = true;
      _statusMessage = s.rolling;
    });

    _audio.playSfx(SfxType.diceRoll);
    _diceCtrl.duration = speed.diceDuration;
    _diceCtrl.forward(from: 0);

    // Cycle random dice faces during roll
    final rollSteps = 6;
    final tick = Duration(
      milliseconds: (speed.diceDuration.inMilliseconds / rollSteps).round(),
    );
    for (int i = 0; i < rollSteps; i++) {
      await Future.delayed(tick);
      if (!mounted) return;
      setState(() => _diceValue = _rng.nextInt(6) + 1);
    }

    final finalRoll = _engine.rollDice();
    setState(() {
      _diceValue = finalRoll;
      _statusMessage = s.moving;
    });

    // Save position before engine mutates it so we can animate step by step
    final movingPlayer = _engine.currentPlayer;
    final originalPos = movingPlayer.position;
    final outcome = _engine.resolveTurn(finalRoll, s);
    final finalPosAfterTurn = movingPlayer.position;

    // Restore temporarily for step-by-step animation
    movingPlayer.position = originalPos;

    for (final stepPos in outcome.stepPath) {
      await Future.delayed(speed.stepDuration);
      if (!mounted) return;
      _audio.playSfx(SfxType.step);
      setState(() => movingPlayer.position = stepPos);
    }

    if (outcome.secondaryPath != null && outcome.secondaryPath!.isNotEmpty) {
      setState(() => _statusMessage = outcome.message);
      await Future.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;

      if (outcome.triggeredType == SpecialCellType.bonus) {
        _audio.playSfx(SfxType.bonus);
      } else if (outcome.triggeredType == SpecialCellType.malus) {
        _audio.playSfx(SfxType.malus);
      } else {
        _audio.playSfx(SfxType.event);
      }

      for (final secPos in outcome.secondaryPath!) {
        await Future.delayed(speed.stepDuration);
        if (!mounted) return;
        _audio.playSfx(SfxType.step);
        setState(() => movingPlayer.position = secPos);
      }
    } else if (outcome.triggeredType != null) {
      _audio.playSfx(SfxType.event);
    }

    movingPlayer.position = finalPosAfterTurn;

    if (!mounted) return;
    setState(() {
      _statusMessage = outcome.message;
      _history.insert(0, '${movingPlayer.profile.name} (🎲 $finalRoll) : ${outcome.message}');
      if (_history.length > 40) _history.removeLast();
      _isAnimating = false;
    });

    if (outcome.didWin) {
      _audio.playSfx(SfxType.victory);
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VictoryScreen(
            standings: _engine.standings,
            settingsController: widget.settingsController,
            onPlayAgain: () {
              setState(_initGame);
            },
          ),
        ),
      );
    } else {
      _maybeTriggerBotTurn();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settingsController.strings;
    final showNumbers = widget.settingsController.settings.showCellNumbers;
    final active = _engine.currentPlayer;

    final soundOn = widget.settingsController.settings.sfxEnabled ||
        widget.settingsController.settings.musicEnabled;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.gameTitle),
        actions: [
          IconButton(
            icon: Icon(
              soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            ),
            onPressed: _toggleAudio,
          ),
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () {
              _audio.playSfx(SfxType.click);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RulesScreen(
                    settingsController: widget.settingsController,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isAnimating
                ? null
                : () {
                    _audio.playSfx(SfxType.click);
                    setState(_initGame);
                  },
          ),
        ],
      ),
      body: CreamBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              // Current turn card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: active.profile.color.withValues(alpha: 0.35),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: active.profile.color.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      PlayerAvatar(
                        color: active.profile.color,
                        avatarIndex: active.profile.avatarIndex,
                        isBot: active.profile.isBot,
                        size: 42,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.currentTurn,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    active.profile.name.toUpperCase(),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.primaryNavy,
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                if (active.hasShield) ...[
                                  const SizedBox(width: 6),
                                  const Text('🛡️', style: TextStyle(fontSize: 15)),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          s.caseLabel(active.position),
                          style: const TextStyle(
                            color: AppColors.primaryNavy,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Compact all-players progress strip
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_engine.players.length, (i) {
                      final p = _engine.players[i];
                      final isCur = i == _engine.currentPlayerIndex;
                      return Container(
                        margin: EdgeInsets.only(
                          right: i < _engine.players.length - 1 ? 8 : 0,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isCur ? AppColors.primaryNavy : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCur
                                ? AppColors.primaryNavy
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: p.profile.color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${p.profile.name}${p.profile.isBot ? ' 🤖' : ''} · ${s.caseShort(p.position)}',
                              style: TextStyle(
                                color: isCur
                                    ? Colors.white
                                    : AppColors.primaryNavy,
                                fontSize: 11.5,
                                fontWeight:
                                    isCur ? FontWeight.w700 : FontWeight.w600,
                              ),
                            ),
                            if (p.hasShield) ...[
                              const SizedBox(width: 4),
                              const Text('🛡️', style: TextStyle(fontSize: 11)),
                            ],
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ),
              // Spiral Board
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SpiralBoard(
                            cells: _engine.cells,
                            players: _engine.players,
                            showCellNumbers: showNumbers,
                            activePlayerIndex: _engine.currentPlayerIndex,
                          ),
                          if (_activeReaction != null)
                            Positioned(
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryNavy,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _activeReaction!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Bottom control panel
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(26),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: _showHistorySheet,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F6FA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _statusMessage,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.primaryNavy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.history_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Tactical Odyssey Powers (1 use each per match)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PowerChip(
                          label: s.powerTurboLabel,
                          available: active.hasTurboPower,
                          armed: _engine.armedTurbo,
                          enabled: !_isAnimating && !active.profile.isBot,
                          onTap: () {
                            _audio.playSfx(SfxType.click);
                            setState(() {
                              _engine.toggleTurbo();
                              if (_engine.armedTurbo) {
                                _statusMessage = s.powerTurboArmed;
                              }
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _PowerChip(
                          label: s.powerShieldLabel,
                          available: active.hasShieldPower && !active.hasShield,
                          armed: active.hasShield,
                          enabled: !_isAnimating && !active.profile.isBot,
                          onTap: () {
                            if (_engine.activateShieldPower()) {
                              _audio.playSfx(SfxType.event);
                              setState(() {
                                _statusMessage = s.powerShieldUsed;
                              });
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        _PowerChip(
                          label: s.powerBrakeLabel,
                          available: active.hasBrakePower,
                          armed: _engine.armedBrake,
                          enabled: !_isAnimating && !active.profile.isBot,
                          onTap: () {
                            _audio.playSfx(SfxType.click);
                            setState(() {
                              _engine.toggleBrake();
                              if (_engine.armedBrake) {
                                _statusMessage = s.powerBrakeArmed;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedDice(
                          value: _diceValue,
                          isRolling: _isAnimating,
                          rollAnimation: _diceCtrl,
                          onTap: (_isAnimating || active.profile.isBot)
                              ? null
                              : _handleRoll,
                        ),
                        const SizedBox(width: 14),
                        Wrap(
                          spacing: 6,
                          children: ['👏', '😂', '😱', '🔥'].map((e) {
                            return GestureDetector(
                              onTap: () => _sendReaction(e),
                              child: Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F6FA),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.borderLight,
                                  ),
                                ),
                                child: Text(e, style: const TextStyle(fontSize: 16)),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GamePrimaryButton(
                      label: _isAnimating ? s.rolling : s.rollDice,
                      icon: Icons.play_arrow_rounded,
                      variant: GameButtonVariant.gold,
                      height: 54,
                      onPressed: (_isAnimating || active.profile.isBot)
                          ? null
                          : _handleRoll,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PowerChip extends StatelessWidget {
  final String label;
  final bool available;
  final bool armed;
  final bool enabled;
  final VoidCallback onTap;

  const _PowerChip({
    required this.label,
    required this.available,
    required this.armed,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final canTap = enabled && available;
    return GestureDetector(
      onTap: canTap ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          gradient: armed
              ? const LinearGradient(
                  colors: [Color(0xFFFFE57F), AppColors.diceYellow],
                )
              : null,
          color: armed
              ? null
              : available
                  ? const Color(0xFFF5F6FA)
                  : const Color(0xFFF3F4F6).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: armed
                ? AppColors.diceBorder
                : available
                    ? AppColors.primaryNavy.withValues(alpha: 0.2)
                    : const Color(0xFFE5E7EB),
            width: armed ? 1.8 : 1.2,
          ),
          boxShadow: armed
              ? [
                  BoxShadow(
                    color: AppColors.diceBorder.withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: armed || available
                ? AppColors.primaryNavy
                : AppColors.textMuted.withValues(alpha: 0.6),
            fontSize: 12.5,
            fontWeight: armed ? FontWeight.w900 : FontWeight.w700,
            decoration:
                (!available && !armed) ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }
}
