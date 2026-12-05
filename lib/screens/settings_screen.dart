import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/audio_service.dart';
import '../services/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cream_backdrop.dart';
import '../widgets/game_button.dart';
import '../widgets/odyssey_logo.dart';
import 'profile_screen.dart';
import 'rules_screen.dart';

class SettingsScreen extends StatelessWidget {
  final SettingsController settingsController;
  const SettingsScreen({super.key, required this.settingsController});

  @override
  Widget build(BuildContext context) {
    final audio = AudioService();

    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        final cfg = settingsController.settings;
        final s = settingsController.strings;

        return Scaffold(
          appBar: AppBar(title: Text(s.settings)),
          body: CreamBackdrop(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _SectionHeader(s.audioSection),
                _SettingsCard(
                  children: [
                    _SwitchRow(
                      icon: Icons.music_note_rounded,
                      label: s.bgMusic,
                      value: cfg.musicEnabled,
                      onChanged: (v) {
                        audio.playSfx(SfxType.click);
                        settingsController.update(cfg.copyWith(musicEnabled: v));
                      },
                    ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    _SwitchRow(
                      icon: Icons.volume_up_rounded,
                      label: s.sfx,
                      value: cfg.sfxEnabled,
                      onChanged: (v) {
                        settingsController.update(cfg.copyWith(sfxEnabled: v));
                        if (v) audio.playSfx(SfxType.click);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionHeader(s.gameBoardSection),
                _SettingsCard(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.speed_rounded,
                                color: AppColors.primaryNavy,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                s.animSpeed,
                                style: const TextStyle(
                                  color: AppColors.primaryNavy,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _SegmentedChoice<AnimationSpeed>(
                            selected: cfg.animationSpeed,
                            items: [
                              (AnimationSpeed.slow, s.slow),
                              (AnimationSpeed.normal, s.normal),
                              (AnimationSpeed.fast, s.fast),
                            ],
                            onSelected: (val) {
                              audio.playSfx(SfxType.click);
                              settingsController.update(
                                cfg.copyWith(animationSpeed: val),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.format_list_numbered_rounded,
                                color: AppColors.primaryNavy,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                s.boardSize,
                                style: const TextStyle(
                                  color: AppColors.primaryNavy,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _SegmentedChoice<int>(
                            selected: cfg.boardSize,
                            items: [
                              (30, s.casesCount(30)),
                              (42, s.casesCount(42)),
                              (60, s.casesCount(60)),
                            ],
                            onSelected: (val) {
                              audio.playSfx(SfxType.click);
                              settingsController.update(
                                cfg.copyWith(boardSize: val),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    _SwitchRow(
                      icon: Icons.flag_rounded,
                      label: s.exactFinish,
                      value: cfg.exactFinishRequired,
                      onChanged: (v) {
                        audio.playSfx(SfxType.click);
                        settingsController.update(
                          cfg.copyWith(exactFinishRequired: v),
                        );
                      },
                    ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    _SwitchRow(
                      icon: Icons.grid_on_rounded,
                      label: s.showNumbers,
                      value: cfg.showCellNumbers,
                      onChanged: (v) {
                        audio.playSfx(SfxType.click);
                        settingsController.update(
                          cfg.copyWith(showCellNumbers: v),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionHeader(s.profileAccountSection),
                _SettingsCard(
                  children: [
                    _NavRow(
                      icon: Icons.person_rounded,
                      label: s.playerProfile,
                      trailingText: cfg.playerName,
                      onTap: () {
                        audio.playSfx(SfxType.click);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProfileScreen(
                              settingsController: settingsController,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    _NavRow(
                      icon: Icons.language_rounded,
                      label: s.language,
                      trailingText: cfg.language == 'fr' ? 'Français' : 'English',
                      onTap: () {
                        audio.playSfx(SfxType.click);
                        final nextLang = cfg.language == 'fr' ? 'en' : 'fr';
                        settingsController.update(
                          cfg.copyWith(language: nextLang),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionHeader(s.supportSection),
                _SettingsCard(
                  children: [
                    _NavRow(
                      icon: Icons.menu_book_rounded,
                      label: s.gameRules,
                      onTap: () {
                        audio.playSfx(SfxType.click);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RulesScreen(
                              settingsController: settingsController,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    _NavRow(
                      icon: Icons.info_outline_rounded,
                      label: s.about,
                      onTap: () => _showInfoDialog(context, s.about, s.aboutDesc),
                    ),
                    const Divider(height: 1, color: AppColors.borderLight),
                    _NavRow(
                      icon: Icons.stars_rounded,
                      label: s.credits,
                      onTap: () =>
                          _showInfoDialog(context, s.credits, s.creditsDesc),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    s.versionLabel,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    final s = settingsController.strings;
    final isCredits = title == s.credits;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFDF7), Colors.white],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.45),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCredits)
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFE57F), AppColors.diceYellow],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.diceBorder, width: 2),
                  ),
                  child: const Icon(
                    Icons.stars_rounded,
                    color: AppColors.primaryNavy,
                    size: 32,
                  ),
                )
              else
                const OdysseyLogo(size: 58),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primaryNavy,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                content,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textBody,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.creamBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      s.creatorRole.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.creatorName,
                      style: const TextStyle(
                        color: AppColors.primaryNavy,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GamePrimaryButton(
                label: 'OK',
                variant: GameButtonVariant.gold,
                height: 48,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primaryNavy,
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Column(children: children),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryNavy, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.primaryNavy,
                fontSize: 15.5,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.primaryNavy,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailingText;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.label,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryNavy, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.primaryNavy,
                  fontSize: 15.5,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentedChoice<T> extends StatelessWidget {
  final T selected;
  final List<(T, String)> items;
  final ValueChanged<T> onSelected;

  const _SegmentedChoice({
    required this.selected,
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.$1 == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  item.$2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.primaryNavy
                        : AppColors.textMuted,
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
