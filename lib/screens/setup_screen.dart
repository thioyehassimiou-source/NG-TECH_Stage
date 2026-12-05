import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/audio_service.dart';
import '../services/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cream_backdrop.dart';
import '../widgets/game_button.dart';
import '../widgets/player_avatar.dart';
import 'game_screen.dart';

class SetupScreen extends StatefulWidget {
  final SettingsController settingsController;
  const SetupScreen({super.key, required this.settingsController});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  GameMode _mode = GameMode.vsVirtual;
  int _playerCount = 2;
  late List<bool> _isBotList;
  late List<String> _names;
  late List<Color> _colors;
  late int _boardSize;
  late bool _exactFinish;
  bool _enableEvents = true;
  bool _enableShortcuts = true;
  SpecialDensity _density = SpecialDensity.medium;

  @override
  void initState() {
    super.initState();
    final cfg = widget.settingsController.settings;
    final s = widget.settingsController.strings;
    _boardSize = cfg.boardSize;
    _exactFinish = cfg.exactFinishRequired;
    _isBotList = [false, true, true, true];
    _names = [
      cfg.playerName,
      s.playerDefault(2),
      s.playerDefault(3),
      s.playerDefault(4),
    ];
    _colors = [
      Color(cfg.playerColorValue),
      AppColors.playerPalette[1 % AppColors.playerPalette.length],
      AppColors.playerPalette[2 % AppColors.playerPalette.length],
      AppColors.playerPalette[3 % AppColors.playerPalette.length],
    ];
  }

  void _applyPreset(GameMode mode, int count, List<bool> bots) {
    AudioService().playSfx(SfxType.click);
    setState(() {
      _mode = mode;
      _playerCount = count;
      _isBotList = List<bool>.from(bots);
    });
  }

  void _onModeChanged(GameMode mode) {
    AudioService().playSfx(SfxType.click);
    setState(() {
      _mode = mode;
      if (mode == GameMode.vsVirtual) {
        _isBotList = [false, true, true, true];
      } else if (mode == GameMode.passAndPlay) {
        _isBotList = [false, false, false, false];
      }
    });
  }

