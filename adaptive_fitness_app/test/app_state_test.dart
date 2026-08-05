// test/app_state_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_fitness_app/providers/app_state.dart';

void main() {
  group('AppState Core Logic Tests', () {
    late AppState appState;

    setUp(() {
      // Initialize a fresh state before every test
      appState = AppState();
    });

    test('Initial state values should be default', () {
      expect(appState.userId, null);
      expect(appState.currentDay, 1);
      expect(appState.isLoading, false);
      expect(appState.currentExercises, isEmpty);
    });

    test('Readiness Label correctly maps numerical ranges', () {
      // Test Peak
      appState.currentReadiness = 0.85;
      expect(appState.readinessLabel, 'Peak');

      // Test Moderate
      appState.currentReadiness = 0.50;
      expect(appState.readinessLabel, 'Moderate');

      // Test Recovery
      appState.currentReadiness = 0.10;
      expect(appState.readinessLabel, 'Recovery');
    });

    test('clearWorkout resets all daily tracking fields', () {
      // Simulate a loaded workout
      appState.currentTargetIntensity = 7.5;
      appState.currentExercises = [{'name': 'Pushups'}];
      appState.currentReadiness = 0.8;

      // Execute clear
      appState.clearWorkout();

      // Verify reset
      expect(appState.currentTargetIntensity, null);
      expect(appState.currentExercises, isEmpty);
      expect(appState.currentReadiness, 0.0);
    });
  });
}