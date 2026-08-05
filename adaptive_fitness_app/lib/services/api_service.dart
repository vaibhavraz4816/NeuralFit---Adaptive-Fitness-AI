import 'dart:convert';
import 'package:http/http.dart' as http;

// ── Custom exception ──────────────────────────────────────────────────────────
class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException(this.statusCode, this.message);
  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  // Development:  'http://10.0.2.2:8000/api/v1'  (Android emulator)
  // Physical:      replace with LAN IP, e.g. 'http://192.168.1.X:8000/api/v1'
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  static const Duration _timeout = Duration(seconds: 15);

  // ── 1. Create new user profile ────────────────────────────────────────────
  static Future<int?> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(userData),
      ).timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['id'] as int?;
      }
      _logError('createUser', response);
    } catch (e) {
      _logException('createUser', e);
    }
    return null;
  }

  // ── 2. Sync morning readiness & receive AI plan ───────────────────────────
  static Future<Map<String, dynamic>?> syncReadiness({
    required int    userId,
    required int    dayNumber,
    required double sleepHours,
    required int    restingHr,
    required int    fatigueLevel,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/sync-readiness/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id':       userId,
          'day_number':    dayNumber,
          'sleep_hours':   sleepHours,
          'resting_hr':    restingHr,
          'fatigue_level': fatigueLevel,
        }),
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      _logError('syncReadiness', response);
    } catch (e) {
      _logException('syncReadiness', e);
    }
    return null;
  }

  // ── 3. Log post-workout feedback (returns next_day from server) ───────────
  static Future<Map<String, dynamic>?> logWorkout({
    required int    userId,
    required int    dayNumber,
    required double aiTargetIntensity,
    required double aiVolumeMultiplier,
    required double aiRestDuration,
    required int    userFeedbackRpe,
    List<String>    completedExercises = const [],
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/log-workout/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id':              userId,
          'day_number':           dayNumber,
          'ai_target_intensity':  aiTargetIntensity,
          'ai_volume_multiplier': aiVolumeMultiplier,
          'ai_rest_duration':     aiRestDuration,
          'user_feedback_rpe':    userFeedbackRpe,
          'completed_exercises':  completedExercises,
        }),
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      _logError('logWorkout', response);
    } catch (e) {
      _logException('logWorkout', e);
    }
    return null;
  }

  // ── Private helpers ───────────────────────────────────────────────────────
  static void _logError(String method, http.Response r) {
    // ignore: avoid_print
    print('[ApiService.$method] HTTP ${r.statusCode}: ${r.body}');
  }

  static void _logException(String method, Object e) {
    // ignore: avoid_print
    print('[ApiService.$method] Exception: $e');
  }
}
