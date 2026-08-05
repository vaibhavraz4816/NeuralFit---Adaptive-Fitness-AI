import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'generating_plan_screen.dart';
import '../widgets/weight_picker.dart'; 


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 6;

  // Survey data
  final TextEditingController _nameController = TextEditingController();
  String _gender     = 'Male';
  String _goal       = 'Build Muscle';
  String _experience = 'Beginner';
  String _equipment  = 'No Equipment (Bodyweight)';
  String _focusArea  = 'Full Body';
  double _weight     = 70.0;
  double _height     = 170.0;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    HapticFeedback.lightImpact();
    if (_currentPage < _totalPages - 1) {
      _fadeCtrl.reset();
      _pageController.nextPage(
          duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
      _fadeCtrl.forward();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => GeneratingPlanScreen(
            name:      _nameController.text.trim().isEmpty ? 'Athlete' : _nameController.text.trim(),
            gender:    _gender,
            goal:      _goal,
            experience: _experience,
            equipment: _equipment,
            focusArea: _focusArea,
            weight:    _weight,
            height:    _height,
          ),
        ),
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0A0E1A), Color(0xFF0D1535)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Top Bar ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 20, 0),
                  child: Row(
                    children: [
                      if (_currentPage > 0)
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_rounded,
                              color: Colors.white70, size: 20),
                          onPressed: _prevPage,
                        )
                      else
                        const SizedBox(width: 48),
                      Expanded(
                        child: _StepProgressBar(
                          current: _currentPage,
                          total: _totalPages,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                // ── Pages ────────────────────────────────────────────────
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (p) => setState(() => _currentPage = p),
                    children: [
                      _buildNamePage(),
                      _buildGoalPage(),
                      _buildExperiencePage(),
                      _buildEquipmentPage(),
                      _buildFocusAreaPage(),
                      _buildBodyStatsPage(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Page 1: Name ──────────────────────────────────────────────────────────
  Widget _buildNamePage() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Welcome to', style: TextStyle(color: Colors.white54, fontSize: 16)),
            const SizedBox(height: 4),
            ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                colors: [Color(0xFF4D8EFF), Color(0xFF00E5FF)],
              ).createShader(r),
              child: const Text('NeuralFit',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1)),
            ),
            const SizedBox(height: 8),
            const Text('Your AI personal trainer.\nLet\'s build your profile.',
                style: TextStyle(color: Colors.white54, fontSize: 16, height: 1.5)),
            const SizedBox(height: 40),
            const Text('What\'s your name?',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            _DarkTextField(
              controller: _nameController,
              hint: 'Enter your name',
              icon: Icons.person_rounded,
            ),
            const SizedBox(height: 32),
            const Text('What\'s your gender?',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _GenderCard(
                    label: 'Male',
                    emoji: '♂',
                    isSelected: _gender == 'Male',
                    onTap: () => setState(() => _gender = 'Male'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GenderCard(
                    label: 'Female',
                    emoji: '♀',
                    isSelected: _gender == 'Female',
                    onTap: () => setState(() => _gender = 'Female'),
                  ),
                ),
              ],
            ),
            const Spacer(),
            _NextButton(
              label: 'Continue',
              onPressed: () {
                if (_nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Please enter your name'),
                      backgroundColor: const Color(0xFFFF5252),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                } else {
                  _nextPage();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Page 2: Goal (with real photos like competitor) ────────────────────────
  Widget _buildGoalPage() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('What\'s your main', style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Goal?',
              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('We\'ll personalise every workout around this.',
              style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 28),
          // Goal cards with photo backgrounds
          _GoalCard(
            label: 'Lose Weight',
            subtitle: 'Burn fat, boost cardio',
            imagePath: 'assets/images/goal_lose_weight.jpg',
            gradient: const [Color(0xFF0D47A1), Color(0xFF1565C0)],
            isSelected: _goal == 'Lose Weight',
            onTap: () { setState(() => _goal = 'Lose Weight'); },
          ),
          const SizedBox(height: 12),
          _GoalCard(
            label: 'Build Muscle',
            subtitle: 'Get stronger, build size',
            imagePath: 'assets/images/goal_build_muscle.jpg',
            gradient: const [Color(0xFF1A237E), Color(0xFF283593)],
            isSelected: _goal == 'Build Muscle',
            onTap: () { setState(() => _goal = 'Build Muscle'); },
          ),
          const SizedBox(height: 12),
          _GoalCard(
            label: 'Keep Fit',
            subtitle: 'Stay active, feel great',
            imagePath: 'assets/images/goal_keep_fit.jpg',
            gradient: const [Color(0xFF004D40), Color(0xFF00695C)],
            isSelected: _goal == 'Keep Fit',
            onTap: () { setState(() => _goal = 'Keep Fit'); },
          ),
          const Spacer(),
          _NextButton(label: 'Continue', onPressed: _nextPage),
        ],
      ),
    );
  }

  // ── Page 3: Experience ─────────────────────────────────────────────────────
  Widget _buildExperiencePage() {
    final options = [
      _LevelOption('Beginner', 'Less than 1 year', Icons.emoji_nature_rounded, const Color(0xFF00C853)),
      _LevelOption('Intermediate', '1–3 years', Icons.bolt_rounded, const Color(0xFFFFB300)),
      _LevelOption('Advanced', '3+ years', Icons.local_fire_department_rounded, const Color(0xFFFF5252)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your fitness', style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Experience',
              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('The AI calibrates intensity to your level.',
              style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 32),
          ...options.map((opt) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _LevelCard(
              option: opt,
              isSelected: _experience == opt.label,
              onTap: () => setState(() => _experience = opt.label),
            ),
          )),
          const Spacer(),
          _NextButton(label: 'Continue', onPressed: _nextPage),
        ],
      ),
    );
  }

  // ── Page 4: Equipment ──────────────────────────────────────────────────────
  Widget _buildEquipmentPage() {
    final options = [
      _EquipOption('No Equipment (Bodyweight)', 'Train anywhere, no gym needed', Icons.accessibility_new_rounded),
      _EquipOption('Dumbbells', 'Home gym with basic weights', Icons.fitness_center),
      _EquipOption('Full Gym', 'Access to all machines', Icons.sports_gymnastics),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Available', style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Equipment',
              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('We\'ll filter exercises to what you have.',
              style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 32),
          ...options.map((opt) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _OptionTile(
              icon: opt.icon,
              label: opt.label,
              subtitle: opt.subtitle,
              isSelected: _equipment == opt.label,
              onTap: () => setState(() => _equipment = opt.label),
            ),
          )),
          const Spacer(),
          _NextButton(label: 'Continue', onPressed: _nextPage),
        ],
      ),
    );
  }

  // ── Page 5: Focus Area ─────────────────────────────────────────────────────
  Widget _buildFocusAreaPage() {
    final areas = [
      _FocusArea('Full Body',   Icons.accessibility_new_rounded, const Color(0xFF0055FF)),
      _FocusArea('Upper Body',  Icons.sports_handball_rounded,   const Color(0xFF7C4DFF)),
      _FocusArea('Lower Body',  Icons.directions_run_rounded,    const Color(0xFF00C853)),
      _FocusArea('Core',        Icons.self_improvement_rounded,  const Color(0xFFFF6D00)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Primary', style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Focus Area',
              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Which area do you want to prioritise?',
              style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 32),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            physics: const NeverScrollableScrollPhysics(),
            children: areas.map((a) => _FocusCard(
              area: a,
              isSelected: _focusArea == a.label,
              onTap: () => setState(() => _focusArea = a.label),
            )).toList(),
          ),
          const Spacer(),
          _NextButton(label: 'Continue', onPressed: _nextPage),
        ],
      ),
    );
  }

  // ── Page 6: Body Stats ─────────────────────────────────────────────────────
  Widget _buildBodyStatsPage() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Almost done!', style: TextStyle(color: Color(0xFF00E676), fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 8),
          const Text('Body Stats',
              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Helps the AI calculate your correct training load.',
              style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 36),
          
          // Wrap the pickers in an Expanded + SingleChildScrollView
          // so the user can scroll if the screen is too small
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Weight
                  _buildStatSection(
                    label: 'Weight',
                    value: '${_weight.toInt()} kg',
                    icon: Icons.monitor_weight_outlined,
                    child: WeightPicker(
                      initialKg: _weight,
                      onChanged: (newWeightKg) => setState(() => _weight = newWeightKg),
                    ),
                  ),
                  const SizedBox(height: 28),
                  
                  // Height
                  _buildStatSection(
                    label: 'Height',
                    value: '${_height.toInt()} cm',
                    icon: Icons.height_rounded,
                    child: HeightPicker(
                      initialCm: _height,
                      onChanged: (newHeightCm) => setState(() => _height = newHeightCm),
                    ),
                  ),
                  const SizedBox(height: 20), // Extra padding at the bottom of the scroll
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          // Spacer() is removed, button stays pinned to the bottom
          _NextButton(label: 'Build My AI Plan', onPressed: _nextPage),
        ],
      ),
    );
  }

  Widget _buildStatSection({
    required String label,
    required String value,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF4D8EFF), size: 18),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(value,
                  style: const TextStyle(
                      color: Color(0xFF4D8EFF), fontSize: 22, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _StepProgressBar extends StatelessWidget {
  final int current;
  final int total;
  const _StepProgressBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i <= current;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: 3,
            decoration: BoxDecoration(
              color: active ? const Color(0xFF0055FF) : Colors.white12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

class _NextButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _NextButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0055FF),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,
          shadowColor: const Color(0xFF0055FF).withOpacity(0.4),
        ),
        onPressed: () {
          HapticFeedback.mediumImpact();
          onPressed();
        },
        child: Text(label,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _DarkTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  const _DarkTextField({required this.controller, required this.hint, required this.icon});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: const Color(0xFF4D8EFF), size: 20),
        filled: true,
        fillColor: const Color(0xFF111827),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF0055FF), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      ),
    );
  }
}

