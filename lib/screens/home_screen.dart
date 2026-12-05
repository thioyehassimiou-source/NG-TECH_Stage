import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cream_backdrop.dart';
import '../widgets/game_button.dart';
import '../widgets/odyssey_logo.dart';
import 'rules_screen.dart';
import 'settings_screen.dart';
import 'setup_screen.dart';

class HomeScreen extends StatefulWidget {
  final SettingsController settingsController;
  const HomeScreen({super.key, required this.settingsController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  final AudioService _audio = AudioService();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    if (widget.settingsController.settings.musicEnabled) {
      _audio.startBgm();
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settingsController,
      builder: (context, _) {
        final s = widget.settingsController.strings;
        return Scaffold(
          body: CreamBackdrop(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    ScaleTransition(
                      scale: Tween<double>(begin: 0.97, end: 1.03).animate(
                        CurvedAnimation(
                          parent: _pulseCtrl,
                          curve: Curves.easeInOut,
                        ),
                      ),
                      child: const OdysseyLogo(size: 118),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryNavy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: const Text(
                        '✨ JEU DE PLATEAU EN SPIRALE',
                        style: TextStyle(
                          color: AppColors.primaryNavy,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.appTitle,
                      style: const TextStyle(
                        color: AppColors.primaryNavy,
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        s.tagline,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textBody,
                          fontSize: 15.5,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    GamePrimaryButton(
                      label: s.play,
                      icon: Icons.play_arrow_rounded,
                      variant: GameButtonVariant.gold,
                      onPressed: () {
                        _audio.playSfx(SfxType.click);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SetupScreen(
                              settingsController: widget.settingsController,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton.icon(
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
                        icon: const Icon(Icons.menu_book_rounded, size: 20),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryNavy,
                          elevation: 2,
                          shadowColor: Colors.black.withValues(alpha: 0.12),
                          side: const BorderSide(
                            color: AppColors.borderLight,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        label: Text(s.rules),
                      ),
                    ),
                    const Spacer(flex: 2),
                    TextButton.icon(
                      onPressed: () {
                        _audio.playSfx(SfxType.click);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SettingsScreen(
                              settingsController: widget.settingsController,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.settings_outlined,
                        color: AppColors.textBody,
                        size: 20,
                      ),
                      label: Text(
                        s.settings,
                        style: const TextStyle(
                          color: AppColors.textBody,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
