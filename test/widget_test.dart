import 'package:flutter_test/flutter_test.dart';
import 'package:l_odyssee/main.dart';
import 'package:l_odyssee/services/settings_controller.dart';

void main() {
  testWidgets('Home screen renders L\'Odyssée title and buttons', (tester) async {
    final controller = SettingsController();
    await tester.pumpWidget(LOdysseeApp(settingsController: controller));
    await tester.pump();

    expect(find.text("L'Odyssée"), findsOneWidget);
    expect(find.text('JOUER'), findsOneWidget);
    expect(find.text('RÈGLES'), findsOneWidget);
  });
}
