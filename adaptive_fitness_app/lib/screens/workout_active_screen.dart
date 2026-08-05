import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'feedback_screen.dart';
import 'exercise_library_screen.dart';


class WorkoutActiveScreen extends StatefulWidget {
  const WorkoutActiveScreen({super.key});
  @override
  State<WorkoutActiveScreen> createState() => _WorkoutActiveScreenState();
}

class _WorkoutActiveScreenState extends State<WorkoutActiveScreen>
    with SingleTickerProviderStateMixin {
  int _currentExerciseIndex = 0;
  int _currentSet = 1;
  bool _isResting = false;
  int _timeRemaining = 0;
  int _totalRestSeconds = 30;
  Timer? _timer;
  bool _isExerciseTimerRunning = false;

  late AnimationController _setCompleteCtrl;
  late Animation<double> _setCompleteAnim;

  @override
  void initState() {
    super.initState();
    _setCompleteCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _setCompleteAnim = CurvedAnimation(
        parent: _setCompleteCtrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _setCompleteCtrl.dispose();
    super.dispose();
  }

  String _exerciseImagePath(String name) {
    return 'assets/exercises/${name.toLowerCase().replaceAll(' ', '_').replaceAll('-', '_')}.gif';
  }

  // ── Timer logic ────────────────────────────────────────────────────────────
  void _startExerciseTimer(int seconds, int totalSets, int restSeconds) {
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
        _completeSet(totalSets, restSeconds);
      }
    });
  }

  void _completeSet(int totalSets, int restSeconds) {
    final appState = context.read<AppState>();
    HapticFeedback.mediumImpact();

    if (_currentSet >= totalSets &&
        _currentExerciseIndex >= appState.currentExercises.length - 1) {
      _finishWorkout();
      return;
    }

    _setCompleteCtrl.forward(from: 0);

    setState(() {
      _isResting = true;
      _totalRestSeconds = restSeconds;
      _timeRemaining = restSeconds;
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
    setState(() {
      _isResting = false;
      if (_currentSet < totalSets) {
        _currentSet++;
      } else {
        _currentExerciseIndex++;
        _currentSet = 1;
      }
    });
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
    if (appState.currentExercises.isEmpty) return const Scaffold(backgroundColor: Color(0xFF0A0E1A));

    final exercise   = appState.currentExercises[_currentExerciseIndex];
    final String name = exercise['name'] ?? 'Exercise';
    final int totalSets = exercise['sets'] ?? 1;
    final String repsOrDuration = exercise['reps_or_duration'] ?? '';
    final int restSeconds = exercise['rest_seconds']
        ?? appState.currentRestDuration?.toInt()
        ?? 30;

    final bool isTimedExercise = repsOrDuration.toLowerCase().contains('second');
    int exerciseSeconds = 30;
    if (isTimedExercise) {
      exerciseSeconds = int.tryParse(repsOrDuration.split(' ')[0]) ?? 30;
    }

    final double progress =
        (_currentExerciseIndex + (_currentSet - 1) / totalSets) /
            appState.currentExercises.length;

    return Scaffold(
      backgroundColor: _isResting ? const Color(0xFF0A0E1A) : const Color(0xFF0A0E1A),
      body: Column(
        children: [
          // ── Top progress bar ──────────────────────────────────────────
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0055FF)),
            minHeight: 3,
          ),

          // ── Header ────────────────────────────────────────────────────
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () { _timer?.cancel(); Navigator.pop(context); },
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white70, size: 20),
                    ),
                  ),
                  Text(
                    '${_currentExerciseIndex + 1} / ${appState.currentExercises.length}',
                    style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Find the exercise in library and show detail
                      final info = kExercises.where(
                          (e) => e.name.toLowerCase() == name.toLowerCase()
                      ).firstOrNull;
                      if (info != null) {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => ExerciseDetailScreen(exercise: info),
                        ));
                      }
                    },
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.info_outline_rounded,
                          color: Colors.white70, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // ── Main content ──────────────────────────────────────────────
          if (_isResting)
            _buildRestUI(appState, name, totalSets)
          else
            _buildExerciseUI(name, repsOrDuration, totalSets,
                isTimedExercise, exerciseSeconds),

          const Spacer(),

          // ── Bottom buttons ─────────────────────────────────────────────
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
                      foregroundColor: _isResting ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      elevation: 8,
                      shadowColor: const Color(0xFF0055FF).withOpacity(0.4),
                    ),
                    onPressed: () {
                      if (_isResting) {
                        _timer?.cancel();
                        _endRest(totalSets);
                      } else if (isTimedExercise) {
                        if (_isExerciseTimerRunning) {
                          _timer?.cancel();
                          setState(() => _isExerciseTimerRunning = false);
                        } else {
                          _startExerciseTimer(
                            _timeRemaining > 0 ? _timeRemaining : exerciseSeconds,
                            totalSets, restSeconds,
                          );
                        }
                      } else {
                        _completeSet(totalSets, restSeconds);
                      }
                    },
                    child: Text(
                      _isResting
                          ? 'Skip Rest'
                          : _isExerciseTimerRunning
                              ? 'Pause'
                              : isTimedExercise
                                  ? 'Start Timer'
                                  : 'Complete Set',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (!_isResting && isTimedExercise) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () {
                      _timer?.cancel();
                      setState(() => _isExerciseTimerRunning = false);
                      _completeSet(totalSets, restSeconds);
                    },
                    icon: const Icon(Icons.skip_next_rounded, color: Colors.white38),
                    label: const Text('Skip Timer',
                        style: TextStyle(color: Colors.white38, fontSize: 14)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Exercise UI ───────────────────────────────────────────────────────────
  Widget _buildExerciseUI(String name, String reps, int totalSets,
      bool isTimed, int maxSeconds) {
    return Column(
      children: [
        // Exercise illustration
        _ExerciseIllustration(name: name),
        const SizedBox(height: 24),
        // Set badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0055FF).withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF0055FF).withOpacity(0.3)),
          ),
          child: Text('SET $_currentSet OF $totalSets',
              style: const TextStyle(
                  color: Color(0xFF4D8EFF),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5)),
        ),
        const SizedBox(height: 16),
        // Exercise name
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1.1)),
        ),
        const SizedBox(height: 16),
        // Reps or timer
        if (isTimed && _isExerciseTimerRunning)
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120, height: 120,
                child: CircularProgressIndicator(
                  value: _timeRemaining / maxSeconds,
                  strokeWidth: 6,
                  color: const Color(0xFF0055FF),
                  backgroundColor: Colors.white12,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text('$_timeRemaining',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w900)),
            ],
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(reps.toUpperCase(),
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1)),
          ),
      ],
    );
  }

  // ── Rest UI ───────────────────────────────────────────────────────────────
  Widget _buildRestUI(AppState appState, String currentName, int totalSets) {
    String nextUpText;
    if (_currentSet < totalSets) {
      nextUpText = 'Set ${_currentSet + 1} of $currentName';
    } else if (_currentExerciseIndex < appState.currentExercises.length - 1) {
      nextUpText = appState.currentExercises[_currentExerciseIndex + 1]['name']
              as String? ?? 'Next Exercise';
    } else {
      nextUpText = 'Workout Complete!';
    }

    final double arcValue = _totalRestSeconds > 0
        ? _timeRemaining / _totalRestSeconds
        : 0.0;

    return Column(
      children: [
        // Pulsing rest icon
        Container(
          width: 70, height: 70,
          decoration: BoxDecoration(
            color: const Color(0xFF00E676).withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.self_improvement_rounded,
              color: Color(0xFF00E676), size: 36),
        ),
        const SizedBox(height: 16),
        const Text('REST & RECOVER',
            style: TextStyle(
                color: Color(0xFF00E676),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 2)),
        const SizedBox(height: 32),
        // Rest countdown arc
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 200, height: 200,
              child: CircularProgressIndicator(
                value: arcValue.clamp(0.0, 1.0),
                strokeWidth: 8,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E676)),
                strokeCap: StrokeCap.round,
              ),
            ),
            Text('$_timeRemaining',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 72,
                    fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 32),
        // Up next pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.arrow_forward_rounded, color: Colors.white54, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text('Up Next: $nextUpText',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Exercise Illustration Widget ──────────────────────────────────────────────
