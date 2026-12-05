import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cream_backdrop.dart';
import '../widgets/player_avatar.dart';

class ProfileScreen extends StatefulWidget {
  final SettingsController settingsController;
  const ProfileScreen({super.key, required this.settingsController});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameCtrl;
  late int _colorValue;
  late int _avatarIndex;

  @override
  void initState() {
    super.initState();
    final cfg = widget.settingsController.settings;
    _nameCtrl = TextEditingController(text: cfg.playerName);
    _colorValue = cfg.playerColorValue;
    _avatarIndex = cfg.playerAvatarIndex;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settingsController.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.editProfile)),
      body: CreamBackdrop(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Center(
              child: PlayerAvatar(
                color: Color(_colorValue),
                avatarIndex: _avatarIndex,
                size: 86,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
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
                    s.playerName,
                    style: const TextStyle(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameCtrl,
                    maxLength: 18,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF6F7FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.chooseColor,
                    style: const TextStyle(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    children: AppColors.playerPalette.map((c) {
                      final selected = c.toARGB32() == _colorValue;
                      return GestureDetector(
                        onTap: () => setState(() => _colorValue = c.toARGB32()),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(color: AppColors.gold, width: 3.5)
                                : null,
                          ),
                          child: selected
                              ? const Icon(Icons.check, color: Colors.white, size: 20)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    s.chooseAvatar,
                    style: const TextStyle(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    children: List.generate(
                      PlayerAvatar.avatarIcons.length,
                      (idx) {
                        final selected = idx == _avatarIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _avatarIndex = idx),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Color(_colorValue)
                                  : const Color(0xFFF3F4F6),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              PlayerAvatar.avatarIcons[idx],
                              color: selected
                                  ? Colors.white
                                  : AppColors.primaryNavy,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  AudioService().playSfx(SfxType.click);
                  final trimmed = _nameCtrl.text.trim();
                  widget.settingsController.update(
                    widget.settingsController.settings.copyWith(
                      playerName: trimmed.isEmpty ? 'Joueur 1' : trimmed,
                      playerColorValue: _colorValue,
                      playerAvatarIndex: _avatarIndex,
                    ),
                  );
                  Navigator.pop(context);
                },
                child: Text(s.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
