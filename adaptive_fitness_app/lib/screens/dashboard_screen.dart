import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'checkin_screen.dart';
import 'workout_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.97, end: 1.03).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final currentDay = appState.currentDay;
    final hasWorkout = appState.currentExercises.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero SliverAppBar ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF0A0E1A),
            elevation: 0,
            
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _HeroBanner(
                greeting: _greeting(),
                userName: appState.userName,
                currentDay: currentDay,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Weekly progress bar ──────────────────────────────────
                  _WeeklyProgressBar(currentDay: currentDay),
                  const SizedBox(height: 28),

                  // ── Journey grid OR active workout ───────────────────────
                  if (hasWorkout) ...[
                    _buildAiInsightCard(appState),
                    const SizedBox(height: 20),
                    _buildStatsRow(appState),
                    const SizedBox(height: 24),
                    _buildSectionLabel('Today\'s Exercises'),
                    const SizedBox(height: 12),
                    _buildExerciseList(appState),
                    const SizedBox(height: 24),
                    _buildStartButton(appState),
                  ] else ...[
                    _buildJourneyGrid(currentDay, appState),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── AI Insight Card ───────────────────────────────────────────────────────
  Widget _buildAiInsightCard(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0040CC), Color(0xFF0055FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_awesome,
                    color: Colors.white, size: 16),
              ),
              const SizedBox(width: 10),
              const Text('AI Insight',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            appState.aiInsightText ?? 'Plan generated — let\'s push it!',
            style: const TextStyle(
                color: Colors.white, fontSize: 14, height: 1.6),
          ),
        ],
      ),
    );
  }

  // ── Stats Row ─────────────────────────────────────────────────────────────
  Widget _buildStatsRow(AppState appState) {
    final count = appState.currentExercises.length;
    
    // Calculate realistic estimated time based on actual sets, reps, and rests
    int totalEstSec = 0;
    for (var ex in appState.currentExercises) {
      final int sets = ex['sets'] ?? 3;
      final String repsStr = ex['reps_or_duration'] ?? '10 reps';
      final int rest = ex['rest_seconds'] ?? 60;

      int workSecPerSet;
      if (repsStr.contains('second')) {
        workSecPerSet = int.tryParse(repsStr.split(' ')[0]) ?? 30;
      } else {
        int reps = int.tryParse(repsStr.split(' ')[0]) ?? 10;
        workSecPerSet = reps * 4; // Assume 4 seconds per rep
      }
      
      // Time for all sets + rest between those sets
      totalEstSec += (sets * workSecPerSet) + ((sets - 1) * rest);
    }
    
    // Add 60s transition time between different exercises
    if (count > 1) {
      totalEstSec += (count - 1) * 60;
    }

    final estMin = (totalEstSec / 60).ceil();
    final avgRest = appState.currentRestDuration?.toInt() ?? 60;

    return Row(
      children: [
        _StatChip('$count', 'Exercises', Icons.list_alt_rounded),
        const SizedBox(width: 10),
        _StatChip('$estMin min', 'Est. Time', Icons.timer_rounded),
        const SizedBox(width: 10),
        _StatChip('${avgRest}s', 'Avg Rest', Icons.self_improvement_rounded),
      ],
    );
  }

  Widget _StatChip(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF0055FF), size: 18),
            const SizedBox(height: 5),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800)),
            Text(label,
                style: const TextStyle(
                    color: Colors.white54, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  // ── Exercise list ─────────────────────────────────────────────────────────
  Widget _buildExerciseList(AppState appState) {
    return Column(
      children: appState.currentExercises.asMap().entries.map((e) {
        final i = e.key;
        final ex = e.value;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(16),
            border:
                Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF0055FF).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text('${i + 1}',
                    style: const TextStyle(
                        color: Color(0xFF4D8EFF),
                        fontWeight: FontWeight.w800,
                        fontSize: 16)),
              ),
            ),
            title: Text(ex['name'] ?? '',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
            subtitle: Text(
              '${ex['sets']} sets · ${ex['reps_or_duration']} · ${ex['target_muscle']}',
              style: const TextStyle(
                  color: Colors.white54, fontSize: 12),
            ),
            trailing: Text(
              '${ex['rest_seconds']}s',
              style: const TextStyle(
                  color: Colors.white38, fontSize: 12),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Start Workout button ──────────────────────────────────────────────────
  Widget _buildStartButton(AppState appState) {
    return ScaleTransition(
      scale: _pulseAnim,
      child: SizedBox(
        width: double.infinity,
        height: 62,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0055FF),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18)),
            elevation: 10,
            shadowColor: const Color(0xFF0055FF).withOpacity(0.5),
          ),
          onPressed: () {
            HapticFeedback.heavyImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const WorkoutScreen()),
            );
          },
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.play_arrow_rounded, size: 28),
              SizedBox(width: 8),
              Text('Start Workout',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Journey Grid ──────────────────────────────────────────────────────────
  Widget _buildJourneyGrid(int currentDay, AppState appState) {
    const int totalDays = 28;
    const int daysPerWeek = 7;
    final int weeksCount = (totalDays / daysPerWeek).ceil();

    return Column(
      children: List.generate(weeksCount, (weekIdx) {
        final weekNumber = weekIdx + 1;
        final weekStart = weekIdx * daysPerWeek + 1;
        final weekEnd = (weekStart + daysPerWeek - 1).clamp(1, totalDays);

        // Is this week active, completed, or locked?
        final isWeekCompleted = currentDay > weekEnd;
        final isWeekActive = currentDay >= weekStart && currentDay <= weekEnd;
        final isWeekLocked = currentDay < weekStart;

        return _WeekBlock(
          weekNumber: weekNumber,
          weekStart: weekStart,
          weekEnd: weekEnd,
          currentDay: currentDay,
          isCompleted: isWeekCompleted,
          isActive: isWeekActive,
          isLocked: isWeekLocked,
          onDayTap: (day) {
            if (day == currentDay) {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CheckInScreen()),
              );
            }
          },
        );
      }),
    );
  }

  Widget _buildSectionLabel(String label) => Text(label,
      style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700));
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Banner
// ─────────────────────────────────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final String greeting;
  final String userName;
  final int currentDay;

  const _HeroBanner({
    required this.greeting,
    required this.userName,
    required this.currentDay,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background image with fallback gradient
        Image.asset(
          'assets/images/hero_workout.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D1535), Color(0xFF0A0E1A)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        // Gradient overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(0.6),
                const Color(0xFF0A0E1A),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        // Content
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(greeting,
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(userName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0055FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'DAY $currentDay',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Week ${((currentDay - 1) ~/ 7) + 1}',
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Weekly Progress Bar
// ─────────────────────────────────────────────────────────────────────────────
class _WeeklyProgressBar extends StatelessWidget {
  final int currentDay;
  const _WeeklyProgressBar({required this.currentDay});

  @override
  Widget build(BuildContext context) {
    final week = ((currentDay - 1) ~/ 7) + 1;
    final dayInWeek = ((currentDay - 1) % 7) + 1;
    final progress = dayInWeek / 7;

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
            children: [
              Text('Week $week Progress',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
              Text('$dayInWeek / 7 days',
                  style: const TextStyle(
                      color: Color(0xFF4D8EFF),
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(7, (i) {
              final dayNum = (week - 1) * 7 + i + 1;
              final isDone = currentDay > dayNum;
              final isCurrent = currentDay == dayNum;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 8,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: isDone
                        ? const Color(0xFF0055FF)
                        : isCurrent
                            ? const Color(0xFF4D8EFF).withOpacity(0.5)
                            : Colors.white12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Week Block — shows 7 day circles, locked/unlocked/complete state
// ─────────────────────────────────────────────────────────────────────────────
class _WeekBlock extends StatelessWidget {
  final int weekNumber;
  final int weekStart;
  final int weekEnd;
  final int currentDay;
  final bool isCompleted;
  final bool isActive;
  final bool isLocked;
  final ValueChanged<int> onDayTap;

  const _WeekBlock({
    required this.weekNumber,
    required this.weekStart,
    required this.weekEnd,
    required this.currentDay,
    required this.isCompleted,
    required this.isActive,
    required this.isLocked,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive
              ? const Color(0xFF0055FF).withOpacity(0.4)
              : Colors.white.withOpacity(0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Week header
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFF00C853).withOpacity(0.2)
                      : isActive
                          ? const Color(0xFF0055FF).withOpacity(0.2)
                          : Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check_rounded,
                          color: Color(0xFF00C853), size: 16)
                      : isLocked
                          ? const Icon(Icons.lock_rounded,
                              color: Colors.white24, size: 14)
                          : Icon(
                              Icons.radio_button_checked_rounded,
                              color: const Color(0xFF0055FF),
                              size: 14,
                            ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Week $weekNumber',
                style: TextStyle(
                  color: isLocked ? Colors.white38 : Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C853).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Done',
                      style: TextStyle(
                          color: Color(0xFF00C853),
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                )
              else if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0055FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Active',
                      style: TextStyle(
                          color: Color(0xFF4D8EFF),
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Day circles row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              weekEnd - weekStart + 1,
              (i) {
                final dayNum = weekStart + i;
                final isDone = currentDay > dayNum;
                final isCurrent = currentDay == dayNum;
                final isLockedDay = isLocked || currentDay < dayNum;

                return GestureDetector(
                  onTap: isLockedDay ? null : () => onDayTap(dayNum),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isDone
                              ? const Color(0xFF0055FF)
                              : isCurrent
                                  ? const Color(0xFF0055FF).withOpacity(0.25)
                                  : Colors.white.withOpacity(0.04),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isCurrent
                                ? const Color(0xFF0055FF)
                                : isDone
                                    ? Colors.transparent
                                    : Colors.white.withOpacity(0.1),
                            width: isCurrent ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: isDone
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 16)
                              : isLockedDay
                                  ? const Icon(Icons.lock_rounded,
                                      color: Colors.white24, size: 14)
                                  : Text(
                                      '$dayNum',
                                      style: TextStyle(
                                        color: isCurrent
                                            ? const Color(0xFF4D8EFF)
                                            : Colors.white38,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _dayLabel(i),
                        style: TextStyle(
                          color: isLockedDay
                              ? Colors.white24
                              : isCurrent
                                  ? Colors.white70
                                  : Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _dayLabel(int i) {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return labels[i % 7];
  }
}