// Shows the exercise GIF if it exists, otherwise a styled icon placeholder
class _ExerciseIllustration extends StatelessWidget {
  final String name;
  const _ExerciseIllustration({required this.name});

  String get _imagePath {
    return 'assets/exercises/${name.toLowerCase().replaceAll(' ', '_').replaceAll('-', '_').replaceAll('(', '').replaceAll(')', '')}.gif';
  }

  IconData get _fallbackIcon {
    final n = name.toLowerCase();
    if (n.contains('squat') || n.contains('lunge') || n.contains('leg')) return Icons.directions_run_rounded;
    if (n.contains('push') || n.contains('chest') || n.contains('dip')) return Icons.fitness_center;
    if (n.contains('plank') || n.contains('core') || n.contains('crunch')) return Icons.self_improvement_rounded;
    if (n.contains('pull') || n.contains('row') || n.contains('back')) return Icons.sports_gymnastics_rounded;
    if (n.contains('shoulder') || n.contains('lateral')) return Icons.sports_handball_rounded;
    if (n.contains('jump') || n.contains('burpee') || n.contains('climber')) return Icons.bolt_rounded;
    return Icons.fitness_center;
  }

  Color get _accentColor {
    final n = name.toLowerCase();
    if (n.contains('squat') || n.contains('lunge') || n.contains('leg')) return const Color(0xFF00C853);
    if (n.contains('push') || n.contains('chest')) return const Color(0xFF0055FF);
    if (n.contains('plank') || n.contains('core')) return const Color(0xFFFF6D00);
    if (n.contains('shoulder')) return const Color(0xFF7C4DFF);
    if (n.contains('jump') || n.contains('burpee')) return const Color(0xFFFF5252);
    return const Color(0xFF0055FF);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 220,
      decoration: BoxDecoration(
        color: _accentColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _accentColor.withOpacity(0.15)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          _imagePath,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildIconPlaceholder(),
        ),
      ),
    );
  }

  Widget _buildIconPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(_fallbackIcon, color: _accentColor, size: 80),
        const SizedBox(height: 12),
        Text(
          'Add GIF:\nassets/exercises/',
          textAlign: TextAlign.center,
          style: TextStyle(color: _accentColor.withOpacity(0.5), fontSize: 11),
        ),
      ],
    );
  }
}
