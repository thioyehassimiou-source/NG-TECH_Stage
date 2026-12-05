import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/audio_service.dart';
import '../services/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cream_backdrop.dart';
import '../widgets/game_button.dart';
import '../widgets/player_avatar.dart';

class VictoryScreen extends StatefulWidget {
  final List<PlayerState> standings;
  final SettingsController settingsController;
  final VoidCallback onPlayAgain;

  const VictoryScreen({
    super.key,
    required this.standings,
    required this.settingsController,
    required this.onPlayAgain,
  });

  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settingsController.strings;
    final winner = widget.standings.first;

    return Scaffold(
      body: CreamBackdrop(
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confettiCtrl,
                  builder: (_, __) => CustomPaint(
                    painter: _ConfettiPainter(_confettiCtrl.value),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                children: [
                  Center(
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: AppColors.goldBright,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.diceBorder,
                          width: 3,
                        ),
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.primaryNavy,
                        size: 44,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.victoryTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.primaryNavy,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.winsTheGame(winner.profile.name),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textBody,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    s.podium,
                    style: const TextStyle(
                      color: AppColors.primaryNavy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(widget.standings.length, (rank) {
                    final p = widget.standings[rank];
                    final medal = rank == 0
                        ? '🥇'
                        : rank == 1
                            ? '🥈'
                            : rank == 2
                                ? '🥉'
                                : '#${rank + 1}';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: rank == 0
                            ? const Color(0xFFFFFBEB)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: rank == 0
                            ? Border.all(color: AppColors.gold, width: 1.8)
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 34,
                            child: Text(
                              medal,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          const SizedBox(width: 8),
                          PlayerAvatar(
                            color: p.profile.color,
                            avatarIndex: p.profile.avatarIndex,
                            isBot: p.profile.isBot,
                            size: 38,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              p.profile.name,
                              style: const TextStyle(
                                color: AppColors.primaryNavy,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              s.caseLabel(p.position),
                              style: const TextStyle(
                                color: AppColors.primaryNavy,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  Text(
                    s.statsTitle,
                    style: const TextStyle(
                      color: AppColors.primaryNavy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(flex: 2, child: SizedBox()),
                            _StatHeader(s.rolls),
                            _StatHeader(s.bonuses),
                            _StatHeader(s.maluses),
                            _StatHeader(s.backSteps),
                          ],
                        ),
                        const Divider(color: AppColors.borderLight),
                        ...widget.standings.map(
                          (p) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    p.profile.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.primaryNavy,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                _StatCell('${p.rollsCount}'),
                                _StatCell('${p.bonusCount}'),
                                _StatCell('${p.malusCount}'),
                                _StatCell('${p.stepsBackward}'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  GamePrimaryButton(
                    label: s.playAgain,
                    icon: Icons.replay_rounded,
                    variant: GameButtonVariant.gold,
                    height: 54,
                    onPressed: () {
                      AudioService().playSfx(SfxType.click);
                      Navigator.pop(context);
                      widget.onPlayAgain();
                    },
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        AudioService().playSfx(SfxType.click);
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryNavy,
                        side: const BorderSide(color: AppColors.borderLight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        s.backHome,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatHeader extends StatelessWidget {
  final String text;
  const _StatHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String text;
  const _StatCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.primaryNavy,
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  _ConfettiPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(42);
    const colors = [
      AppColors.gold,
      AppColors.primaryNavy,
      Color(0xFFE91E63),
      Color(0xFF1B8A5A),
      AppColors.diceYellow,
    ];
    for (int i = 0; i < 36; i++) {
      final startX = rng.nextDouble() * size.width;
      final speed = 0.6 + rng.nextDouble() * 0.8;
      final y = ((rng.nextDouble() + progress * speed) % 1.0) * size.height;
      final x = startX + sin(progress * 2 * pi + i) * 16;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 0.75);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: 8, height: 5),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