  Future<void> _editPlayerName(int index) async {
    final ctrl = TextEditingController(text: _names[index]);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.settingsController.strings.playerName),
        content: TextField(
          controller: ctrl,
          maxLength: 16,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => _names[index] = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settingsController.strings;
    final cfg = widget.settingsController.settings;

    return Scaffold(
      appBar: AppBar(title: Text(s.appTitle)),
      body: CreamBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                  children: [
                    Text(
                      s.setupTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primaryNavy,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // One-tap quick presets (never clipped)
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _QuickPresetChip(
                          label: '🤖 ${s.preset1v1Bot}',
                          selected: _mode == GameMode.vsVirtual && _playerCount == 2,
                          onTap: () => _applyPreset(
                            GameMode.vsVirtual,
                            2,
                            [false, true, true, true],
                          ),
                        ),
                        _QuickPresetChip(
                          label: '🤖 ${s.preset1v3Bots}',
                          selected: _mode == GameMode.vsVirtual && _playerCount == 4,
                          onTap: () => _applyPreset(
                            GameMode.vsVirtual,
                            4,
                            [false, true, true, true],
                          ),
                        ),
                        _QuickPresetChip(
                          label: '👥 ${s.preset2Humans}',
                          selected: _mode == GameMode.passAndPlay && _playerCount == 2,
                          onTap: () => _applyPreset(
                            GameMode.passAndPlay,
                            2,
                            [false, false, false, false],
                          ),
                        ),
                        _QuickPresetChip(
                          label: '👥 ${s.preset4Humans}',
                          selected: _mode == GameMode.passAndPlay && _playerCount == 4,
                          onTap: () => _applyPreset(
                            GameMode.passAndPlay,
                            4,
                            [false, false, false, false],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _ModeTabs(
                      selected: _mode,
                      labels: (s.modeVsVirtual, s.modePassPlay, s.modeCustom),
                      onChanged: _onModeChanged,
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            s.participantsCount,
                            style: const TextStyle(
                              color: AppColors.textBody,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _CircleStepButton(
                                icon: Icons.remove,
                                enabled: _playerCount > 2,
                                onTap: () {
                                  AudioService().playSfx(SfxType.click);
                                  setState(() => _playerCount--);
                                },
                              ),
                              SizedBox(
                                width: 68,
                                child: Text(
                                  '$_playerCount',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.primaryNavy,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              _CircleStepButton(
                                icon: Icons.add,
                                enabled: _playerCount < 4,
                                onTap: () {
                                  AudioService().playSfx(SfxType.click);
                                  setState(() => _playerCount++);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (int i = 0; i < _playerCount; i++) ...[
                      _PlayerRowCard(
                        name: _isBotList[i]
                            ? '${_names[i]} ${s.autoSuffix}'
                            : _names[i],
                        color: _colors[i],
                        avatarIndex: i == 0 ? cfg.playerAvatarIndex : i,
                        isBot: _isBotList[i],
                        canToggleBot: _mode == GameMode.custom && i > 0,
                        onToggleBot: () {
                          AudioService().playSfx(SfxType.click);
                          setState(() => _isBotList[i] = !_isBotList[i]);
                        },
                        onEditName: () => _editPlayerName(i),
                        onSelectColor: (c) {
                          AudioService().playSfx(SfxType.click);
                          setState(() => _colors[i] = c);
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_mode == GameMode.custom) ...[
                      Text(
                        s.tapToToggleBot,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _CustomRulesPanel(
                        strings: s,
                        boardSize: _boardSize,
                        exactFinish: _exactFinish,
                        enableEvents: _enableEvents,
                        enableShortcuts: _enableShortcuts,
                        density: _density,
                        onBoardSize: (v) => setState(() => _boardSize = v),
                        onExactFinish: (v) => setState(() => _exactFinish = v),
                        onEvents: (v) => setState(() => _enableEvents = v),
                        onShortcuts: (v) => setState(() => _enableShortcuts = v),
                        onDensity: (v) => setState(() => _density = v),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: GamePrimaryButton(
                  label: s.startGame,
                  icon: Icons.sports_esports_rounded,
                  variant: GameButtonVariant.gold,
                  onPressed: () {
                    AudioService().playSfx(SfxType.click);
                    final players = List<PlayerProfile>.generate(
                      _playerCount,
                      (i) => PlayerProfile(
                        id: 'p$i',
                        name: _names[i],
                        colorValue: _colors[i].toARGB32(),
                        avatarIndex: i == 0 ? cfg.playerAvatarIndex : i,
                        isBot: _isBotList[i],
                      ),
                    );
                    final gameConfig = GameConfig(
                      mode: _mode,
                      players: players,
                      boardSize: _mode == GameMode.custom
                          ? _boardSize
                          : cfg.boardSize,
                      exactFinishRequired: _mode == GameMode.custom
                          ? _exactFinish
                          : cfg.exactFinishRequired,
                      enableEvents: _enableEvents,
                      enableShortcuts: _enableShortcuts,
                      density: _density,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          config: gameConfig,
                          settingsController: widget.settingsController,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTabs extends StatelessWidget {
  final GameMode selected;
  final (String, String, String) labels;
  final ValueChanged<GameMode> onChanged;

  const _ModeTabs({
    required this.selected,
    required this.labels,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final entries = [
      (GameMode.vsVirtual, Icons.person_rounded, labels.$1),
      (GameMode.passAndPlay, Icons.group_rounded, labels.$2),
      (GameMode.custom, Icons.tune_rounded, labels.$3),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EFE7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: entries.map((e) {
          final isSel = e.$1 == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(e.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  color: isSel ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: isSel
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      e.$2,
                      size: 16,
                      color: isSel ? AppColors.primaryNavy : AppColors.textBody,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        e.$3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isSel
                              ? AppColors.primaryNavy
                              : AppColors.textBody,
                          fontSize: 12.5,
                          fontWeight:
                              isSel ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CircleStepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _CircleStepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFF4A473E) : const Color(0xFFE5E7EB),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: enabled ? Colors.white : AppColors.textMuted,
          size: 22,
        ),
      ),
    );
  }
}

class _QuickPresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _QuickPresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.diceYellow : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.diceBorder : const Color(0xFFE5E7EB),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PlayerRowCard extends StatelessWidget {
  final String name;
  final Color color;
  final int avatarIndex;
  final bool isBot;
  final bool canToggleBot;
  final VoidCallback onToggleBot;
  final VoidCallback onEditName;
  final ValueChanged<Color> onSelectColor;

  const _PlayerRowCard({
    required this.name,
    required this.color,
    required this.avatarIndex,
    required this.isBot,
    required this.canToggleBot,
    required this.onToggleBot,
    required this.onEditName,
    required this.onSelectColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: canToggleBot ? onToggleBot : null,
                child: PlayerAvatar(
                  color: color,
                  avatarIndex: avatarIndex,
                  isBot: isBot,
                  size: 44,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: onEditName,
                  child: Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.primaryNavy,
                      fontSize: 16.5,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.textMuted,
                  size: 19,
                ),
                onPressed: onEditName,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: AppColors.playerPalette.map((c) {
              final isSelected = c.toARGB32() == color.toARGB32();
              return GestureDetector(
                onTap: () => onSelectColor(c),
                child: Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryNavy
                          : Colors.transparent,
                      width: 2.2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 14,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _CustomRulesPanel extends StatelessWidget {
  final dynamic strings;
  final int boardSize;
  final bool exactFinish;
  final bool enableEvents;
  final bool enableShortcuts;
  final SpecialDensity density;
  final ValueChanged<int> onBoardSize;
  final ValueChanged<bool> onExactFinish;
  final ValueChanged<bool> onEvents;
  final ValueChanged<bool> onShortcuts;
  final ValueChanged<SpecialDensity> onDensity;

  const _CustomRulesPanel({
    required this.strings,
    required this.boardSize,
    required this.exactFinish,
    required this.enableEvents,
    required this.enableShortcuts,
    required this.density,
    required this.onBoardSize,
    required this.onExactFinish,
    required this.onEvents,
    required this.onShortcuts,
    required this.onDensity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.customOptions as String,
            style: const TextStyle(
              color: AppColors.primaryNavy,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [30, 42, 60].map((sz) {
              final sel = sz == boardSize;
              return ChoiceChip(
                label: Text(strings.casesCount(sz) as String),
                selected: sel,
                selectedColor: AppColors.primaryNavy,
                labelStyle: TextStyle(
                  color: sel ? Colors.white : AppColors.primaryNavy,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => onBoardSize(sz),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              strings.exactFinish as String,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            value: exactFinish,
            activeTrackColor: AppColors.primaryNavy,
            onChanged: onExactFinish,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              strings.enableEvents as String,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            value: enableEvents,
            activeTrackColor: AppColors.primaryNavy,
            onChanged: onEvents,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              strings.enableShortcuts as String,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            value: enableShortcuts,
            activeTrackColor: AppColors.primaryNavy,
            onChanged: onShortcuts,
          ),
          const SizedBox(height: 6),
          Text(
            strings.specialDensity as String,
            style: const TextStyle(
              color: AppColors.textBody,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              (SpecialDensity.low, strings.low as String),
              (SpecialDensity.medium, strings.medium as String),
              (SpecialDensity.high, strings.high as String),
            ].map((e) {
              final sel = e.$1 == density;
              return ChoiceChip(
                label: Text(e.$2),
                selected: sel,
                selectedColor: AppColors.primaryNavy,
                labelStyle: TextStyle(
                  color: sel ? Colors.white : AppColors.primaryNavy,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => onDensity(e.$1),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