class _DarkSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  const _DarkSlider({required this.value, required this.min, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 4,
        thumbColor: const Color(0xFF0055FF),
        activeTrackColor: const Color(0xFF0055FF),
        inactiveTrackColor: Colors.white12,
        overlayColor: const Color(0xFF0055FF).withOpacity(0.15),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
      child: Slider(
        value: value,
        min: min,
        max: max,
        divisions: (max - min).toInt(),
        onChanged: onChanged,
      ),
    );
  }
}

// ── Goal Card with real photo background ─────────────────────────────────────
class _GoalCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final String imagePath;
  final List<Color> gradient;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.label,
    required this.subtitle,
    required this.imagePath,
    required this.gradient,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFF0055FF) : Colors.white.withOpacity(0.08),
            width: isSelected ? 2 : 1,
          ),
          // Try to load photo, fall back to gradient
          image: DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover,
            onError: (_, __) {},  // silent fail → gradient shows
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(isSelected ? 0.3 : 0.55),
              BlendMode.darken,
            ),
          ),
          gradient: LinearGradient(
            colors: gradient.map((c) => c.withOpacity(isSelected ? 0.9 : 0.7)).toList(),
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.7), fontSize: 13)),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0055FF) : Colors.white24,
                  shape: BoxShape.circle,
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;
  const _GenderCard({required this.label, required this.emoji, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 72,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0055FF).withOpacity(0.2) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF0055FF) : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24, color: Colors.white)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white60,
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _LevelOption {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  const _LevelOption(this.label, this.subtitle, this.icon, this.color);
}

