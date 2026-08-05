import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen>
    with SingleTickerProviderStateMixin {
  int? _selectedRpe;
  late AnimationController _checkController;
  late Animation<double> _checkAnim;

  // RPE scale aligned with backend: -2, -1, 0, 1, 2
  final List<_RpeOption> _options = const [
    _RpeOption(label: 'Too Easy',       emoji: '😴', value: -2, color: Color(0xFF00B0FF)),
    _RpeOption(label: 'A Little Easy',  emoji: '🙂', value: -1, color: Color(0xFF00E676)),
    _RpeOption(label: 'Just Right',     emoji: '💪', value: 0,  color: Color(0xFF0055FF)),
    _RpeOption(label: 'A Little Hard',  emoji: '😅', value: 1,  color: Color(0xFFFFB300)),
    _RpeOption(label: 'Too Hard',       emoji: '🥵', value: 2,  color: Color(0xFFFF5252)),
  ];

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _checkAnim = CurvedAnimation(
        parent: _checkController, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Header ────────────────────────────────────────────────
              const Text(
                'Workout Complete!',
                style: TextStyle(
                    color: Color(0xFF00E676),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5),
              ),
              const SizedBox(height: 12),
              const Text(
                'How did that feel?',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Your rating teaches the AI to personalise tomorrow\'s workout.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 40),

              // ── RPE Options ───────────────────────────────────────────
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _options.map((opt) {
                    final isSelected = _selectedRpe == opt.value;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedRpe = opt.value);
                        _checkController.forward(from: 0);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? opt.color.withOpacity(0.2)
                              : const Color(0xFF111827),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? opt.color
                                : Colors.white.withOpacity(0.08),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Emoji and SizedBox removed here
                            Expanded(
                              child: Text(
                                opt.label,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,
                                  fontSize: 17,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (isSelected)
                              ScaleTransition(
                                scale: _checkAnim,
                                child: Icon(Icons.check_circle_rounded,
                                    color: opt.color, size: 24),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // ── Submit Button ─────────────────────────────────────────
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedRpe != null
                        ? const Color(0xFF0055FF)
                        : Colors.white12,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: (_selectedRpe == null || appState.isLoading)
                      ? null
                      : () async {
                          HapticFeedback.heavyImpact();
                          final success =
                              await appState.submitFeedback(_selectedRpe!);
                          if (success && mounted) {
                            Navigator.of(context)
                                .popUntil((route) => route.isFirst);
                          }
                        },
                  child: appState.isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text('Save & Update AI',
                                style: TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w700)),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RpeOption {
  final String label;
  final String emoji;
  final int value;
  final Color color;
  const _RpeOption({
    required this.label,
    required this.emoji,
    required this.value,
    required this.color,
  });
}
