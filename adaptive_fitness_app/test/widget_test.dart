// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Replace 'adaptive_fitness_app' with your actual package name
import 'package:adaptive_fitness_app/main.dart';
import 'package:adaptive_fitness_app/providers/app_state.dart';

void main() {
  testWidgets('NeuralFit App boots safely without crashing (Smoke Test)', (WidgetTester tester) async {
    
    // 1. Mock SharedPreferences so the app doesn't crash trying to read device memory
    SharedPreferences.setMockInitialValues({});

    // 2. Render the application into the test environment
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const NeuralFitApp(),
      ),
    );

    // 3. Verify the loading indicator shows up first
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // 4. Fast-forward time by 2 seconds to let the _checkUser() function finish.
    // We use pump(Duration) instead of pumpAndSettle() so we don't get trapped 
    // waiting for your infinite pulse animations to stop.
    await tester.pump(const Duration(seconds: 2));

    // 5. Verify the app successfully routed to the Onboarding screen
    expect(find.text('NeuralFit'), findsWidgets);
  });
}