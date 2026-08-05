// test/exercise_library_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Replace 'adaptive_fitness_app' with your actual package name
import 'package:adaptive_fitness_app/screens/exercise_library_screen.dart';

void main() {
  testWidgets('Exercise Library renders search bar and exercise cards', (WidgetTester tester) async {
    
    // 1. Render just the Exercise Library screen inside a dummy MaterialApp
    await tester.pumpWidget(
      const MaterialApp(
        home: ExerciseLibraryScreen(),
      ),
    );

    // 2. Verify the main header text rendered
    expect(find.text('Exercise Library'), findsOneWidget);

    // 3. Verify the Search Bar exists
    expect(find.byType(TextField), findsOneWidget);

    // 4. Verify that the filter chips (like 'Chest', 'Legs') rendered
    expect(find.text('Chest'), findsWidgets);
    expect(find.text('Full Body'), findsOneWidget);

    // 5. Verify that at least one exercise card loaded from your kExercises list
    expect(find.text('Bodyweight Squats'), findsOneWidget);
  });
}