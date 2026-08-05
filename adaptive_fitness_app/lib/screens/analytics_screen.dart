import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final completedDays = (appState.currentDay - 1).clamp(0, 999);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Analytics',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text('Your AI-driven progress at a glance',
                        style:
                            TextStyle(color: Colors.white54, fontSize: 14)),
                    const SizedBox(height: 24),

                    // ── Overview Cards ─────────────────────────────────────
                    Row(
                      children: [
                        _MetricCard(
                          label: 'Workouts',
                          value: '$completedDays',
                          icon: Icons.fitness_center,
                          color: const Color(0xFF0055FF),
                        ),
                        const SizedBox(width: 12),
                        _MetricCard(
                          label: 'Current Day',
                          value: '${appState.currentDay}',
                          icon: Icons.calendar_today_rounded,
                          color: const Color(0xFF00E676),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _MetricCard(
                          label: 'AI Intensity',
                          value: appState.currentTargetIntensity != null
                              ? '${appState.currentTargetIntensity!.toStringAsFixed(1)}'
                              : '--',
                          icon: Icons.bolt_rounded,
                          color: const Color(0xFFFF6D00),
                        ),
                        const SizedBox(width: 12),
                        _MetricCard(
                          label: 'Volume',
                          value: appState.currentVolumeMultiplier != null
                              ? '${(appState.currentVolumeMultiplier! * 100).toInt()}%'
                              : '--',
                          icon: Icons.bar_chart_rounded,
                          color: const Color(0xFF7C4DFF),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // ── Volume Trend Bar Chart ─────────────────────────────
                    _SectionTitle('Volume trend'),
                    const SizedBox(height: 12),
                    _BarChartCard(completedDays: completedDays),
                    const SizedBox(height: 24),

                    // ── Recovery Radar ─────────────────────────────────────
                    _SectionTitle('Today\'s readiness breakdown'),
                    const SizedBox(height: 12),
                    _ReadinessCard(appState: appState),
                    const SizedBox(height: 24),

                    // ── AI Decision Explainer ──────────────────────────────
                    _SectionTitle('How the AI adapted today'),
                    const SizedBox(height: 12),
                    _AiDecisionCard(appState: appState),
                    const SizedBox(height: 24),

                    // ── Milestones ─────────────────────────────────────────
                    _SectionTitle('Milestones'),
                    const SizedBox(height: 12),
                    _MilestonesGrid(completedDays: completedDays),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section Title ─────────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700));
  }
}

// ── Metric Card ───────────────────────────────────────────────────────────────
class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _MetricCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 20),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ── Bar Chart Card ────────────────────────────────────────────────────────────
class _BarChartCard extends StatelessWidget {
  final int completedDays;
  const _BarChartCard({required this.completedDays});

  @override
  Widget build(BuildContext context) {
    // Simulated volume data based on progression
    final bars = List.generate(10, (i) {
      final dayIndex = (completedDays - 9 + i).clamp(0, 999);
      final hasData = dayIndex > 0 && dayIndex <= completedDays;
      final height = hasData
          ? (0.5 + (i / 10) * 0.5 + (i % 3 == 0 ? -0.1 : 0.05))
              .clamp(0.2, 1.0)
          : 0.05;
      return height;
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Last 10 sessions',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: bars.asMap().entries.map((e) {
                final isLast = e.key == bars.length - 1;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AnimatedContainer(
                      duration: Duration(milliseconds: 400 + e.key * 50),
                      width: 22,
                      height: 100 * e.value,
                      decoration: BoxDecoration(
                        color: isLast
                            ? const Color(0xFF0055FF)
                            : const Color(0xFF0055FF).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
                10,
                (i) => Text(
                      '${(completedDays - 9 + i).clamp(1, 999)}',
                      style: const TextStyle(
                          color: Colors.white24, fontSize: 10),
                    )),
          ),
        ],
      ),
    );
  }
}

