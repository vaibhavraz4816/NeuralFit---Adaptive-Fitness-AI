import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ── Data model ────────────────────────────────────────────────────────────────
class ExerciseInfo {
  final String name;
  final String muscle;
  final String difficulty;
  final String equipment;
  final String type;          // 'reps' | 'timed'
  final IconData muscleIcon;
  final Color accentColor;
  final List<String> steps;
  final List<String> tips;
  final List<String> mistakes;
  final String breathing;

  const ExerciseInfo({
    required this.name,
    required this.muscle,
    required this.difficulty,
    required this.equipment,
    required this.type,
    required this.muscleIcon,
    required this.accentColor,
    required this.steps,
    required this.tips,
    required this.mistakes,
    required this.breathing,
  });
}

// ── The Ultimate Knowledge Base ───────────────────────────────────────────────
const List<ExerciseInfo> kExercises = [
  // ── Original Exercises ──
  ExerciseInfo(
    name: 'Bodyweight Squats',
    muscle: 'Legs',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.directions_run,
    accentColor: Color(0xFF00C853),
    steps: [
      'Stand with feet shoulder-width apart, toes slightly turned out.',
      'Keep your chest tall and brace your core tight.',
      'Push your hips back and bend your knees, lowering until thighs are parallel to the floor.',
      'Keep your knees tracking over your toes — do not let them cave inward.',
      'Drive through your heels to return to standing.',
      'Squeeze your glutes at the top of the movement.',
    ],
    tips: [
      'Keep weight in your heels, not your toes.',
      'Look forward — not down — to keep a neutral spine.',
      'Go as deep as your mobility allows without rounding your lower back.',
    ],
    mistakes: [
      'Knees caving inward (valgus collapse) — push knees out.',
      'Heels lifting off the floor — work on ankle mobility.',
      'Rounding the lower back — brace your core before descending.',
    ],
    breathing: 'Inhale as you lower down. Exhale forcefully as you drive back up.',
  ),
  ExerciseInfo(
    name: 'Push-ups',
    muscle: 'Chest',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.fitness_center,
    accentColor: Color(0xFF0055FF),
    steps: [
      'Place hands slightly wider than shoulder-width, fingers pointing forward.',
      'Extend legs behind you, forming a straight line from head to heels.',
      'Brace your core and squeeze your glutes — do not let hips sag.',
      'Lower your chest to the floor by bending your elbows at a 45° angle to your body.',
      'Stop just before your chest touches the ground.',
      'Press through your palms to return to the start position.',
    ],
    tips: [
      'Keep elbows at 45° — not flared out at 90°.',
      'Your body should move as one rigid unit.',
      'Look at a spot on the floor about 30cm ahead to keep your neck neutral.',
    ],
    mistakes: [
      'Hips sagging — engage your core and glutes throughout.',
      'Elbows flaring wide — tuck them toward your ribs.',
      'Partial range of motion — lower fully for maximum chest activation.',
    ],
    breathing: 'Inhale as you lower. Exhale as you press back up.',
  ),
  ExerciseInfo(
    name: 'Plank Hold',
    muscle: 'Core',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'timed',
    muscleIcon: Icons.self_improvement,
    accentColor: Color(0xFFFF6D00),
    steps: [
      'Place forearms on the floor with elbows directly under your shoulders.',
      'Extend legs behind you, resting on the balls of your feet.',
      'Form a straight line from your head to your heels.',
      'Brace your core as if someone is about to punch you.',
      'Keep your hips level — not raised or sagging.',
      'Hold for the prescribed duration, breathing steadily.',
    ],
    tips: [
      'Push the floor away with your forearms to activate your shoulders.',
      'Squeeze your glutes — this stabilises your lower back.',
      'If you feel pain in your lower back, your hips are likely too low.',
    ],
    mistakes: [
      'Hips piking up — lower them to form a straight line.',
      'Holding your breath — maintain steady breathing throughout.',
      'Looking up — keep neck neutral, eyes on the floor.',
    ],
    breathing: 'Breathe slowly and steadily through the nose throughout the hold.',
  ),
  ExerciseInfo(
    name: 'Lunges',
    muscle: 'Legs',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.directions_walk,
    accentColor: Color(0xFF00C853),
    steps: [
      'Stand tall with feet hip-width apart.',
      'Step forward with one foot — about two feet in front of you.',
      'Lower your back knee toward the ground, keeping your torso upright.',
      'Front thigh should be parallel to the floor, knee over ankle.',
      'Push through your front heel to return to standing.',
      'Alternate legs for each rep.',
    ],
    tips: [
      'Keep your torso upright — do not lean forward.',
      'Take a large enough step so your front knee stays over your ankle.',
      'Land softly on each step to protect your joints.',
    ],
    mistakes: [
      'Front knee going past the toes — take a longer step.',
      'Torso leaning forward — engage your core and stay tall.',
      'Back knee slamming the floor — control the descent.',
    ],
    breathing: 'Inhale as you step and lower. Exhale as you push back up.',
  ),
  ExerciseInfo(
    name: 'Pike Push-ups',
    muscle: 'Shoulders',
    difficulty: 'Intermediate',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.fitness_center,
    accentColor: Color(0xFF7C4DFF),
    steps: [
      'Start in a downward dog position — hips raised, body forming an inverted V.',
      'Place hands shoulder-width apart, fingers spread wide.',
      'Bend your elbows, lowering the top of your head toward the floor.',
      'Keep your elbows pointing slightly back, not flared.',
      'Lower until your head nearly touches the ground.',
      'Press through your palms to return to the starting position.',
    ],
    tips: [
      'The higher your hips, the more shoulder-focused the exercise.',
      'Keep your core braced to protect your lower back.',
      'Progress toward handstand push-ups by elevating your feet.',
    ],
    mistakes: [
      'Elbows flaring outward — keep them tracking back.',
      'Hips dropping — maintain the inverted V throughout.',
      'Not going deep enough — aim to bring your head to the floor.',
    ],
    breathing: 'Inhale on the way down. Exhale powerfully on the way up.',
  ),
  ExerciseInfo(
    name: 'Mountain Climbers',
    muscle: 'Core',
    difficulty: 'Intermediate',
    equipment: 'None',
    type: 'timed',
    muscleIcon: Icons.terrain,
    accentColor: Color(0xFFFF5252),
    steps: [
      'Start in a high push-up position with hands under shoulders.',
      'Brace your core — your body should form a straight line.',
      'Drive your right knee toward your chest.',
      'Quickly switch legs, driving your left knee in as the right returns.',
      'Continue alternating at a controlled or fast pace.',
      'Keep your hips level — do not let them rise or fall.',
    ],
    tips: [
      'Faster pace = more cardio. Slower pace = more core tension.',
      'Keep wrists directly under your shoulders throughout.',
      'Breathe rhythmically — do not hold your breath.',
    ],
    mistakes: [
      'Hips rising into the air — keep them level.',
      'Shuffling feet instead of driving knees — use full hip flexion.',
      'Losing core tension — this puts stress on your lower back.',
    ],
    breathing: 'Exhale with each knee drive. Breathe rhythmically throughout.',
  ),
  ExerciseInfo(
    name: 'Glute Bridges',
    muscle: 'Glutes',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.airline_seat_flat,
    accentColor: Color(0xFFFF6D00),
    steps: [
      'Lie on your back with knees bent, feet flat on the floor, hip-width apart.',
      'Place arms by your sides, palms facing down.',
      'Brace your core and press your lower back into the floor.',
      'Drive through your heels to lift your hips toward the ceiling.',
      'Squeeze your glutes hard at the top — your body should form a straight line.',
      'Lower slowly back to the floor and repeat.',
    ],
    tips: [
      'Focus on squeezing your glutes at the top, not just lifting your hips.',
      'Keep your feet close enough to your body to feel tension in your glutes.',
      'Pause for 2 seconds at the top for maximum activation.',
    ],
    mistakes: [
      'Hyperextending the lower back — stop when hips are in line with your torso.',
      'Pushing through the toes instead of heels.',
      'Not squeezing the glutes at the top — this is the whole point.',
    ],
    breathing: 'Exhale as you lift your hips. Inhale as you lower them.',
  ),
  ExerciseInfo(
    name: 'Tricep Dips',
    muscle: 'Arms',
    difficulty: 'Intermediate',
    equipment: 'Chair',
    type: 'reps',
    muscleIcon: Icons.fitness_center,
    accentColor: Color(0xFF0055FF),
    steps: [
      'Sit on the edge of a sturdy chair, hands gripping the edge beside your hips.',
      'Slide your hips off the chair, supporting your weight on your hands.',
      'Extend your legs out in front of you for more difficulty.',
      'Lower your body by bending your elbows to about 90°.',
      'Keep your elbows pointing straight back — not outward.',
      'Press through your palms to return to the starting position.',
    ],
    tips: [
      'Keep your back close to the chair throughout.',
      'Bent knees = easier. Straight legs = harder.',
      'Avoid shrugging your shoulders up toward your ears.',
    ],
    mistakes: [
      'Elbows flaring out — keep them pointing straight back.',
      'Lowering too far — stop when upper arms are parallel to the floor.',
      'Using momentum — control both the down and up phases.',
    ],
    breathing: 'Inhale as you lower. Exhale as you press back up.',
  ),

  // ── From Pubspec YAML ──
  ExerciseInfo(
    name: 'Jumping Jacks',
    muscle: 'Full Body',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.bolt_rounded,
    accentColor: Color(0xFF00E676),
    steps: [
      'Stand with feet together and arms at your sides.',
      'Jump both feet out to the sides while simultaneously raising both arms overhead.',
      'Land softly on the balls of your feet.',
      'Jump again to bring your feet back together and arms down.',
    ],
    tips: ['Keep a slight bend in your knees to absorb the impact.'],
    mistakes: ['Landing flat-footed, which jars the joints.'],
    breathing: 'Breathe naturally and rhythmically.',
  ),
  ExerciseInfo(
    name: 'Burpees',
    muscle: 'Full Body',
    difficulty: 'Advanced',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.local_fire_department_rounded,
    accentColor: Color(0xFFFF5252),
    steps: [
      'Stand with feet hip-width apart.',
      'Drop into a squat and place your hands on the floor.',
      'Jump your feet back into a high plank position.',
      'Perform one push-up (optional for beginners).',
      'Jump your feet forward back to the squat position.',
      'Explode upwards into a jump with hands overhead.',
    ],
    tips: ['Pace yourself; this is a highly fatiguing exercise.'],
    mistakes: ['Letting your hips sag when jumping back into the plank.'],
    breathing: 'Exhale as you push up and jump, inhale as you squat.',
  ),
  ExerciseInfo(
    name: 'High Knees',
    muscle: 'Legs',
    difficulty: 'Intermediate',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.directions_run_rounded,
    accentColor: Color(0xFF00C853),
    steps: [
      'Stand tall with feet hip-width apart.',
      'Rapidly drive your right knee up toward your chest.',
      'Quickly switch and drive your left knee up.',
      'Pump your arms in rhythm with your legs, as if sprinting in place.',
    ],
    tips: ['Land lightly on the balls of your feet.'],
    mistakes: ['Leaning backward; keep your torso slightly forward.'],
    breathing: 'Breathe rapidly matching your rhythm.',
  ),
  ExerciseInfo(
    name: 'Diamond Push-ups',
    muscle: 'Arms',
    difficulty: 'Advanced',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.fitness_center,
    accentColor: Color(0xFF7C4DFF),
    steps: [
      'Get into a plank position.',
      'Bring your hands close together under your chest, forming a diamond shape with your index fingers and thumbs.',
      'Lower your chest toward the diamond.',
      'Push back up to the starting position.',
    ],
    tips: ['Keep your elbows tucked tightly against your ribs.'],
    mistakes: ['Flaring the elbows outward.'],
    breathing: 'Inhale lowering, exhale pressing up.',
  ),
  ExerciseInfo(
    name: 'Side Plank',
    muscle: 'Core',
    difficulty: 'Intermediate',
    equipment: 'None',
    type: 'timed',
    muscleIcon: Icons.self_improvement_rounded,
    accentColor: Color(0xFFFF6D00),
    steps: [
      'Lie on your side, propped up on your forearm with your elbow directly under your shoulder.',
      'Stack your feet one on top of the other.',
      'Lift your hips so your body forms a straight line from head to heels.',
      'Hold this position rigidly.',
    ],
    tips: ['Squeeze your glutes to help stabilize your hips.'],
    mistakes: ['Letting the hips droop toward the floor.'],
    breathing: 'Breathe steadily; do not hold your breath.',
  ),
  ExerciseInfo(
    name: 'Bicycle Crunches',
    muscle: 'Core',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.sports_gymnastics_rounded,
    accentColor: Color(0xFFFF6D00),
    steps: [
      'Lie on your back with hands gently resting behind your ears.',
      'Lift your legs, keeping your knees bent at 90 degrees.',
      'Bring your right elbow toward your left knee while extending your right leg straight out.',
      'Switch sides in a pedaling motion.',
    ],
    tips: ['Twist from your core, not your neck.'],
    mistakes: ['Pulling on your head with your hands.'],
    breathing: 'Exhale with each twist.',
  ),
  ExerciseInfo(
    name: 'Russian Twists',
    muscle: 'Core',
    difficulty: 'Intermediate',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.rotate_right_rounded,
    accentColor: Color(0xFFFF6D00),
    steps: [
      'Sit on the floor with your knees bent and feet slightly lifted off the ground.',
      'Lean back slightly so your torso and thighs form a V-shape.',
      'Clasp your hands in front of your chest.',
      'Twist your torso to the right, bringing your hands toward the floor.',
      'Twist to the left, keeping your core engaged.',
    ],
    tips: ['Follow your hands with your eyes to ensure full torso rotation.'],
    mistakes: ['Only moving the arms while the torso stays still.'],
    breathing: 'Exhale on each twist.',
  ),
  ExerciseInfo(
    name: 'Jump Squats',
    muscle: 'Legs',
    difficulty: 'Intermediate',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.arrow_upward_rounded,
    accentColor: Color(0xFFFF5252),
    steps: [
      'Stand with feet shoulder-width apart.',
      'Lower into a standard squat.',
      'Explosively jump straight up as high as you can.',
      'Land softly on the balls of your feet and immediately transition into the next squat.',
    ],
    tips: ['Use your arms to generate upward momentum.'],
    mistakes: ['Landing stiff-legged.'],
    breathing: 'Inhale squatting, exhale powerfully as you jump.',
  ),
  ExerciseInfo(
    name: 'Bulgarian Split Squats',
    muscle: 'Legs',
    difficulty: 'Advanced',
    equipment: 'Chair',
    type: 'reps',
    muscleIcon: Icons.accessible_forward_rounded,
    accentColor: Color(0xFF00C853),
    steps: [
      'Stand a couple of feet in front of a bench or chair, facing away from it.',
      'Place the top of one foot onto the bench behind you.',
      'Lower your hips until your front thigh is parallel to the floor.',
      'Drive through your front heel to return to standing.',
    ],
    tips: ['Keep your torso upright and focus on dropping the back knee straight down.'],
    mistakes: ['Letting the front knee collapse inward.'],
    breathing: 'Inhale lowering, exhale driving up.',
  ),
  ExerciseInfo(
    name: 'Reverse Lunges',
    muscle: 'Legs',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.directions_walk_rounded,
    accentColor: Color(0xFF00C853),
    steps: [
      'Stand tall with feet together.',
      'Take a large step backward with your right foot.',
      'Lower your hips until both knees are bent at a 90-degree angle.',
      'Push off your back foot to return to the starting position.',
    ],
    tips: ['Reverse lunges are generally easier on the knees than forward lunges.'],
    mistakes: ['Stepping backward like you are on a tightrope (step slightly outward for balance).'],
    breathing: 'Inhale stepping back, exhale pushing up.',
  ),
  ExerciseInfo(
    name: 'Calf Raises',
    muscle: 'Legs',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.height_rounded,
    accentColor: Color(0xFF00C853),
    steps: [
      'Stand tall with feet hip-width apart (hold a wall for balance if needed).',
      'Push up onto the balls of your feet, raising your heels as high as possible.',
      'Squeeze your calves hard at the top.',
      'Lower your heels back to the floor slowly.',
    ],
    tips: ['Perform these on a stair edge for a deeper stretch at the bottom.'],
    mistakes: ['Bouncing up and down too quickly without squeezing.'],
    breathing: 'Exhale pressing up, inhale lowering down.',
  ),

  // ── Spotted in User Screenshots ──
  ExerciseInfo(
    name: 'Fire Hydrants',
    muscle: 'Glutes',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.pets_rounded,
    accentColor: Color(0xFFFF6D00),
    steps: [
      'Start on all fours with hands under shoulders and knees under hips.',
      'Keeping your knee bent at 90 degrees, lift your right leg out to the side as high as you can without rotating your torso.',
      'Lower the leg back to the starting position.',
    ],
    tips: ['Keep your core braced so your lower back doesn\'t twist.'],
    mistakes: ['Leaning heavily to the opposite side to get the leg higher.'],
    breathing: 'Exhale lifting the leg, inhale lowering it.',
  ),
  ExerciseInfo(
    name: 'Wall Sit',
    muscle: 'Legs',
    difficulty: 'Intermediate',
    equipment: 'Wall',
    type: 'timed',
    muscleIcon: Icons.chair_alt_rounded,
    accentColor: Color(0xFF00C853),
    steps: [
      'Stand with your back flat against a wall.',
      'Slide down until your thighs are parallel to the floor, knees bent at 90 degrees.',
      'Keep your ankles directly under your knees.',
      'Hold this sitting position rigidly.',
    ],
    tips: ['Press your lower back firmly into the wall.'],
    mistakes: ['Resting your hands on your thighs (keep them flat against the wall).'],
    breathing: 'Breathe steadily throughout the hold.',
  ),
  ExerciseInfo(
    name: 'Sumo Squats',
    muscle: 'Legs',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.fitness_center_rounded,
    accentColor: Color(0xFF00C853),
    steps: [
      'Stand with your feet significantly wider than shoulder-width, toes pointed outward at a 45-degree angle.',
      'Keep your chest up and lower your hips down and back.',
      'Push your knees outward over your toes.',
      'Drive through your heels to stand back up.',
    ],
    tips: ['This variation targets the inner thighs and glutes more than standard squats.'],
    mistakes: ['Letting the knees collapse inward on the way up.'],
    breathing: 'Inhale lowering, exhale driving up.',
  ),
  ExerciseInfo(
    name: 'Bicep Curls',
    muscle: 'Arms',
    difficulty: 'Beginner',
    equipment: 'Dumbbells',
    type: 'reps',
    muscleIcon: Icons.fitness_center,
    accentColor: Color(0xFF0055FF),
    steps: [
      'Stand tall holding a dumbbell in each hand, palms facing forward.',
      'Keep your elbows pinned to your sides.',
      'Curl the weights up toward your shoulders, squeezing your biceps.',
      'Lower the weights slowly back to the starting position.',
    ],
    tips: ['Only your forearms should move.'],
    mistakes: ['Swinging your back to use momentum.'],
    breathing: 'Exhale curling up, inhale lowering down.',
  ),
  ExerciseInfo(
    name: 'Donkey Kicks',
    muscle: 'Glutes',
    difficulty: 'Beginner',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.sports_martial_arts_rounded,
    accentColor: Color(0xFFFF6D00),
    steps: [
      'Start on all fours, hands under shoulders, knees under hips.',
      'Keeping the knee bent at 90 degrees, lift your right heel straight up toward the ceiling.',
      'Squeeze the glute at the top of the movement.',
      'Lower the knee back down without resting it on the floor.',
    ],
    tips: ['Imagine balancing a glass of water on your lower back.'],
    mistakes: ['Arching the lower back drastically at the top.'],
    breathing: 'Exhale kicking up, inhale bringing it down.',
  ),
  ExerciseInfo(
    name: 'Overhead Press',
    muscle: 'Shoulders',
    difficulty: 'Intermediate',
    equipment: 'Dumbbells',
    type: 'reps',
    muscleIcon: Icons.arrow_upward_rounded,
    accentColor: Color(0xFF7C4DFF),
    steps: [
      'Stand tall, holding dumbbells at shoulder height, palms facing forward.',
      'Brace your core and squeeze your glutes.',
      'Press the weights straight up overhead until your arms are fully extended.',
      'Lower the weights back to shoulder height with control.',
    ],
    tips: ['Keep your head neutral; do not push it forward.'],
    mistakes: ['Leaning too far back and using the chest to push.'],
    breathing: 'Exhale pressing up, inhale lowering down.',
  ),
  ExerciseInfo(
    name: 'Inverted Rows',
    muscle: 'Back',
    difficulty: 'Intermediate',
    equipment: 'Bar/Table',
    type: 'reps',
    muscleIcon: Icons.sports_gymnastics_rounded,
    accentColor: Color(0xFF0055FF),
    steps: [
      'Lie under a sturdy low bar or table, grabbing it with an overhand grip wider than shoulder-width.',
      'Keep your body in a straight line with heels on the floor.',
      'Pull your chest up to the bar, squeezing your shoulder blades together.',
      'Lower yourself back down with control.',
    ],
    tips: ['Pull with your back, not your biceps.'],
    mistakes: ['Sagging the hips during the pull.'],
    breathing: 'Exhale pulling up, inhale lowering down.',
  ),
  ExerciseInfo(
    name: 'Lateral Raises',
    muscle: 'Shoulders',
    difficulty: 'Beginner',
    equipment: 'Dumbbells',
    type: 'reps',
    muscleIcon: Icons.open_in_full_rounded,
    accentColor: Color(0xFF7C4DFF),
    steps: [
      'Stand holding light dumbbells at your sides, palms facing in.',
      'Keeping a slight bend in your elbows, raise your arms straight out to the sides.',
      'Stop when your arms are parallel to the floor.',
      'Lower the weights slowly back to your sides.',
    ],
    tips: ['Pour water out of a pitcher at the top of the movement (pinky slightly higher than thumb).'],
    mistakes: ['Using heavy momentum to swing the weights up.'],
    breathing: 'Exhale raising, inhale lowering.',
  ),
  ExerciseInfo(
    name: 'Single Leg Glute Bridge',
    muscle: 'Glutes',
    difficulty: 'Intermediate',
    equipment: 'None',
    type: 'reps',
    muscleIcon: Icons.airline_seat_flat_angled_rounded,
    accentColor: Color(0xFFFF6D00),
    steps: [
      'Lie on your back, knees bent, feet flat on the floor.',
      'Extend one leg straight out, hovering just above the ground.',
      'Drive through the heel of the planted foot to lift your hips.',
      'Squeeze the glute at the top, keeping your hips perfectly level.',
      'Lower slowly.',
    ],
    tips: ['Do not let your hips tilt to the side of the lifted leg.'],
    mistakes: ['Hyperextending the lower back instead of squeezing the glute.'],
    breathing: 'Exhale lifting, inhale lowering.',
  ),
  ExerciseInfo(
    name: 'Decline Push-ups',
    muscle: 'Chest',
    difficulty: 'Advanced',
    equipment: 'Chair',
    type: 'reps',
    muscleIcon: Icons.fitness_center,
    accentColor: Color(0xFF0055FF),
    steps: [
      'Place your feet on an elevated surface (chair or box) and your hands on the floor in a standard push-up position.',
      'Brace your core so your body forms a straight line from head to heels.',
      'Lower your chest until it is just above the floor.',
      'Push back up forcefully.',
    ],
    tips: ['This variation targets the upper chest and front deltoids.'],
    mistakes: ['Letting your head drop toward the floor instead of your chest.'],
    breathing: 'Inhale lowering, exhale pressing up.',
  ),
  ExerciseInfo(
    name: 'Hammer Curls',
    muscle: 'Arms',
    difficulty: 'Beginner',
    equipment: 'Dumbbells',
    type: 'reps',
    muscleIcon: Icons.fitness_center,
    accentColor: Color(0xFF0055FF),
    steps: [
      'Stand holding dumbbells at your sides, palms facing each other (neutral grip).',
      'Keep your elbows locked at your sides.',
      'Curl the weights up toward your shoulders, maintaining the neutral grip.',
      'Lower the weights back down slowly.',
    ],
    tips: ['This builds the brachialis muscle, adding thickness to the arm.'],
    mistakes: ['Swinging the elbows forward during the curl.'],
    breathing: 'Exhale curling up, inhale lowering down.',
  ),
];