class _LevelCard extends StatelessWidget {
  final _LevelOption option;
  final bool isSelected;
  final VoidCallback onTap;
  const _LevelCard({required this.option, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? option.color.withOpacity(0.15) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? option.color : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: option.color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(option.icon, color: option.color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.label,
                      style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  Text(option.subtitle,
                      style: const TextStyle(color: Colors.white38, fontSize: 13)),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: option.color, size: 22),
          ],
        ),
      ),
    );
  }
}

class _EquipOption {
  final String label;
  final String subtitle;
  final IconData icon;
  const _EquipOption(this.label, this.subtitle, this.icon);
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  const _OptionTile({required this.icon, required this.label, required this.subtitle, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0055FF).withOpacity(0.15) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF0055FF) : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF0055FF).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF4D8EFF), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: Color(0xFF0055FF), size: 22),
          ],
        ),
      ),
    );
  }
}

class _FocusArea {
  final String label;
  final IconData icon;
  final Color color;
  const _FocusArea(this.label, this.icon, this.color);
}

class _FocusCard extends StatelessWidget {
  final _FocusArea area;
  final bool isSelected;
  final VoidCallback onTap;
  const _FocusCard({required this.area, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? area.color.withOpacity(0.2) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? area.color : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(area.icon, color: isSelected ? area.color : Colors.white38, size: 32),
            const SizedBox(height: 8),
            Text(area.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white54,
                    fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