// ── Readiness Card ────────────────────────────────────────────────────────────
class _ReadinessCard extends StatelessWidget {
  final AppState appState;
  const _ReadinessCard({required this.appState});

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _ReadinessMetric('Sleep quality', 0.75, const Color(0xFF4D8EFF)),
      _ReadinessMetric('Heart rate', 0.82, const Color(0xFF00E676)),
      _ReadinessMetric('Fatigue level', 0.55, const Color(0xFFFFB300)),
      _ReadinessMetric('Recovery score', 0.68, const Color(0xFF7C4DFF)),
    ];

    if (appState.currentTargetIntensity == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: const Center(
          child: Text(
            'Complete morning check-in to see readiness breakdown',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        children: metrics.map((m) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(m.label,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13)),
                    Text('${(m.value * 100).toInt()}%',
                        style: TextStyle(
                            color: m.color,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: m.value,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(m.color),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ReadinessMetric {
  final String label;
  final double value;
  final Color color;
  const _ReadinessMetric(this.label, this.value, this.color);
}

// ── AI Decision Card ──────────────────────────────────────────────────────────
class _AiDecisionCard extends StatelessWidget {
  final AppState appState;
  const _AiDecisionCard({required this.appState});

  @override
  Widget build(BuildContext context) {
    if (appState.currentTargetIntensity == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: const Center(
          child: Text(
            'Generate today\'s plan to see AI decisions',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ),
      );
    }

    final intensity = appState.currentTargetIntensity!;
    final volume = appState.currentVolumeMultiplier ?? 1.0;
    final rest = appState.currentRestDuration ?? 30.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF0055FF).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _AiDecisionRow(
            label: 'Intensity set to',
            value: '${intensity.toStringAsFixed(1)} / 10',
            icon: Icons.speed_rounded,
            color: const Color(0xFF0055FF),
            barValue: intensity / 10,
          ),
          const SizedBox(height: 16),
          _AiDecisionRow(
            label: 'Volume multiplier',
            value: '${(volume * 100).toInt()}%',
            icon: Icons.bar_chart_rounded,
            color: volume >= 1.0
                ? const Color(0xFF00E676)
                : const Color(0xFFFFB300),
            barValue: volume / 2.0,
          ),
          const SizedBox(height: 16),
          _AiDecisionRow(
            label: 'Rest between sets',
            value: '${rest.toInt()}s',
            icon: Icons.hourglass_bottom_rounded,
            color: const Color(0xFF7C4DFF),
            barValue: rest / 120,
          ),
        ],
      ),
    );
  }
}

class _AiDecisionRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final double barValue;
  const _AiDecisionRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.barValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13)),
            ),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: barValue.clamp(0.0, 1.0),
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 4,
          ),
        ),
      ],
    );
  }
}

// ── Milestones Grid ───────────────────────────────────────────────────────────
class _MilestonesGrid extends StatelessWidget {
  final int completedDays;
  const _MilestonesGrid({required this.completedDays});

  static const _milestones = [
    {'days': 1,  'label': 'First Step',     'icon': Icons.emoji_events},
    {'days': 3,  'label': '3-Day Streak',   'icon': Icons.local_fire_department},
    {'days': 7,  'label': 'One Week',       'icon': Icons.star},
    {'days': 14, 'label': 'Two Weeks',      'icon': Icons.military_tech},
    {'days': 30, 'label': 'One Month',      'icon': Icons.workspace_premium},
    {'days': 50, 'label': '50 Sessions',    'icon': Icons.bolt},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: _milestones.map((m) {
        final days = m['days'] as int;
        final earned = completedDays >= days;
        final icon = m['icon'] as IconData;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: earned
                ? const Color(0xFF0055FF).withOpacity(0.15)
                : const Color(0xFF111827),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: earned
                  ? const Color(0xFF0055FF).withOpacity(0.4)
                  : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: earned
                    ? const Color(0xFF4D8EFF)
                    : Colors.white24,
                size: 28,
              ),
              const SizedBox(height: 6),
              Text(
                m['label'] as String,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: earned ? Colors.white : Colors.white24,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Day $days',
                style: TextStyle(
                  color: earned
                      ? const Color(0xFF4D8EFF)
                      : Colors.white24,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}