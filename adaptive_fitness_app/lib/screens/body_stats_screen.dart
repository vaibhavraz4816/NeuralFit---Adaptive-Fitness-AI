import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/weight_picker.dart';

class BodyStatsScreen extends StatefulWidget {
  final double initialWeightKg;
  final double initialHeightCm;
  final void Function(double weightKg, double heightCm) onContinue;

  const BodyStatsScreen({
    super.key,
    this.initialWeightKg = 70.0,
    this.initialHeightCm = 170.0,
    required this.onContinue,
  });

  @override
  State<BodyStatsScreen> createState() => _BodyStatsScreenState();
}

class _BodyStatsScreenState extends State<BodyStatsScreen>
    with SingleTickerProviderStateMixin {
  late double _weightKg;
  late double _heightCm;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _weightKg = widget.initialWeightKg;
    _heightCm = widget.initialHeightCm;
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String get _bmi {
    final hm = _heightCm / 100;
    final bmi = _weightKg / (hm * hm);
    return bmi.toStringAsFixed(1);
  }

  String get _bmiCategory {
    final hm = _heightCm / 100;
    final bmi = _weightKg / (hm * hm);
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Healthy';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  Color get _bmiColor {
    final hm = _heightCm / 100;
    final bmi = _weightKg / (hm * hm);
    if (bmi < 18.5) return const Color(0xFF00B0FF);
    if (bmi < 25.0) return const Color(0xFF00C853);
    if (bmi < 30.0) return const Color(0xFFFFB300);
    return const Color(0xFFFF5252);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress line
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_rounded,
                            size: 20, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: 1.0,
                          backgroundColor: Colors.grey[200],
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF0055FF)),
                          minHeight: 3,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Let us know you better',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Helps the AI calculate your perfect training load',
                    style: TextStyle(
                        fontSize: 14, color: Colors.grey[500], height: 1.4),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Tab bar: Weight / Height ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: const Color(0xFF0055FF),
                  unselectedLabelColor: Colors.grey[500],
                  labelStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w500),
                  tabs: const [
                    Tab(text: 'Weight'),
                    Tab(text: 'Height'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // ── Pickers ────────────────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Weight tab
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        WeightPicker(
                          initialKg: _weightKg,
                          onChanged: (kg) =>
                              setState(() => _weightKg = kg),
                        ),
                        const Spacer(),
                        // BMI preview card
                        _BmiCard(
                          bmi: _bmi,
                          category: _bmiCategory,
                          color: _bmiColor,
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  // Height tab
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: HeightPicker(
                      initialCm: _heightCm,
                      onChanged: (cm) =>
                          setState(() => _heightCm = cm),
                    ),
                  ),
                ],
              ),
            ),

            // ── CTA Button ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0055FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    widget.onContinue(_weightKg, _heightCm);
                  },
                  child: const Text(
                    'GET MY PLAN',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BmiCard extends StatelessWidget {
  final String bmi;
  final String category;
  final Color color;
  const _BmiCard(
      {required this.bmi, required this.category, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.monitor_heart_outlined, color: color, size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('BMI',
                  style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              Text(
                '$bmi · $category',
                style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const Spacer(),
          Text(
            'AI will use this\nto calibrate load',
            textAlign: TextAlign.right,
            style: TextStyle(
                color: Colors.grey[400], fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}