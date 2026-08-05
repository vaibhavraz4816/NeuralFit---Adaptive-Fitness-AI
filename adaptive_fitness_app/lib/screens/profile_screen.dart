import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_state.dart';
import 'onboarding_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
                  children: [
                    // ── Avatar & Name ──────────────────────────────────────
                    _buildProfileHeader(appState, completedDays),
                    const SizedBox(height: 28),

                    // ── Stats Row ──────────────────────────────────────────
                    _buildStatsRow(completedDays, appState),
                    const SizedBox(height: 28),

                    // ── Settings Sections ──────────────────────────────────
                    _buildSection('Account', [
                      _SettingsTile(
                        icon: Icons.person_outline_rounded,
                        label: 'Profile name',
                        value: appState.userName,
                        onTap: () {},
                      ),
                      _SettingsTile(
                        icon: Icons.fitness_center,
                        label: 'AI model status',
                        value: 'Active',
                        valueColor: const Color(0xFF00E676),
                        onTap: () {},
                      ),
                    ]),
                    const SizedBox(height: 16),
                    _buildSection('Preferences', [
                      _SettingsTile(
                        icon: Icons.notifications_outlined,
                        label: 'Workout reminders',
                        value: 'On',
                        onTap: () {},
                      ),
                      _SettingsTile(
                        icon: Icons.vibration_rounded,
                        label: 'Haptic feedback',
                        value: 'On',
                        onTap: () {},
                      ),
                    ]),
                    const SizedBox(height: 16),
                    _buildSection('About', [
                      _SettingsTile(
                        icon: Icons.info_outline_rounded,
                        label: 'Version',
                        value: '1.0.0',
                        onTap: () {},
                      ),
                      _SettingsTile(
                        icon: Icons.psychology_rounded,
                        label: 'AI Engine',
                        value: 'PPO v2',
                        onTap: () {},
                      ),
                    ]),
                    const SizedBox(height: 28),

                    // ── Reset Button ───────────────────────────────────────
                    _buildResetButton(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(AppState appState, int completedDays) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0055FF), Color(0xFF0033CC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              appState.userName.isNotEmpty
                  ? appState.userName[0].toUpperCase()
                  : 'A',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          appState.userName,
          style: const TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'NeuralFit Athlete',
          style: TextStyle(color: Colors.white54, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildStatsRow(int completedDays, AppState appState) {
    return Row(
      children: [
        _StatBox(value: '$completedDays', label: 'Workouts'),
        _StatDivider(),
        _StatBox(value: '${appState.currentDay}', label: 'Current Day'),
        _StatDivider(),
        _StatBox(
          value: appState.currentTargetIntensity != null
              ? appState.currentTargetIntensity!.toStringAsFixed(1)
              : '--',
          label: 'Last AI\nIntensity',
        ),
      ],
    );
  }

  Widget _buildSection(String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Column(
            children: tiles.asMap().entries.map((e) {
              final isLast = e.key == tiles.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast)
                    Divider(
                        height: 1,
                        color: Colors.white.withOpacity(0.06),
                        indent: 52),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildResetButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFFF5252),
          side: const BorderSide(color: Color(0xFFFF5252), width: 1),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        icon: const Icon(Icons.restart_alt_rounded),
        label: const Text('Reset & Start Over',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        onPressed: () => _showResetDialog(context),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Everything?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: const Text(
          'This will delete your profile and all training history. The AI model will need to relearn your preferences from scratch.',
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () async {
              HapticFeedback.heavyImpact();
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const OnboardingScreen()),
                  (_) => false,
                );
              }
            },
            child: const Text('Reset',
                style: TextStyle(
                    color: Color(0xFFFF5252),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  const _StatBox({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 10);
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback onTap;
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF0055FF).withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF4D8EFF), size: 18),
      ),
      title: Text(label,
          style:
              const TextStyle(color: Colors.white70, fontSize: 14)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: TextStyle(
                  color: valueColor ?? Colors.white38,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded,
              color: Colors.white24, size: 18),
        ],
      ),
    );
  }
}
