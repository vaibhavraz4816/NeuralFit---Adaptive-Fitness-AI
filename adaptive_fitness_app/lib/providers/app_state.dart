import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  // ── Core state ───────────────────────────────────────────────────────────
  int?   userId;
  String userName    = 'Athlete';
  bool   isLoading   = false;
  int    currentDay  = 1;

  // ── Workout plan ──────────────────────────────────────────────────────────
  double? currentTargetIntensity;
  double? currentVolumeMultiplier;
  double? currentRestDuration;
  String? aiInsightText;
  String? currentWorkoutType;
  List<dynamic> currentExercises = [];

  // ── v3: AI transparency fields ────────────────────────────────────────────
  double  currentReadiness    = 0.0;   // 0–1 physiological readiness
  double  rlContribution      = 1.0;   // 0–1 how much the RL model led the decision
  String  userTrend           = 'stable';  // 'stable' | 'underloaded' | 'overloaded'
  List<String> validatorNotes = [];    // coaching corrections applied

  // ── 1. Boot — restore local session ──────────────────────────────────────
  Future<void> loadLocalUser() async {
    final prefs = await SharedPreferences.getInstance();
    userId     = prefs.getInt('userId');
    currentDay = prefs.getInt('currentDay') ?? 1;
    userName   = prefs.getString('userName') ?? 'Athlete';
    notifyListeners();
  }

  // ── 2. Register a new user ────────────────────────────────────────────────
  Future<bool> registerUser({
    required String name,
    required String gender,
    required String goal,
    required String experienceLevel,
    required double weight,
    required double height,
    required String equipment,
    required String focusArea,
  }) async {
    isLoading = true;
    notifyListeners();

    final newUserId = await ApiService.createUser({
      'name':             name,
      'gender':           gender,
      'goal':             goal,
      'experience_level': experienceLevel,
      'weight':           weight,
      'height':           height,
      'equipment':        equipment,
      'focus_area':       focusArea,
    });

    if (newUserId != null) {
      userId     = newUserId;
      currentDay = 1;
      userName   = name;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId',     userId!);
      await prefs.setInt('currentDay', currentDay);
      await prefs.setString('userName', userName);

      isLoading = false;
      notifyListeners();
      return true;
    }

    isLoading = false;
    notifyListeners();
    return false;
  }

  // ── 3. Fetch today's AI plan ──────────────────────────────────────────────
  Future<void> getDailyWorkout(double sleep, int hr, int fatigue) async {
    if (userId == null) return;
    isLoading = true;
    notifyListeners();

    final response = await ApiService.syncReadiness(
      userId:       userId!,
      dayNumber:    currentDay,
      sleepHours:   sleep,
      restingHr:    hr,
      fatigueLevel: fatigue,
    );

    if (response != null && response['status'] == 'success') {
      currentTargetIntensity  = (response['target_intensity']  as num).toDouble();
      currentVolumeMultiplier = (response['volume_multiplier'] as num).toDouble();
      currentRestDuration     = (response['rest_duration']     as num).toDouble();
      aiInsightText           = response['ai_insight_text'] as String?
          ?? "I've optimised today's routine. Let's push it!";
      currentWorkoutType      = 'Day $currentDay Plan Ready';

      final rawExercises = response['exercises'];
      currentExercises = (rawExercises is String)
          ? jsonDecode(rawExercises) as List
          : rawExercises as List;

      // v3: transparency fields
      final debug = response['debug'] as Map<String, dynamic>?;
      if (debug != null) {
        currentReadiness  = (debug['readiness']       as num?)?.toDouble() ?? 0.0;
        rlContribution    = (debug['rl_contribution'] as num?)?.toDouble() ?? 1.0;
        userTrend         = debug['user_trend']       as String? ?? 'stable';
        validatorNotes    = List<String>.from(
            debug['validator_notes'] as List? ?? []);
      }
    }

    isLoading = false;
    notifyListeners();
  }

  // ── 4. Submit RPE feedback & advance to next day ──────────────────────────
  Future<bool> submitFeedback(
    int actualRpe, {
    List<String> completedExercises = const [],
  }) async {
    if (userId == null || currentTargetIntensity == null) return false;
    isLoading = true;
    notifyListeners();

    final response = await ApiService.logWorkout(
      userId:              userId!,
      dayNumber:           currentDay,
      aiTargetIntensity:   currentTargetIntensity!,
      aiVolumeMultiplier:  currentVolumeMultiplier ?? 1.0,
      aiRestDuration:      currentRestDuration     ?? 30.0,
      userFeedbackRpe:     actualRpe,
      completedExercises:  completedExercises,
    );

    if (response != null && response['status'] == 'success') {
      // Server is always the source of truth for next_day
      final int nextDay = response['next_day'] as int;
      currentDay = nextDay;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('currentDay', currentDay);

      _clearDailyWorkoutState();
    }

    isLoading = false;
    notifyListeners();
    return response != null && response['status'] == 'success';
  }

  // ── 5. Clear workout state ────────────────────────────────────────────────
  void clearWorkout() {
    _clearDailyWorkoutState();
    notifyListeners();
  }

  // ── Readiness description helper (for UI) ─────────────────────────────────
  String get readinessLabel {
    if (currentReadiness >= 0.80) return 'Peak';
    if (currentReadiness >= 0.60) return 'Good';
    if (currentReadiness >= 0.40) return 'Moderate';
    if (currentReadiness >= 0.20) return 'Low';
    return 'Recovery';
  }

  // ── Private ───────────────────────────────────────────────────────────────
  void _clearDailyWorkoutState() {
    currentExercises        = [];
    currentTargetIntensity  = null;
    currentVolumeMultiplier = null;
    currentRestDuration     = null;
    aiInsightText           = null;
    currentWorkoutType      = null;
    validatorNotes          = [];
    currentReadiness        = 0.0;
    rlContribution          = 1.0;
    userTrend               = 'stable';
  }
}
