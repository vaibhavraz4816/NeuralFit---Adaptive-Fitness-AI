
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/exercise_card.dart';
import 'feedback_screen.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen>
    with TickerProviderStateMixin {
  int _currentExerciseIndex = 0;
  int _currentSet = 1;
  bool _isResting = false;
  int _timeRemaining = 0;
  int _totalRestSeconds = 30;
  Timer? _timer;
  bool _isExerciseTimerRunning = false;
  bool _showingInstructions = true; // Show "how to" for first exercise

  late AnimationController _setDoneCtrl;
  late Animation<double> _setDoneAnim;
  late AnimationController _restCtrl;
  late Animation<double> _restPulse;

  @override
  void initState() {
    super.initState();
    _setDoneCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _setDoneAnim =
        CurvedAnimation(parent: _setDoneCtrl, curve: Curves.elasticOut);

    _restCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _restPulse = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _restCtrl, curve: Curves.easeInOut));

    // Show instruction screen for first exercise automatically
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowInstructions();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _setDoneCtrl.dispose();
    _restCtrl.dispose();
    super.dispose();
  }

  void _maybeShowInstructions() {
    if (!mounted) return;
    final appState = context.read<AppState>();
    if (appState.currentExercises.isEmpty) return;
    final ex = appState.currentExercises[_currentExerciseIndex];
    final name = ex['name'] as String? ?? '';
    final totalSets = ex['sets'] as int? ?? 3;
    final reps = ex['reps_or_duration'] as String? ?? '';

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ExerciseInstructionScreen(
          exerciseName: name,
          totalSets: totalSets,
          repsOrDuration: reps,
          onStartExercise: () {
            setState(() => _showingInstructions = false);
          },
        ),
        transitionsBuilder: (_, anim, __, child) =>
            SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  // ── Timer logic ────────────────────────────────────────────────────────────
  void _startExerciseTimer(int seconds, int totalSets, int restSec) {
    setState(() {
      _timeRemaining = seconds;
      _isExerciseTimerRunning = true;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeRemaining > 0) {
        setState(() => _timeRemaining--);
      } else {
        t.cancel();
        setState(() => _isExerciseTimerRunning = false);
        _completeSet(totalSets, restSec);
      }
    });
  }

  void _completeSet(int totalSets, int restSec) {
    final appState = context.read<AppState>();
    HapticFeedback.mediumImpact();
    _setDoneCtrl.forward(from: 0);

    if (_currentSet >= totalSets &&
        _currentExerciseIndex >= appState.currentExercises.length - 1) {
      _finishWorkout();
      return;
    }

    setState(() {
      _isResting = true;
      _totalRestSeconds = restSec;
      _timeRemaining = restSec;
      _isExerciseTimerRunning = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeRemaining > 0) {
        setState(() => _timeRemaining--);
      } else {
        t.cancel();
        _endRest(totalSets);
      }
    });
  }

  void _endRest(int totalSets) {
    _timer?.cancel();
    HapticFeedback.lightImpact();
    final appState = context.read<AppState>();

    final isLastSet = _currentSet >= totalSets;
    final isLastExercise =
        _currentExerciseIndex >= appState.currentExercises.length - 1;

    setState(() {
      _isResting = false;
      if (!isLastSet) {
        _currentSet++;
      } else if (!isLastExercise) {
        _currentExerciseIndex++;
        _currentSet = 1;
        // Show instructions for next exercise
        _showingInstructions = true;
      }
    });

    if (isLastSet && !isLastExercise) {
      // Small delay then show instruction for next exercise
      Future.delayed(const Duration(milliseconds: 300), _maybeShowInstructions);
    }
  }

  void _finishWorkout() {
    _timer?.cancel();
    HapticFeedback.heavyImpact();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const FeedbackScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    if (appState.currentExercises.isEmpty) {
      return const Scaffold(
          backgroundColor: Color(0xFF0A0E1A),
          body: Center(
              child: Text('No workout loaded',
                  style: TextStyle(color: Colors.white54))));
    }

    final exercise =
        appState.currentExercises[_currentExerciseIndex];
    final String name = exercise['name'] ?? 'Exercise';
    final int totalSets = exercise['sets'] ?? 3;
    final String repsOrDuration = exercise['reps_or_duration'] ?? '';
    final int restSec = exercise['rest_seconds']
        ?? appState.currentRestDuration?.toInt()
        ?? 30;

    final bool isTimed = repsOrDuration.toLowerCase().contains('second');
    int exerciseSec = 30;
    if (isTimed) {
      exerciseSec = int.tryParse(repsOrDuration.split(' ')[0]) ?? 30;
    }

    final double progress =
        (_currentExerciseIndex + (_currentSet - 1) / totalSets) /
            appState.currentExercises.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Column(
        children: [
          // ── Progress bar ──────────────────────────────────────────────────
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.white12,
            valueColor:
                const AlwaysStoppedAnimation<Color>(Color(0xFF0055FF)),
            minHeight: 3,
          ),

          // ── Header ─────────────────────────────────────────────────────────
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleBtn(
                    icon: Icons.close_rounded,
                    onTap: () {
                      _timer?.cancel();
                      Navigator.pop(context);
                    },
                  ),
                  Column(
                    children: [
                      Text(
                        '${_currentExerciseIndex + 1} of ${appState.currentExercises.length}',
                        style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5),
                      ),
                      Text(
                        _isResting ? 'Rest' : 'Set $_currentSet of $totalSets',
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12),
                      ),
                    ],
                  ),
                  _CircleBtn(
                    icon: Icons.info_outline_rounded,
                    onTap: _maybeShowInstructions,
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // ── Main content ────────────────────────────────────────────────────
          if (_isResting)
            _RestUI(
              timeRemaining: _timeRemaining,
              totalSeconds: _totalRestSeconds,
              nextExerciseName: _nextExerciseName(appState, totalSets, name),
              pulseAnim: _restPulse,
            )
          else
            _ExerciseUI(
              name: name,
              repsOrDuration: repsOrDuration,
              currentSet: _currentSet,
              totalSets: totalSets,
              isTimed: isTimed,
              exerciseSec: exerciseSec,
              timeRemaining: _timeRemaining,
              isTimerRunning: _isExerciseTimerRunning,
              setDoneAnim: _setDoneAnim,
            ),

          const Spacer(),

          // ── Bottom controls ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 62,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isResting
                          ? Colors.white
                          : const Color(0xFF0055FF),
                      foregroundColor:
                          _isResting ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      elevation: 8,
                      shadowColor:
                          const Color(0xFF0055FF).withOpacity(0.4),
                    ),
                    onPressed: () {
                      if (_isResting) {
                        _timer?.cancel();
                        _endRest(totalSets);
                      } else if (isTimed) {
                        if (_isExerciseTimerRunning) {
                          _timer?.cancel();
                          setState(() => _isExerciseTimerRunning = false);
                        } else {
                          _startExerciseTimer(
                            _timeRemaining > 0
                                ? _timeRemaining
                                : exerciseSec,
                            totalSets,
                            restSec,
                          );
                        }
                      } else {
                        _completeSet(totalSets, restSec);
                      }
                    },
                    child: Text(
                      _isResting
                          ? 'Skip Rest'
                          : _isExerciseTimerRunning
                              ? 'Pause'
                              : isTimed
                                  ? 'Start Timer'
                                  : 'Complete Set',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (!_isResting && isTimed) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () {
                      _timer?.cancel();
                      setState(() => _isExerciseTimerRunning = false);
                      _completeSet(totalSets, restSec);
                    },
                    icon: const Icon(Icons.skip_next_rounded,
                        color: Colors.white38),
                    label: const Text('Skip Timer',
                        style: TextStyle(
                            color: Colors.white38, fontSize: 14)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _nextExerciseName(
      AppState appState, int totalSets, String currentName) {
    if (_currentSet < totalSets) return 'Set ${_currentSet + 1} of $currentName';
    if (_currentExerciseIndex < appState.currentExercises.length - 1) {
      return appState.currentExercises[_currentExerciseIndex + 1]['name']
              as String? ??
          'Next Exercise';
    }
    return 'Workout Complete!';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Exercise UI
// ─────────────────────────────────────────────────────────────────────────────
class _ExerciseUI extends StatelessWidget {
  final String name;
  final String repsOrDuration;
  final int currentSet;
  final int totalSets;
  final bool isTimed;
  final int exerciseSec;
  final int timeRemaining;
  final bool isTimerRunning;
  final Animation<double> setDoneAnim;

  const _ExerciseUI({
    required this.name,
    required this.repsOrDuration,
    required this.currentSet,
    required this.totalSets,
    required this.isTimed,
    required this.exerciseSec,
    required this.timeRemaining,
    required this.isTimerRunning,
    required this.setDoneAnim,
  });

  Color get _accent {
    final n = name.toLowerCase();
    if (n.contains('squat') || n.contains('lunge')) return const Color(0xFF00C853);
    if (n.contains('push') || n.contains('dip')) return const Color(0xFF0055FF);
    if (n.contains('plank') || n.contains('core')) return const Color(0xFFFF6D00);
    if (n.contains('shoulder') || n.contains('pike')) return const Color(0xFF7C4DFF);
    if (n.contains('jump') || n.contains('burpee')) return const Color(0xFFFF5252);
    return const Color(0xFF0055FF);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Exercise illustration placeholder / GIF
        Container(
          width: 220,
          height: 200,
          decoration: BoxDecoration(
            color: _accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _accent.withOpacity(0.2)),
          ),
          child: Image.asset(
            'assets/exercises/${name.toLowerCase().replaceAll(' ', '_').replaceAll('-', '_')}.gif',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              Icons.fitness_center,
              color: _accent,
              size: 80,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Set badge
        ScaleTransition(
          scale: setDoneAnim,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: _accent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _accent.withOpacity(0.3)),
            ),
            child: Text(
              'SET $currentSet OF $totalSets',
              style: TextStyle(
                  color: _accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Exercise name
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  height: 1.1)),
        ),
        const SizedBox(height: 14),

        // Reps/timer
        if (isTimed && isTimerRunning)
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 110,
                height: 110,
                child: CircularProgressIndicator(
                  value: exerciseSec > 0 ? timeRemaining / exerciseSec : 0,
                  strokeWidth: 6,
                  color: _accent,
                  backgroundColor: Colors.white12,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text('$timeRemaining',
                  style: TextStyle(
                      color: _accent,
                      fontSize: 42,
                      fontWeight: FontWeight.w900)),
            ],
          )
        else
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(repsOrDuration.toUpperCase(),
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1)),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Rest UI
// ─────────────────────────────────────────────────────────────────────────────
class _RestUI extends StatelessWidget {
  final int timeRemaining;
  final int totalSeconds;
  final String nextExerciseName;
  final Animation<double> pulseAnim;

  const _RestUI({
    required this.timeRemaining,
    required this.totalSeconds,
    required this.nextExerciseName,
    required this.pulseAnim,
  });

  @override
  Widget build(BuildContext context) {
    final double arcValue =
        totalSeconds > 0 ? timeRemaining / totalSeconds : 0;

    return Column(
      children: [
        // Icon
        ScaleTransition(
          scale: pulseAnim,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF00E676).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.self_improvement_rounded,
                color: Color(0xFF00E676), size: 30),
          ),
        ),
        const SizedBox(height: 12),
        const Text('REST & RECOVER',
            style: TextStyle(
                color: Color(0xFF00E676),
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 2)),
        const SizedBox(height: 28),
        // Big circular countdown
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 180,
              height: 180,
              child: CircularProgressIndicator(
                value: arcValue.clamp(0.0, 1.0),
                strokeWidth: 8,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF00E676)),
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$timeRemaining',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      height: 1),
                ),
                const Text('sec',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 14)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 28),
        // Next up pill
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white54, size: 16),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Up Next: $nextExerciseName',
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Circle button
// ─────────────────────────────────────────────────────────────────────────────
class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
      );
}
