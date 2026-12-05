import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/settings_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsController = SettingsController();
  await settingsController.load();
  runApp(LOdysseeApp(settingsController: settingsController));
}

class LOdysseeApp extends StatelessWidget {
  final SettingsController settingsController;
  const LOdysseeApp({super.key, required this.settingsController});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "L'Odyssée",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: HomeScreen(settingsController: settingsController),
    );
  }
}