// ── Main Screen ───────────────────────────────────────────────────────────────
class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});
  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  String _filter = 'All';
  String _search = '';
  final _searchController = TextEditingController();

  final List<String> _filters = [
    'All', 'Chest', 'Legs', 'Core', 'Shoulders', 'Arms', 'Glutes', 'Full Body'
  ];

  List<ExerciseInfo> get _filtered {
    return kExercises.where((e) {
      final matchesMuscle = _filter == 'All' || e.muscle == _filter;
      final matchesSearch = _search.isEmpty ||
          e.name.toLowerCase().contains(_search.toLowerCase());
      return matchesMuscle && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Exercise Library',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Tap any exercise to see how to do it',
                      style: TextStyle(color: Colors.white54, fontSize: 14)),
                  const SizedBox(height: 16),
                  // Search
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Search exercises...',
                      hintStyle: TextStyle(color: Colors.white38),
                      prefixIcon:
                          const Icon(Icons.search, color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF111827),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Filter chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final active = _filters[i] == _filter;
                        return GestureDetector(
                          onTap: () => setState(() => _filter = _filters[i]),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFF0055FF)
                                  : const Color(0xFF111827),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: active
                                    ? const Color(0xFF0055FF)
                                    : Colors.white12,
                              ),
                            ),
                            child: Text(
                              _filters[i],
                              style: TextStyle(
                                color: active ? Colors.white : Colors.white54,
                                fontSize: 13,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            // List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                physics: const BouncingScrollPhysics(),
                itemCount: _filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _ExerciseCard(
                  exercise: _filtered[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            ExerciseDetailScreen(exercise: _filtered[i])),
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

class _ExerciseCard extends StatelessWidget {
  final ExerciseInfo exercise;
  final VoidCallback onTap;

  const _ExerciseCard({required this.exercise, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: exercise.accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(exercise.muscleIcon,
                  color: exercise.accentColor, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _Tag(exercise.muscle, Colors.white24),
                      const SizedBox(width: 6),
                      _Tag(exercise.difficulty,
                          exercise.difficulty == 'Beginner'
                              ? const Color(0xFF00C853).withOpacity(0.25)
                              : const Color(0xFFFF6D00).withOpacity(0.25)),
                      const SizedBox(width: 6),
                      _Tag(exercise.equipment, Colors.white10),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white24),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color bg;
  const _Tag(this.text, this.bg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text,
          style: const TextStyle(color: Colors.white70, fontSize: 11)),
    );
  }
}

// ── Exercise Detail Screen ────────────────────────────────────────────────────
class ExerciseDetailScreen extends StatelessWidget {
  final ExerciseInfo exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF0A0E1A),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      exercise.accentColor.withOpacity(0.3),
                      const Color(0xFF0A0E1A),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 50),
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: exercise.accentColor.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: exercise.accentColor.withOpacity(0.4),
                              width: 2),
                        ),
                        child: Icon(exercise.muscleIcon,
                            color: exercise.accentColor, size: 44),
                      ),
                    ],
                  ),
                ),
              ),
              title: Text(exercise.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tags row
                  Wrap(
                    spacing: 8,
                    children: [
                      _Tag(exercise.muscle, exercise.accentColor.withOpacity(0.2)),
                      _Tag(exercise.difficulty, Colors.white12),
                      _Tag(exercise.equipment, Colors.white10),
                      _Tag(exercise.type == 'timed' ? 'Timed' : 'Reps', Colors.white10),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // How to do it
                  _DetailSection(
                    icon: Icons.format_list_numbered_rounded,
                    title: 'How to do it',
                    accentColor: exercise.accentColor,
                    child: Column(
                      children: exercise.steps.asMap().entries.map((e) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: exercise.accentColor.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${e.key + 1}',
                                    style: TextStyle(
                                        color: exercise.accentColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(e.value,
                                    style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                        height: 1.5)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Breathing
                  _DetailSection(
                    icon: Icons.air_rounded,
                    title: 'Breathing',
                    accentColor: const Color(0xFF4D8EFF),
                    child: Text(exercise.breathing,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.6)),
                  ),
                  const SizedBox(height: 20),

                  // Tips
                  _DetailSection(
                    icon: Icons.lightbulb_outline_rounded,
                    title: 'Pro tips',
                    accentColor: const Color(0xFFFFB300),
                    child: Column(
                      children: exercise.tips.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.circle, color: Color(0xFFFFB300), size: 6),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(t,
                                  style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      height: 1.5)),
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Common mistakes
                  _DetailSection(
                    icon: Icons.warning_amber_rounded,
                    title: 'Common mistakes',
                    accentColor: const Color(0xFFFF5252),
                    child: Column(
                      children: exercise.mistakes.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.close_rounded,
                                color: Color(0xFFFF5252), size: 16),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(m,
                                  style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      height: 1.5)),
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accentColor;
  final Widget child;

  const _DetailSection({
    required this.icon,
    required this.title,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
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
              Icon(icon, color: accentColor, size: 18),
              const SizedBox(width: 8),
              Text(title,
                  style: TextStyle(
                      color: accentColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}