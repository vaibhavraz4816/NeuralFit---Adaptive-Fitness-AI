import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final int completedDays = (appState.currentDay - 1).clamp(0, 999);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Workout History',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('$completedDays workouts completed',
                        style:
                            const TextStyle(color: Colors.white54, fontSize: 14)),
                    const SizedBox(height: 24),

                    // ── Streak Card ────────────────────────────────────────
                    _StreakCard(currentDay: appState.currentDay),
                    const SizedBox(height: 20),

                    // ── Heatmap ────────────────────────────────────────────
                    _buildSectionTitle('Activity'),
                    const SizedBox(height: 12),
                    _ActivityHeatmap(completedDays: completedDays),
                    const SizedBox(height: 24),

                    // ── Recent Sessions ────────────────────────────────────
                    _buildSectionTitle('Recent sessions'),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Session list
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final dayNum = completedDays - index;
                  if (dayNum <= 0) return null;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: _SessionTile(dayNumber: dayNum),
                  );
                },
                childCount: completedDays,
              ),
            ),

            if (completedDays == 0)
              SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(60),
                    child: Column(
                      children: [
                        Icon(Icons.fitness_center,
                            color: Colors.white12, size: 60),
                        const SizedBox(height: 16),
                        const Text('No workouts yet',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text('Complete your first workout to see history',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white24, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700));
  }
}

class _StreakCard extends StatelessWidget {
  final int currentDay;
  const _StreakCard({required this.currentDay});

  @override
  Widget build(BuildContext context) {
    final streak = (currentDay - 1).clamp(0, 999);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1040), Color(0xFF0D1B3E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF0055FF).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6D00).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_fire_department_rounded,
                color: Color(0xFFFF6D00), size: 30),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$streak',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      height: 1)),
              const Text('day streak',
                  style: TextStyle(color: Colors.white54, fontSize: 14)),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Day ${currentDay}',
                  style: const TextStyle(
                      color: Color(0xFF4D8EFF),
                      fontSize: 15,
                      fontWeight: FontWeight.w700)),
              const Text('current',
                  style: TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityHeatmap extends StatelessWidget {
  final int completedDays;
  const _ActivityHeatmap({required this.completedDays});

  @override
  Widget build(BuildContext context) {
    const int weeks = 12;
    const int days = weeks * 7;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['Mon', 'Wed', 'Fri', 'Sun'].map((d) => Text(d,
                style: const TextStyle(
                    color: Colors.white38, fontSize: 11))).toList(),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: List.generate(days, (i) {
              final daysAgo = days - 1 - i;
              final isCompleted = daysAgo < completedDays;
              final intensity = isCompleted
                  ? (daysAgo < 7 ? 1.0 : daysAgo < 30 ? 0.7 : 0.4)
                  : 0.0;
              return Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Color.lerp(const Color(0xFF0055FF).withOpacity(0.2),
                          const Color(0xFF0055FF), intensity)
                      : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text('Less', style: TextStyle(color: Colors.white38, fontSize: 10)),
              const SizedBox(width: 4),
              ...List.generate(4, (i) => Container(
                margin: const EdgeInsets.only(left: 3),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Color.lerp(Colors.white12, const Color(0xFF0055FF),
                      i / 3.0),
                  borderRadius: BorderRadius.circular(2),
                ),
              )),
              const SizedBox(width: 4),
              const Text('More', style: TextStyle(color: Colors.white38, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  final int dayNumber;
  const _SessionTile({required this.dayNumber});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.now().subtract(
        Duration(days: (context.read<AppState>().currentDay - 1 - dayNumber)));
    final dateStr =
        '${date.day} ${_month(date.month)} ${date.year}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF0055FF).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text('$dayNumber',
                  style: const TextStyle(
                      color: Color(0xFF4D8EFF),
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Day $dayNumber Workout',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(dateStr,
                    style: const TextStyle(color: Colors.white38, fontSize: 13)),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF00E676), size: 22),
        ],
      ),
    );
  }

  String _month(int m) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[m];
  }
}
