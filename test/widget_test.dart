import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bus_beep/main.dart';
import 'package:bus_beep/services/storage_service.dart';
import 'package:bus_beep/services/simulation_engine.dart';
import 'package:bus_beep/providers/app_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App renders splash screen cleanly without errors', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.init();
    final simulation = SimulationEngine()..initialize();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AppState(storage: storage, simulation: simulation),
          ),
        ],
        child: const VadodaraBusBuddyApp(),
      ),
    );

    expect(find.text('Vadodara Bus Buddy'), findsOneWidget);

    // Pump forward past splash duration
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 500));

    // Clean up simulation timers
    simulation.dispose();
  });
}
