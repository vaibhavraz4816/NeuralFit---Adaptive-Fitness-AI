import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/api_service.dart';
import 'main_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GeneratingPlanScreen extends StatefulWidget {
  final String name;
  final String gender;
  final String goal;
  final String experience;
  final String equipment;
  final String focusArea;
  final double weight;
  final double height;

  const GeneratingPlanScreen({
    super.key,
    required this.name,
    required this.gender,
    required this.goal,
    required this.experience,
    required this.equipment,
    required this.focusArea,
    required this.weight,
    required this.height,
  });

  @override
  State<GeneratingPlanScreen> createState() => _GeneratingPlanScreenState();
}

class _GeneratingPlanScreenState extends State<GeneratingPlanScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _progressAnim;
  late Animation<double> _pulseAnim;

  final List<String> _steps = [
    'Analysing body metrics...',
    'Calibrating AI model...',
    'Optimising training load...',
    'Building your plan...',
  ];
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();

    _progressCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 5));
    _progressAnim = CurvedAnimation(
        parent: _progressCtrl, curve: Curves.easeInOut);
    _progressCtrl.forward();

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Step ticker
    Future.microtask(() async {
      for (int i = 0; i < _steps.length; i++) {
        await Future.delayed(const Duration(milliseconds: 1100));
        if (mounted) setState(() => _currentStep = i);
      }
    });

    _createUserAndNavigate();
  }

  Future<void> _createUserAndNavigate() async {
  final appState = Provider.of<AppState>(context, listen: false);
  appState.userName = widget.name;

  try {
    final results = await Future.wait([
      ApiService.createUser({
        "name": widget.name,
        "gender": widget.gender,
        "goal": widget.goal,
        "experience_level": widget.experience,
        "equipment": widget.equipment,
        "focus_area": widget.focusArea,
        "weight": widget.weight,
        "height": widget.height,
      }),
      Future.delayed(const Duration(seconds: 5)),
    ]);

    final newUserId = results[0] as int?;

    if (newUserId != null) {
      appState.userId = newUserId;

      // ✅ FIXED: Proper SharedPreferences usage
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt('userId', newUserId);
      await prefs.setInt('currentDay', 1);
      await prefs.setString('userName', widget.name);
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MainShell(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  } catch (e) {
    // 🔥 Prevent silent crash (VERY IMPORTANT)
    print("Error in _createUserAndNavigate: $e");

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Something went wrong. Please try again.")),
      );
    }
  }
}
  // Future<dynamic> _getPrefs() async {
  //   final SharedPreferences = await _loadPrefs();
  //   return SharedPreferences;
  // }

  // Future _loadPrefs() async {
  //   // ignore: import_of_legacy_library_into_null_safe
  //   return (await _SharedPreferences());
  // }

  // Simple inline prefs access without extra import
  // Future _SharedPreferences() async {
  //   import_shared_preferences();
  //   return null;
  // }

  // void import_shared_preferences() {}

  @override
  void dispose() {
    _progressCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: AnimatedBuilder(
        animation: _progressAnim,
        builder: (_, __) {
          final pct = (_progressAnim.value * 100).toInt();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Spacer(),
                  // Icon
                  ScaleTransition(
                    scale: _pulseAnim,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0055FF).withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFF0055FF).withOpacity(0.4),
                            width: 2),
                      ),
                      child: const Icon(Icons.psychology_rounded,
                          color: Color(0xFF4D8EFF), size: 40),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text('Building Your',
                      style:
                          TextStyle(color: Colors.white54, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('AI Plan',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                          shadows: [
                            Shadow(
                              color: const Color(0xFF0055FF).withOpacity(0.5),
                              blurRadius: 20,
                            )
                          ])),
                  const SizedBox(height: 8),
                  Text('Personalised for ${widget.name}',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 15)),
                  const SizedBox(height: 48),
                  // Big circular progress
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: _progressAnim.value,
                            strokeWidth: 8,
                            backgroundColor: Colors.white12,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF0055FF)),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('$pct%',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 42,
                                    fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Steps checklist
                  ..._steps.asMap().entries.map((e) {
                    final done = e.key < _currentStep;
                    final active = e.key == _currentStep;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: AnimatedOpacity(
                        opacity: done || active ? 1.0 : 0.3,
                        duration: const Duration(milliseconds: 400),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: done
                                  ? const Icon(Icons.check_circle_rounded,
                                      color: Color(0xFF00E676), size: 22)
                                  : active
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF0055FF),
                                          ),
                                        )
                                      : Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: Colors.white24,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              e.value,
                              style: TextStyle(
                                  color: done
                                      ? const Color(0xFF00E676)
                                      : active
                                          ? Colors.white
                                          : Colors.white38,
                                  fontSize: 15,
                                  fontWeight: active
                                      ? FontWeight.w600
                                      : FontWeight.w400),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const Spacer(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}