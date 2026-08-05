import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen>
    with TickerProviderStateMixin {
  double _sleepHours = 7.0;
  int _restingHr = 65;
  int _fatigueLevel = 3;

  late AnimationController _cardCtrl;
  late List<Animation<Offset>> _cardAnims;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _cardAnims = List.generate(
      4, // Increased to 4 to include the recovery score card in the animation
      (i) => Tween<Offset>(
        begin: const Offset(0, 0.4),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _cardCtrl,
          curve: Interval(i * 0.15, 0.8, curve: Curves.easeOut),
        ),
      ),
    );

    _cardCtrl.forward();
  }

  @override
  void dispose() {
    _cardCtrl.dispose();
    super.dispose();
  }

  int get _recoveryScore {
    final sleepScore = ((_sleepHours / 8.0).clamp(0.0, 1.0) * 40).round();
    
    // Heart Rate Logic: Penalize too high AND too low
    double hrFactor;
    if (_restingHr < 45) {
      hrFactor = 0.5; // Abnormally low (Bradycardia)
    } else if (_restingHr <= 65) {
      hrFactor = 1.0; // Optimal zone
    } else if (_restingHr <= 80) {
      hrFactor = 0.7; // Slightly elevated
    } else {
      hrFactor = 0.2; // High stress/exhaustion
    }
    final hrScore = (hrFactor * 30).round();

    final fatigueScore = ((1 - (_fatigueLevel / 10.0)) * 30).round();
    return sleepScore + hrScore + fatigueScore;
  }

  Color get _recoveryColor {
    if (_recoveryScore >= 70) return const Color(0xFF00C853);
    if (_recoveryScore >= 45) return const Color(0xFFFFB300);
    return const Color(0xFFFF5252);
  }

  String get _recoveryLabel {
    if (_recoveryScore >= 70) return 'Ready to Push';
    if (_recoveryScore >= 45) return 'Moderate — Adapt';
    return 'Recovery Day';
  }

  Future<void> _generatePlan() async {
    final appState = context.read<AppState>();
    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    await appState.getDailyWorkout(
      _sleepHours,
      _restingHr,
      _fatigueLevel,
    );

    if (mounted) setState(() => _isLoading = false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero Image App Bar ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            stretch: true,
            backgroundColor: const Color(0xFF0A0E1A),
            elevation: 0,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              title: const Text(
                'Morning Check-in',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  letterSpacing: -0.5,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/hero_workout.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF0D1535),
                    ),
                  ),
                  // Gradient overlay to blend image seamlessly into the background
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.2),
                          const Color(0xFF0A0E1A),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Scrollable Content ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Calibrate your readiness so the AI can adjust your training load accurately.',
                    style: TextStyle(
                        color: Colors.white54, fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // // Overall Score
                  // SlideTransition(
                  //   position: _cardAnims[0],
                  //   child: FadeTransition(
                  //     opacity: _cardCtrl,
                  //     child: _RecoveryScoreCard(
                  //       score: _recoveryScore,
                  //       label: _recoveryLabel,
                  //       color: _recoveryColor,
                  //     ),
                  //   ),
                  // ),
                  // const SizedBox(height: 20),

                  // Sleep Slider
                  SlideTransition(
                    position: _cardAnims[1],
                    child: FadeTransition(
                      opacity: _cardCtrl,
                      child: _PremiumSliderCard(
                        title: 'Sleep Duration',
                        icon: Icons.bedtime_rounded,
                        valueLabel: '${_sleepHours.toStringAsFixed(1)} hrs',
                        value: _sleepHours,
                        min: 3,
                        max: 12,
                        divisions: 18,
                        activeColor: const Color(0xFF4D8EFF),
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => _sleepHours = v);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Heart Rate Slider
                  SlideTransition(
                    position: _cardAnims[2],
                    child: FadeTransition(
                      opacity: _cardCtrl,
                      child: _PremiumSliderCard(
                        title: 'Resting Heart Rate',
                        icon: Icons.monitor_heart_rounded,
                        valueLabel: '$_restingHr bpm',
                        value: _restingHr.toDouble(),
                        min: 40,
                        max: 120,
                        activeColor: const Color(0xFFFF5252),
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => _restingHr = v.round());
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Fatigue Slider
                  SlideTransition(
                    position: _cardAnims[3],
                    child: FadeTransition(
                      opacity: _cardCtrl,
                      child: _PremiumSliderCard(
                        title: 'Muscle Fatigue',
                        icon: Icons.battery_charging_full_rounded,
                        valueLabel: '$_fatigueLevel / 10',
                        value: _fatigueLevel.toDouble(),
                        min: 1,
                        max: 10,
                        divisions: 9,
                        activeColor: const Color(0xFFFFB300),
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => _fatigueLevel = v.round());
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Generate Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _generatePlan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0055FF),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFF0055FF).withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 3),
                            )
                          : const Text(
                              'Generate My Plan',
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// UI Components
// ─────────────────────────────────────────────────────────────────────────────

class _RecoveryScoreCard extends StatelessWidget {
  final int score;
  final String label;
  final Color color;

  const _RecoveryScoreCard({
    required this.score,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.bolt_rounded, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimated Readiness',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                      color: color, fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          Text(
            '$score%',
            style: TextStyle(
              color: color,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          )
        ],
      ),
    );
  }
}

class _PremiumSliderCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final Color activeColor;
  final ValueChanged<double> onChanged;

  const _PremiumSliderCard({
    required this.title,
    required this.icon,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.activeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Icon(icon, color: Colors.white38, size: 20),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                valueLabel,
                style: TextStyle(
                  color: activeColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Custom Styled Slider
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 6,
              activeTrackColor: activeColor,
              inactiveTrackColor: Colors.white12,
              thumbColor: Colors.white,
              overlayColor: activeColor.withOpacity(0.2),
              thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 12, elevation: 4),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
              tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 2),
              activeTickMarkColor: Colors.white.withOpacity(0.5),
              inactiveTickMarkColor: Colors.white24,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}