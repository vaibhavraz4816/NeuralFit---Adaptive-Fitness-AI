// exercise_card.dart
// Premium exercise card widget — used in both the workout list and the
// pre-exercise "How To" instruction screen.

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Exercise static info (instructions, tips, muscles)
// ─────────────────────────────────────────────────────────────────────────────
class ExerciseDetails {
  final String name;
  final String primaryMuscle;
  final String secondaryMuscles;
  final String gifAssetPath;     // e.g. 'assets/exercises/push_ups.gif'
  final Color accentColor;
  final IconData muscleIcon;
  final List<String> steps;
  final List<String> tips;
  final String breathingCue;
  final String difficulty;       // 'Beginner' | 'Intermediate' | 'Advanced'

  const ExerciseDetails({
    required this.name,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.gifAssetPath,
    required this.accentColor,
    required this.muscleIcon,
    required this.steps,
    required this.tips,
    required this.breathingCue,
    required this.difficulty,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Static exercise knowledge base (Updated with all DB Exercises)
// ─────────────────────────────────────────────────────────────────────────────
const Map<String, ExerciseDetails> kExerciseDetails = {
  // ── CHEST & PUSH ──
  'Push-ups': ExerciseDetails(
    name: 'Push-ups',
    primaryMuscle: 'Chest',
    secondaryMuscles: 'Triceps · Shoulders',
    gifAssetPath: 'assets/exercises/push_ups.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Place hands slightly wider than shoulder-width, fingers forward.',
      'Extend legs, forming a rigid plank from head to heels.',
      'Lower chest to floor by bending elbows at ~45° to body.',
      'Press back up explosively.'
    ],
    tips: ['Keep elbows at 45° — never flare to 90°.', 'Move as one rigid unit.'],
    breathingCue: 'Inhale going down, Exhale pressing up',
    difficulty: 'Beginner',
  ),
  'Decline Push-ups': ExerciseDetails(
    name: 'Decline Push-ups',
    primaryMuscle: 'Upper Chest',
    secondaryMuscles: 'Shoulders · Triceps',
    gifAssetPath: 'assets/exercises/decline_push_ups.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Place feet on an elevated surface and hands on the floor.',
      'Lower your chest until it is just above the floor.',
      'Push back up forcefully, keeping your core braced.'
    ],
    tips: ['Keep your head neutral; don\'t reach for the floor with your chin.'],
    breathingCue: 'Inhale going down, Exhale pressing up',
    difficulty: 'Advanced',
  ),
  'Wide Push-ups': ExerciseDetails(
    name: 'Wide Push-ups',
    primaryMuscle: 'Chest',
    secondaryMuscles: 'Shoulders',
    gifAssetPath: 'assets/exercises/wide_push_ups.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Place hands wider than shoulder-width apart.',
      'Lower your chest toward the floor.',
      'Push back up to the start position.'
    ],
    tips: ['This variation puts more stretch on the pectoral muscles.'],
    breathingCue: 'Inhale going down, Exhale pressing up',
    difficulty: 'Intermediate',
  ),

  // ── BACK & PULL ──
  'Inverted Rows': ExerciseDetails(
    name: 'Inverted Rows',
    primaryMuscle: 'Back',
    secondaryMuscles: 'Biceps · Rear Delts',
    gifAssetPath: 'assets/exercises/inverted_rows.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.sports_gymnastics_rounded,
    steps: [
      'Lie under a sturdy low bar or table, grabbing it with an overhand grip.',
      'Keep your body straight with heels on the floor.',
      'Pull your chest up to the bar, squeezing your shoulder blades together.',
      'Lower yourself back down with control.'
    ],
    tips: ['Pull with your back, not your biceps.', 'Keep your hips elevated.'],
    breathingCue: 'Exhale pulling up, Inhale lowering down',
    difficulty: 'Intermediate',
  ),
  'Renegade Rows': ExerciseDetails(
    name: 'Renegade Rows',
    primaryMuscle: 'Back',
    secondaryMuscles: 'Core · Biceps',
    gifAssetPath: 'assets/exercises/renegade_rows.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Start in a high plank position holding dumbbells.',
      'Row one dumbbell up to your hip, keeping your elbow tucked.',
      'Lower it back down and repeat on the other side.'
    ],
    tips: ['Keep your hips as still as possible; widen your feet for balance.'],
    breathingCue: 'Exhale as you row, Inhale as you lower',
    difficulty: 'Advanced',
  ),

  // ── SHOULDERS & ARMS ──
  'Pike Push-ups': ExerciseDetails(
    name: 'Pike Push-ups',
    primaryMuscle: 'Shoulders',
    secondaryMuscles: 'Triceps · Upper Chest',
    gifAssetPath: 'assets/exercises/pike_push_ups.gif',
    accentColor: Color(0xFF7C4DFF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Start in downward dog — hips high, body an inverted V.',
      'Bend elbows, lowering crown of head toward floor.',
      'Elbows track back, not flared out.',
      'Press back to start position.'
    ],
    tips: ['Higher hips = more shoulder work.'],
    breathingCue: 'Inhale lowering, Exhale pressing',
    difficulty: 'Intermediate',
  ),
  'Overhead Press': ExerciseDetails(
    name: 'Overhead Press',
    primaryMuscle: 'Shoulders',
    secondaryMuscles: 'Triceps · Core',
    gifAssetPath: 'assets/exercises/overhead_press.gif',
    accentColor: Color(0xFF7C4DFF),
    muscleIcon: Icons.arrow_upward_rounded,
    steps: [
      'Stand tall holding weights at shoulder height.',
      'Press the weights straight up overhead.',
      'Lower back to shoulder height with control.'
    ],
    tips: ['Keep your core braced to prevent your lower back from arching.'],
    breathingCue: 'Exhale pressing up, Inhale lowering down',
    difficulty: 'Intermediate',
  ),
  'Lateral Raises': ExerciseDetails(
    name: 'Lateral Raises',
    primaryMuscle: 'Shoulders',
    secondaryMuscles: 'Traps',
    gifAssetPath: 'assets/exercises/lateral_raises.gif',
    accentColor: Color(0xFF7C4DFF),
    muscleIcon: Icons.open_in_full_rounded,
    steps: [
      'Stand holding weights at your sides.',
      'Raise your arms straight out to the sides until parallel to the floor.',
      'Lower the weights slowly.'
    ],
    tips: ['Lead with your elbows and keep a slight bend in your arms.'],
    breathingCue: 'Exhale raising, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Front Raises': ExerciseDetails(
    name: 'Front Raises',
    primaryMuscle: 'Front Shoulders',
    secondaryMuscles: 'Upper Chest',
    gifAssetPath: 'assets/exercises/front_raises.gif',
    accentColor: Color(0xFF7C4DFF),
    muscleIcon: Icons.arrow_upward_rounded,
    steps: [
      'Stand holding weights in front of your thighs.',
      'Raise the weights straight in front of you to shoulder height.',
      'Lower with control.'
    ],
    tips: ['Do not use momentum to swing the weights up.'],
    breathingCue: 'Exhale raising, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Tricep Dips': ExerciseDetails(
    name: 'Tricep Dips',
    primaryMuscle: 'Triceps',
    secondaryMuscles: 'Chest · Shoulders',
    gifAssetPath: 'assets/exercises/tricep_dips.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Sit on the edge of a bench, hands beside your hips.',
      'Slide off the edge and lower your body by bending elbows to 90°.',
      'Press back up.'
    ],
    tips: ['Keep your back close to the bench.', 'Keep elbows pointing straight back.'],
    breathingCue: 'Inhale lowering, Exhale pressing up',
    difficulty: 'Intermediate',
  ),
  'Diamond Push-ups': ExerciseDetails(
    name: 'Diamond Push-ups',
    primaryMuscle: 'Triceps',
    secondaryMuscles: 'Inner Chest',
    gifAssetPath: 'assets/exercises/diamond_push_ups.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Get into a plank, hands forming a diamond under your chest.',
      'Lower your chest toward the diamond.',
      'Push back up.'
    ],
    tips: ['Keep your elbows tucked tightly against your ribs.'],
    breathingCue: 'Inhale lowering, Exhale pressing',
    difficulty: 'Advanced',
  ),
  'Bicep Curls': ExerciseDetails(
    name: 'Bicep Curls',
    primaryMuscle: 'Biceps',
    secondaryMuscles: 'Forearms',
    gifAssetPath: 'assets/exercises/bicep_curls.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Stand holding weights with palms facing forward.',
      'Curl the weights toward your shoulders.',
      'Lower slowly.'
    ],
    tips: ['Keep your elbows pinned to your sides; only move your forearms.'],
    breathingCue: 'Exhale curling, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Hammer Curls': ExerciseDetails(
    name: 'Hammer Curls',
    primaryMuscle: 'Biceps',
    secondaryMuscles: 'Brachialis · Forearms',
    gifAssetPath: 'assets/exercises/hammer_curls.gif',
    accentColor: Color(0xFF0055FF),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Stand holding weights with palms facing each other (neutral grip).',
      'Curl the weights toward your shoulders.',
      'Lower slowly.'
    ],
    tips: ['This variation builds arm thickness by targeting the brachialis.'],
    breathingCue: 'Exhale curling, Inhale lowering',
    difficulty: 'Beginner',
  ),

  // ── LEGS ──
  'Bodyweight Squats': ExerciseDetails(
    name: 'Bodyweight Squats',
    primaryMuscle: 'Quads',
    secondaryMuscles: 'Glutes · Hamstrings',
    gifAssetPath: 'assets/exercises/bodyweight_squats.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.directions_run_rounded,
    steps: [
      'Stand with feet shoulder-width, toes slightly out.',
      'Push hips back and bend knees until thighs are parallel to the floor.',
      'Drive through heels to stand.'
    ],
    tips: ['Keep chest tall and weight in your heels.'],
    breathingCue: 'Inhale descending, Exhale driving up',
    difficulty: 'Beginner',
  ),
  'Sumo Squats': ExerciseDetails(
    name: 'Sumo Squats',
    primaryMuscle: 'Inner Thighs',
    secondaryMuscles: 'Glutes · Quads',
    gifAssetPath: 'assets/exercises/sumo_squats.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.fitness_center_rounded,
    steps: [
      'Stand with feet wider than shoulder-width, toes pointed out at 45°.',
      'Lower your hips down and back.',
      'Drive through your heels to stand.'
    ],
    tips: ['Push your knees outward over your toes as you descend.'],
    breathingCue: 'Inhale lowering, Exhale driving up',
    difficulty: 'Beginner',
  ),
  'Jump Squats': ExerciseDetails(
    name: 'Jump Squats',
    primaryMuscle: 'Quads',
    secondaryMuscles: 'Calves · Glutes',
    gifAssetPath: 'assets/exercises/jump_squats.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.arrow_upward_rounded,
    steps: [
      'Lower into a standard squat.',
      'Explode powerfully into a vertical jump.',
      'Land softly and immediately transition into the next squat.'
    ],
    tips: ['Use your arms to generate momentum.'],
    breathingCue: 'Inhale squatting, Exhale jumping',
    difficulty: 'Intermediate',
  ),
  'Lunges': ExerciseDetails(
    name: 'Lunges',
    primaryMuscle: 'Quads',
    secondaryMuscles: 'Glutes · Hamstrings',
    gifAssetPath: 'assets/exercises/lunges.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.directions_walk_rounded,
    steps: [
      'Step one foot forward ~2 feet.',
      'Lower back knee toward floor until front thigh is parallel.',
      'Push through front heel to return. Alternate legs.'
    ],
    tips: ['Keep torso upright.', 'Front knee stays over the ankle.'],
    breathingCue: 'Inhale stepping down, Exhale pushing up',
    difficulty: 'Beginner',
  ),
  'Reverse Lunges': ExerciseDetails(
    name: 'Reverse Lunges',
    primaryMuscle: 'Quads',
    secondaryMuscles: 'Glutes',
    gifAssetPath: 'assets/exercises/reverse_lunges.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.directions_walk_rounded,
    steps: [
      'Step one foot backward.',
      'Lower your hips until both knees are bent at 90 degrees.',
      'Push off the front heel to return.'
    ],
    tips: ['Reverse lunges are generally easier on the knees than forward lunges.'],
    breathingCue: 'Inhale stepping back, Exhale pushing up',
    difficulty: 'Beginner',
  ),
  'Bulgarian Split Squats': ExerciseDetails(
    name: 'Bulgarian Split Squats',
    primaryMuscle: 'Quads',
    secondaryMuscles: 'Glutes',
    gifAssetPath: 'assets/exercises/bulgarian_split_squats.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.accessible_forward_rounded,
    steps: [
      'Stand facing away from a bench, placing the top of one foot on it.',
      'Lower your hips until your front thigh is parallel to the floor.',
      'Drive through your front heel to stand.'
    ],
    tips: ['Focus on dropping the back knee straight down to the floor.'],
    breathingCue: 'Inhale lowering, Exhale driving up',
    difficulty: 'Advanced',
  ),
  'Calf Raises': ExerciseDetails(
    name: 'Calf Raises',
    primaryMuscle: 'Calves',
    secondaryMuscles: 'Ankles',
    gifAssetPath: 'assets/exercises/calf_raises.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.height_rounded,
    steps: [
      'Stand tall on a flat surface or stair edge.',
      'Push up onto the balls of your feet, raising heels high.',
      'Squeeze calves at the top, then lower slowly.'
    ],
    tips: ['Don\'t bounce; control the descent.'],
    breathingCue: 'Exhale pressing up, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Wall Sit': ExerciseDetails(
    name: 'Wall Sit',
    primaryMuscle: 'Quads',
    secondaryMuscles: 'Core',
    gifAssetPath: 'assets/exercises/wall_sit.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.chair_alt_rounded,
    steps: [
      'Stand with your back flat against a wall.',
      'Slide down until thighs are parallel to the floor (knees at 90°).',
      'Hold this position rigidly.'
    ],
    tips: ['Press your lower back firmly into the wall.', 'Keep hands off your thighs.'],
    breathingCue: 'Breathe steadily throughout the hold',
    difficulty: 'Intermediate',
  ),
  'Box Jump': ExerciseDetails(
    name: 'Box Jump',
    primaryMuscle: 'Legs',
    secondaryMuscles: 'Cardio',
    gifAssetPath: 'assets/exercises/box_jump.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.arrow_upward_rounded,
    steps: [
      'Stand facing a sturdy box.',
      'Drop into a quarter squat, swing arms back, and explode onto the box.',
      'Land softly with both feet, then step back down.'
    ],
    tips: ['Land as softly as possible to protect your knees.'],
    breathingCue: 'Exhale jumping, Inhale stepping down',
    difficulty: 'Advanced',
  ),
  'Step-ups': ExerciseDetails(
    name: 'Step-ups',
    primaryMuscle: 'Legs',
    secondaryMuscles: 'Glutes',
    gifAssetPath: 'assets/exercises/step_ups.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.stairs_rounded,
    steps: [
      'Place one foot firmly on a box or step.',
      'Drive through that heel to step your entire body up.',
      'Slowly control your descent back to the floor.'
    ],
    tips: ['Do not push off the bottom foot; make the top leg do the work.'],
    breathingCue: 'Exhale stepping up, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Box Step-ups': ExerciseDetails(
    name: 'Box Step-ups',
    primaryMuscle: 'Legs',
    secondaryMuscles: 'Glutes',
    gifAssetPath: 'assets/exercises/box_step_ups.gif',
    accentColor: Color(0xFF00C853),
    muscleIcon: Icons.stairs_rounded,
    steps: [
      'Place one foot firmly on a tall box.',
      'Drive through that heel to step your entire body up.',
      'Slowly control your descent back to the floor.'
    ],
    tips: ['Focus entirely on the elevated leg.'],
    breathingCue: 'Exhale stepping up, Inhale lowering',
    difficulty: 'Intermediate',
  ),
  'Squat to Press': ExerciseDetails(
    name: 'Squat to Press',
    primaryMuscle: 'Full Body',
    secondaryMuscles: 'Quads · Shoulders',
    gifAssetPath: 'assets/exercises/squat_to_press.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Hold weights at shoulder height.',
      'Perform a deep squat.',
      'As you stand up, use the momentum to press the weights overhead.'
    ],
    tips: ['Make it one fluid, explosive motion.'],
    breathingCue: 'Inhale squatting, Exhale pressing up',
    difficulty: 'Intermediate',
  ),

  // ── GLUTES & HAMSTRINGS ──
  'Glute Bridges': ExerciseDetails(
    name: 'Glute Bridges',
    primaryMuscle: 'Glutes',
    secondaryMuscles: 'Hamstrings',
    gifAssetPath: 'assets/exercises/glute_bridges.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.airline_seat_flat_rounded,
    steps: [
      'Lie on back, knees bent, feet flat on floor.',
      'Drive heels to lift hips until body is in a straight line.',
      'Squeeze glutes hard at the top, then lower.'
    ],
    tips: ['Do not hyperextend your lower back at the top.'],
    breathingCue: 'Exhale lifting, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Single Leg Glute Bridge': ExerciseDetails(
    name: 'Single Leg Glute Bridge',
    primaryMuscle: 'Glutes',
    secondaryMuscles: 'Hamstrings · Core',
    gifAssetPath: 'assets/exercises/single_leg_glute_bridge.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.airline_seat_flat_angled_rounded,
    steps: [
      'Lie on your back, knees bent, feet flat.',
      'Extend one leg straight out.',
      'Drive through the heel of the planted foot to lift hips.',
      'Lower slowly and repeat before switching legs.'
    ],
    tips: ['Keep your hips perfectly level; do not tilt.'],
    breathingCue: 'Exhale lifting, Inhale lowering',
    difficulty: 'Intermediate',
  ),
  'Good Mornings': ExerciseDetails(
    name: 'Good Mornings',
    primaryMuscle: 'Hamstrings',
    secondaryMuscles: 'Glutes · Lower Back',
    gifAssetPath: 'assets/exercises/good_mornings.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.accessibility_new_rounded,
    steps: [
      'Stand with feet shoulder-width, knees slightly bent.',
      'Hinge at your hips, pushing them backward while keeping your back perfectly straight.',
      'Lower torso until you feel a stretch in hamstrings.',
      'Squeeze glutes to stand back up.'
    ],
    tips: ['Think about pushing a door shut with your glutes.', 'Never round your lower back.'],
    breathingCue: 'Inhale hinging forward, Exhale standing up',
    difficulty: 'Intermediate',
  ),
  'Fire Hydrants': ExerciseDetails(
    name: 'Fire Hydrants',
    primaryMuscle: 'Glutes',
    secondaryMuscles: 'Hip Abductors',
    gifAssetPath: 'assets/exercises/fire_hydrants.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.pets_rounded,
    steps: [
      'Start on all fours with hands under shoulders.',
      'Keeping knee bent at 90°, lift your leg out to the side as high as possible.',
      'Lower back down with control.'
    ],
    tips: ['Keep your core braced so your lower back doesn\'t twist.'],
    breathingCue: 'Exhale lifting, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Donkey Kicks': ExerciseDetails(
    name: 'Donkey Kicks',
    primaryMuscle: 'Glutes',
    secondaryMuscles: 'Hamstrings',
    gifAssetPath: 'assets/exercises/donkey_kicks.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.sports_martial_arts_rounded,
    steps: [
      'Start on all fours.',
      'Keeping the knee bent, lift your heel straight up toward the ceiling.',
      'Squeeze the glute at the top, then lower without resting on the floor.'
    ],
    tips: ['Imagine balancing a glass of water on your lower back; don\'t arch it.'],
    breathingCue: 'Exhale kicking up, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Kettlebell Swings': ExerciseDetails(
    name: 'Kettlebell Swings',
    primaryMuscle: 'Glutes',
    secondaryMuscles: 'Hamstrings · Core',
    gifAssetPath: 'assets/exercises/kettlebell_swings.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.fitness_center,
    steps: [
      'Stand wide, holding a weight with both hands.',
      'Hinge at the hips to swing the weight between your legs.',
      'Explosively snap your hips forward to swing the weight up to chest height.'
    ],
    tips: ['This is a hip hinge, not a squat. Power comes from the glutes, not the arms.'],
    breathingCue: 'Inhale swinging down, Exhale snapping forward',
    difficulty: 'Intermediate',
  ),

  // ── CORE & ABS ──
  'Plank': ExerciseDetails(
    name: 'Plank',
    primaryMuscle: 'Core',
    secondaryMuscles: 'Shoulders · Glutes',
    gifAssetPath: 'assets/exercises/plank.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.self_improvement_rounded,
    steps: [
      'Place forearms on floor, elbows under shoulders.',
      'Form straight line head to heels.',
      'Brace core as if absorbing a punch.',
      'Hold position rigidly.'
    ],
    tips: ['Squeeze your glutes to protect your lower back.'],
    breathingCue: 'Breathe steadily through the nose',
    difficulty: 'Beginner',
  ),
  'Plank Hold': ExerciseDetails(
    name: 'Plank Hold',
    primaryMuscle: 'Core',
    secondaryMuscles: 'Shoulders · Glutes',
    gifAssetPath: 'assets/exercises/plank_hold.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.self_improvement_rounded,
    steps: [
      'Place forearms on floor, elbows under shoulders.',
      'Form straight line head to heels.',
      'Brace core as if absorbing a punch.',
      'Hold position rigidly.'
    ],
    tips: ['Squeeze your glutes to protect your lower back.'],
    breathingCue: 'Breathe steadily through the nose',
    difficulty: 'Beginner',
  ),
  'Side Plank': ExerciseDetails(
    name: 'Side Plank',
    primaryMuscle: 'Obliques',
    secondaryMuscles: 'Core',
    gifAssetPath: 'assets/exercises/side_plank.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.self_improvement_rounded,
    steps: [
      'Lie on your side, propped on your forearm.',
      'Stack your feet and lift your hips to form a straight line.',
      'Hold rigidly, then switch sides.'
    ],
    tips: ['Don\'t let your hips sag toward the floor.'],
    breathingCue: 'Breathe steadily',
    difficulty: 'Intermediate',
  ),
  'Side Plank Hold': ExerciseDetails(
    name: 'Side Plank Hold',
    primaryMuscle: 'Obliques',
    secondaryMuscles: 'Core',
    gifAssetPath: 'assets/exercises/side_plank_hold.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.self_improvement_rounded,
    steps: [
      'Lie on your side, propped on your forearm.',
      'Stack your feet and lift your hips to form a straight line.',
      'Hold rigidly, then switch sides.'
    ],
    tips: ['Don\'t let your hips sag toward the floor.'],
    breathingCue: 'Breathe steadily',
    difficulty: 'Intermediate',
  ),
  'Mountain Climbers': ExerciseDetails(
    name: 'Mountain Climbers',
    primaryMuscle: 'Core',
    secondaryMuscles: 'Cardio',
    gifAssetPath: 'assets/exercises/mountain_climbers.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.terrain_rounded,
    steps: [
      'Start in high push-up position.',
      'Drive one knee up toward your chest.',
      'Quickly switch legs, alternating as fast as possible.',
      'Keep your hips level.'
    ],
    tips: ['Faster = cardio, Slower = more core tension.'],
    breathingCue: 'Exhale with each knee drive',
    difficulty: 'Intermediate',
  ),
  'Bicycle Crunches': ExerciseDetails(
    name: 'Bicycle Crunches',
    primaryMuscle: 'Core',
    secondaryMuscles: 'Obliques',
    gifAssetPath: 'assets/exercises/bicycle_crunches.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.sports_gymnastics_rounded,
    steps: [
      'Lie on your back, hands lightly behind ears.',
      'Lift shoulders and feet slightly off floor.',
      'Bring right elbow to left knee while extending right leg.',
      'Switch sides in a pedaling motion.'
    ],
    tips: ['Twist from your core, don\'t pull on your neck.'],
    breathingCue: 'Exhale with each twist',
    difficulty: 'Beginner',
  ),
  'Russian Twists': ExerciseDetails(
    name: 'Russian Twists',
    primaryMuscle: 'Obliques',
    secondaryMuscles: 'Core',
    gifAssetPath: 'assets/exercises/russian_twists.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.rotate_right_rounded,
    steps: [
      'Sit with knees bent, feet slightly lifted off ground.',
      'Lean back slightly so torso forms a V-shape with thighs.',
      'Twist torso to the right, tapping floor beside you.',
      'Twist to the left.'
    ],
    tips: ['Follow your hands with your eyes to ensure full rotation.'],
    breathingCue: 'Exhale on each twist',
    difficulty: 'Intermediate',
  ),
  'Leg Raises': ExerciseDetails(
    name: 'Leg Raises',
    primaryMuscle: 'Lower Core',
    secondaryMuscles: 'Hip Flexors',
    gifAssetPath: 'assets/exercises/leg_raises.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.sports_gymnastics_rounded,
    steps: [
      'Lie flat on your back, hands under your glutes for support.',
      'Keep legs straight and lift them until pointing at the ceiling.',
      'Slowly lower them, stopping just before heels touch the floor.'
    ],
    tips: ['Press your lower back firmly into the floor; if it arches, don\'t lower legs as far.'],
    breathingCue: 'Exhale lifting, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Seated Leg Raises': ExerciseDetails(
    name: 'Seated Leg Raises',
    primaryMuscle: 'Hip Flexors',
    secondaryMuscles: 'Lower Core',
    gifAssetPath: 'assets/exercises/seated_leg_raises.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.sports_gymnastics_rounded,
    steps: [
      'Sit on the floor with legs straight out in front of you.',
      'Place hands on the floor by your knees.',
      'Keeping legs perfectly straight, lift your heels off the floor.',
      'Lower them back down with control.'
    ],
    tips: ['Lean forward slightly to make it harder, lean back to make it easier.'],
    breathingCue: 'Exhale lifting, Inhale lowering',
    difficulty: 'Intermediate',
  ),
  'Flutter Kicks': ExerciseDetails(
    name: 'Flutter Kicks',
    primaryMuscle: 'Lower Core',
    secondaryMuscles: 'Hip Flexors',
    gifAssetPath: 'assets/exercises/flutter_kicks.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.waves_rounded,
    steps: [
      'Lie flat on your back, hands under your glutes.',
      'Lift legs a few inches off the floor.',
      'Rapidly kick your legs up and down in small, scissor-like motions.'
    ],
    tips: ['Keep your lower back glued to the floor.'],
    breathingCue: 'Breathe normally throughout',
    difficulty: 'Intermediate',
  ),
  'Ab Crunches': ExerciseDetails(
    name: 'Ab Crunches',
    primaryMuscle: 'Upper Core',
    secondaryMuscles: 'None',
    gifAssetPath: 'assets/exercises/ab_crunches.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.sports_gymnastics_rounded,
    steps: [
      'Lie on your back, knees bent, feet flat on the floor.',
      'Place hands lightly behind your head.',
      'Contract your abs to lift your shoulder blades off the floor.',
      'Squeeze at the top, then lower back down.'
    ],
    tips: ['Don\'t pull your neck; imagine holding an apple under your chin.'],
    breathingCue: 'Exhale crunching up, Inhale lowering',
    difficulty: 'Beginner',
  ),
  'Dead Bug': ExerciseDetails(
    name: 'Dead Bug',
    primaryMuscle: 'Core',
    secondaryMuscles: 'Coordination',
    gifAssetPath: 'assets/exercises/dead_bug.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.bug_report_rounded,
    steps: [
      'Lie on your back, arms pointing up, knees bent at 90 degrees.',
      'Slowly extend your right arm behind your head while straightening your left leg.',
      'Return to center, then switch sides (left arm, right leg).'
    ],
    tips: ['Keep your lower back absolutely flat against the floor.'],
    breathingCue: 'Exhale extending, Inhale returning',
    difficulty: 'Beginner',
  ),
  'Bird Dog': ExerciseDetails(
    name: 'Bird Dog',
    primaryMuscle: 'Core',
    secondaryMuscles: 'Lower Back · Glutes',
    gifAssetPath: 'assets/exercises/bird_dog.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.pets_rounded,
    steps: [
      'Start on all fours, hands under shoulders, knees under hips.',
      'Simultaneously extend your right arm forward and left leg backward.',
      'Hold for a second, then return to center and switch sides.'
    ],
    tips: ['Keep your hips and shoulders square to the floor; do not tilt.'],
    breathingCue: 'Exhale extending, Inhale returning',
    difficulty: 'Beginner',
  ),
  'Superman Hold': ExerciseDetails(
    name: 'Superman Hold',
    primaryMuscle: 'Lower Back',
    secondaryMuscles: 'Glutes',
    gifAssetPath: 'assets/exercises/superman_hold.gif',
    accentColor: Color(0xFFFF6D00),
    muscleIcon: Icons.accessibility_new_rounded,
    steps: [
      'Lie face down with arms extended in front of you.',
      'Simultaneously lift your arms, chest, and legs off the floor.',
      'Squeeze your lower back and glutes to hold this flying position.'
    ],
    tips: ['Keep your gaze down at the floor to protect your neck.'],
    breathingCue: 'Breathe normally while holding',
    difficulty: 'Beginner',
  ),

  // ── CARDIO & PLYOMETRICS ──
  'Jumping Jacks': ExerciseDetails(
    name: 'Jumping Jacks',
    primaryMuscle: 'Full Body',
    secondaryMuscles: 'Calves',
    gifAssetPath: 'assets/exercises/jumping_jacks.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.bolt_rounded,
    steps: [
      'Stand with feet together, arms at sides.',
      'Jump feet out wide while raising arms overhead.',
      'Jump back to the starting position.'
    ],
    tips: ['Land softly on the balls of your feet.'],
    breathingCue: 'Breathe rhythmically',
    difficulty: 'Beginner',
  ),
  'Burpees': ExerciseDetails(
    name: 'Burpees',
    primaryMuscle: 'Full Body',
    secondaryMuscles: 'Cardio',
    gifAssetPath: 'assets/exercises/burpees.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.local_fire_department_rounded,
    steps: [
      'Drop into a squat, hands on floor.',
      'Jump feet back to plank.',
      'Perform a push-up (optional).',
      'Jump feet back to squat, then explode into a jump with hands overhead.'
    ],
    tips: ['Pace yourself; this is a highly fatiguing movement.'],
    breathingCue: 'Exhale pushing up and jumping',
    difficulty: 'Advanced',
  ),
  'High Knees': ExerciseDetails(
    name: 'High Knees',
    primaryMuscle: 'Cardio',
    secondaryMuscles: 'Legs · Core',
    gifAssetPath: 'assets/exercises/high_knees.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.directions_run_rounded,
    steps: [
      'Run in place, driving your knees as high as possible toward your chest.',
      'Pump your arms to maintain a fast rhythm.'
    ],
    tips: ['Stay on the balls of your feet and keep your chest tall.'],
    breathingCue: 'Breathe rapidly matching your rhythm',
    difficulty: 'Intermediate',
  ),
  'Skaters': ExerciseDetails(
    name: 'Skaters',
    primaryMuscle: 'Legs',
    secondaryMuscles: 'Cardio · Glutes',
    gifAssetPath: 'assets/exercises/skaters.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.ice_skating_rounded,
    steps: [
      'Jump laterally to your right foot, sweeping your left foot behind you.',
      'Immediately bound off your right foot to jump to your left foot.',
      'Continue leaping side to side like a speed skater.'
    ],
    tips: ['Jump as wide as you can while maintaining balance.'],
    breathingCue: 'Exhale on the jump, Inhale landing',
    difficulty: 'Intermediate',
  ),
  'Speed Skaters': ExerciseDetails(
    name: 'Speed Skaters',
    primaryMuscle: 'Legs',
    secondaryMuscles: 'Cardio',
    gifAssetPath: 'assets/exercises/speed_skaters.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.ice_skating_rounded,
    steps: [
      'Jump laterally to your right foot, sweeping your left foot behind you.',
      'Immediately bound off your right foot to jump to your left foot.',
      'Continue leaping side to side rapidly.'
    ],
    tips: ['Focus on speed and agility rather than jump width.'],
    breathingCue: 'Breathe rhythmically',
    difficulty: 'Intermediate',
  ),
  'Tuck Jumps': ExerciseDetails(
    name: 'Tuck Jumps',
    primaryMuscle: 'Legs',
    secondaryMuscles: 'Core · Cardio',
    gifAssetPath: 'assets/exercises/tuck_jumps.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.arrow_upward_rounded,
    steps: [
      'Stand tall, dip slightly into a quarter squat.',
      'Explode upwards, pulling your knees as high as possible toward your chest.',
      'Land softly and immediately spring back up.'
    ],
    tips: ['Use your core to pull your knees up quickly.'],
    breathingCue: 'Exhale jumping, Inhale landing',
    difficulty: 'Advanced',
  ),
  'Star Jumps': ExerciseDetails(
    name: 'Star Jumps',
    primaryMuscle: 'Full Body',
    secondaryMuscles: 'Cardio',
    gifAssetPath: 'assets/exercises/star_jumps.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.star_rounded,
    steps: [
      'Start in a narrow squat, hugging your knees.',
      'Explode upward, throwing your arms and legs out wide into a star shape.',
      'Land softly back in the narrow squat.'
    ],
    tips: ['Make your body as wide as possible in the air.'],
    breathingCue: 'Exhale jumping out, Inhale landing in',
    difficulty: 'Advanced',
  ),
  'Inchworm': ExerciseDetails(
    name: 'Inchworm',
    primaryMuscle: 'Full Body',
    secondaryMuscles: 'Core · Flexibility',
    gifAssetPath: 'assets/exercises/inchworm.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.bug_report_rounded,
    steps: [
      'Stand tall, then hinge at the hips to place hands on the floor.',
      'Walk your hands forward into a high plank position.',
      'Keep your legs straight and walk your feet up to meet your hands.',
      'Stand up and repeat.'
    ],
    tips: ['Keep your legs as straight as possible to stretch the hamstrings.'],
    breathingCue: 'Breathe naturally',
    difficulty: 'Beginner',
  ),
  'Bear Crawl': ExerciseDetails(
    name: 'Bear Crawl',
    primaryMuscle: 'Full Body',
    secondaryMuscles: 'Core',
    gifAssetPath: 'assets/exercises/bear_crawl.gif',
    accentColor: Color(0xFFFF5252),
    muscleIcon: Icons.pets_rounded,
    steps: [
      'Start on all fours with knees hovering just one inch off the ground.',
      'Crawl forward by moving opposite hand and foot simultaneously.',
      'Keep your back perfectly flat and hips low.'
    ],
    tips: ['Imagine balancing a plate of food on your back.'],
    breathingCue: 'Breathe steadily',
    difficulty: 'Intermediate',
  ),

  // ── MOBILITY & STRETCHES ──
  'Cat Cow Stretch': ExerciseDetails(
    name: 'Cat Cow Stretch',
    primaryMuscle: 'Spine',
    secondaryMuscles: 'Core',
    gifAssetPath: 'assets/exercises/cat_cow_stretch.gif',
    accentColor: Color(0xFF00B0FF),
    muscleIcon: Icons.autorenew_rounded,
    steps: [
      'Start on all fours.',
      'Inhale, drop your belly, and lift your chest and tailbone to the ceiling (Cow).',
      'Exhale, round your spine, and tuck your chin to your chest (Cat).',
      'Flow smoothly between the two.'
    ],
    tips: ['Move slowly and deliberately, focusing on each vertebra.'],
    breathingCue: 'Inhale arching, Exhale rounding',
    difficulty: 'Beginner',
  ),
  'Chest Stretch': ExerciseDetails(
    name: 'Chest Stretch',
    primaryMuscle: 'Chest',
    secondaryMuscles: 'Shoulders',
    gifAssetPath: 'assets/exercises/chest_stretch.gif',
    accentColor: Color(0xFF00B0FF),
    muscleIcon: Icons.open_in_full_rounded,
    steps: [
      'Stand near a wall or doorway.',
      'Place one forearm flat against the wall, elbow at 90 degrees.',
      'Gently turn your body away from the arm until you feel a stretch in your chest.',
      'Hold, then switch sides.'
    ],
    tips: ['Do not bounce; hold a steady, mild stretch.'],
    breathingCue: 'Deep, slow breaths',
    difficulty: 'Beginner',
  ),
  'Hip Flexor Stretch': ExerciseDetails(
    name: 'Hip Flexor Stretch',
    primaryMuscle: 'Hip Flexors',
    secondaryMuscles: 'Quads',
    gifAssetPath: 'assets/exercises/hip_flexor_stretch.gif',
    accentColor: Color(0xFF00B0FF),
    muscleIcon: Icons.accessibility_rounded,
    steps: [
      'Kneel on one knee, with the other foot flat in front of you (90/90 position).',
      'Keep your torso upright and gently push your hips forward.',
      'Squeeze the glute of the kneeling leg to deepen the stretch.',
      'Hold, then switch legs.'
    ],
    tips: ['Keep your lower back neutral; don\'t arch to get further forward.'],
    breathingCue: 'Deep, slow breaths',
    difficulty: 'Beginner',
  ),
  'Hip Circles': ExerciseDetails(
    name: 'Hip Circles',
    primaryMuscle: 'Hips',
    secondaryMuscles: 'Lower Back',
    gifAssetPath: 'assets/exercises/hip_circles.gif',
    accentColor: Color(0xFF00B0FF),
    muscleIcon: Icons.sync_rounded,
    steps: [
      'Stand with hands on hips, feet shoulder-width apart.',
      'Slowly rotate your hips in large, smooth circles.',
      'Complete repetitions in one direction, then switch.'
    ],
    tips: ['Keep your head and shoulders as still as possible; isolate the hips.'],
    breathingCue: 'Breathe normally',
    difficulty: 'Beginner',
  ),
  'Neck Rolls': ExerciseDetails(
    name: 'Neck Rolls',
    primaryMuscle: 'Neck',
    secondaryMuscles: 'Traps',
    gifAssetPath: 'assets/exercises/neck_rolls.gif',
    accentColor: Color(0xFF00B0FF),
    muscleIcon: Icons.face_rounded,
    steps: [
      'Stand or sit tall with relaxed shoulders.',
      'Drop your chin to your chest.',
      'Slowly roll your right ear to your right shoulder, then back, then left.',
      'Roll smoothly in a full circle, then reverse.'
    ],
    tips: ['If you feel pain at the back of the neck, do half-circles (shoulder to shoulder) instead.'],
    breathingCue: 'Breathe deeply and slowly',
    difficulty: 'Beginner',
  ),
  'Shoulder Rolls': ExerciseDetails(
    name: 'Shoulder Rolls',
    primaryMuscle: 'Shoulders',
    secondaryMuscles: 'Traps',
    gifAssetPath: 'assets/exercises/shoulder_rolls.gif',
    accentColor: Color(0xFF00B0FF),
    muscleIcon: Icons.sync_rounded,
    steps: [
      'Stand or sit tall.',
      'Shrug your shoulders up toward your ears.',
      'Roll them backward, squeezing your shoulder blades together.',
      'Drop them down, then roll them forward. Repeat.'
    ],
    tips: ['Make the circles as large as comfortably possible.'],
    breathingCue: 'Breathe naturally',
    difficulty: 'Beginner',
  ),
  'Wrist Circles': ExerciseDetails(
    name: 'Wrist Circles',
    primaryMuscle: 'Wrists',
    secondaryMuscles: 'Forearms',
    gifAssetPath: 'assets/exercises/wrist_circles.gif',
    accentColor: Color(0xFF00B0FF),
    muscleIcon: Icons.pan_tool_rounded,
    steps: [
      'Extend your arms in front of you or rest them on your lap.',
      'Make gentle fists.',
      'Slowly roll your wrists in circles, maximizing the range of motion.',
      'Reverse direction.'
    ],
    tips: ['Keep your forearms perfectly still.'],
    breathingCue: 'Breathe normally',
    difficulty: 'Beginner',
  ),
};

// ─────────────────────────────────────────────────────────────────────────────
// ExerciseCard — compact list tile for workout plan
// ─────────────────────────────────────────────────────────────────────────────
class ExerciseCard extends StatelessWidget {
  final Map<String, dynamic> exercise;
  final int index;
  final VoidCallback? onTap;

  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.index,
    this.onTap,
  });

  ExerciseDetails? get _details =>
      kExerciseDetails[exercise['name'] as String?];

  Color get _accent => _details?.accentColor ?? const Color(0xFF0055FF);
  IconData get _icon => _details?.muscleIcon ?? Icons.fitness_center;

  @override
  Widget build(BuildContext context) {
    final name = exercise['name'] as String? ?? 'Exercise';
    final sets = exercise['sets'] as int? ?? 3;
    final reps = exercise['reps_or_duration'] as String? ?? '';
    final muscle = exercise['target_muscle'] as String? ?? '';
    final rest = exercise['rest_seconds'] as int? ?? 30;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Row(
          children: [
            // Left accent + number
            Container(
              width: 56,
              height: 72,
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.15),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_icon, color: _accent, size: 22),
                  const SizedBox(height: 4),
                  Text(
                    '${index + 1}',
                    style: TextStyle(
                        color: _accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(
                    '$sets sets · $reps · $muscle',
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
            // Rest badge
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('${rest}s',
                  style: const TextStyle(
                      color: Colors.white38, fontSize: 11)),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right_rounded,
                  color: Colors.white24, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ExerciseInstructionScreen — "HOW TO DO THIS" full-screen pre-exercise guide
// Push this before starting each exercise set.
// ─────────────────────────────────────────────────────────────────────────────
class ExerciseInstructionScreen extends StatefulWidget {
  final String exerciseName;
  final int totalSets;
  final String repsOrDuration;
  final VoidCallback onStartExercise;

  const ExerciseInstructionScreen({
    super.key,
    required this.exerciseName,
    required this.totalSets,
    required this.repsOrDuration,
    required this.onStartExercise,
  });

  @override
  State<ExerciseInstructionScreen> createState() =>
      _ExerciseInstructionScreenState();
}

class _ExerciseInstructionScreenState
    extends State<ExerciseInstructionScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;
  int _activeStep = 0;

  ExerciseDetails? get _details => kExerciseDetails[widget.exerciseName];

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _fadeAnim =
        CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut);
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final details = _details;
    final accent = details?.accentColor ?? const Color(0xFF0055FF);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Column(
        children: [
          // ── Illustration header ─────────────────────────────────────────
          Stack(
            children: [
              Container(
                height: 280,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accent.withOpacity(0.25),
                      const Color(0xFF0A0E1A),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: _ExerciseImage(
                    name: widget.exerciseName,
                    gifPath: details?.gifAssetPath,
                    accent: accent,
                    size: 180,
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _CircleButton(
                        icon: Icons.close_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: accent.withOpacity(0.4)),
                        ),
                        child: Text(
                          details?.difficulty ?? 'Beginner',
                          style: TextStyle(
                              color: accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Content ─────────────────────────────────────────────────────
          Expanded(
            child: SlideTransition(
              position: _slideAnim,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name + muscles
                      Text(widget.exerciseName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.1)),
                      const SizedBox(height: 6),
                      if (details != null)
                        Text(
                          '${details.primaryMuscle}  ·  ${details.secondaryMuscles}',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13),
                        ),
                      const SizedBox(height: 16),

                      // Meta chips
                      Row(
                        children: [
                          _Chip(
                              label:
                                  '${widget.totalSets} sets',
                              icon: Icons.repeat_rounded,
                              color: const Color(0xFF0055FF)),
                          const SizedBox(width: 8),
                          _Chip(
                              label: widget.repsOrDuration,
                              icon: Icons.timer_outlined,
                              color: accent),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Steps
                      if (details != null) ...[
                        _SectionHeader('How to do it', Icons.format_list_numbered_rounded, accent),
                        const SizedBox(height: 12),
                        ...details.steps.asMap().entries.map(
                          (e) => _StepTile(
                            number: e.key + 1,
                            text: e.value,
                            accent: accent,
                            isActive: _activeStep == e.key,
                            onTap: () =>
                                setState(() => _activeStep = e.key),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Breathing cue
                        _InfoCard(
                          icon: Icons.air_rounded,
                          title: 'Breathing',
                          body: details.breathingCue,
                          color: const Color(0xFF4D8EFF),
                        ),
                        const SizedBox(height: 12),

                        // Tips
                        _SectionHeader('Pro Tips', Icons.lightbulb_outline_rounded, const Color(0xFFFFB300)),
                        const SizedBox(height: 10),
                        ...details.tips.map((t) => _BulletTile(
                              text: t,
                              color: const Color(0xFFFFB300),
                            )),
                      ] else ...[
                        // Fallback when exercise not in knowledge base
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'Perform the exercise with good form. '
                            'Keep your core braced and breathe steadily throughout.',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                height: 1.6),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Start button ────────────────────────────────────────────────────────
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
            height: 58,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0055FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 8,
                shadowColor:
                    const Color(0xFF0055FF).withOpacity(0.4),
              ),
              onPressed: () {
                Navigator.pop(context);
                widget.onStartExercise();
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_arrow_rounded, size: 26),
                  SizedBox(width: 8),
                  Text('Start Exercise',
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _ExerciseImage extends StatelessWidget {
  final String name;
  final String? gifPath;
  final Color accent;
  final double size;

  const _ExerciseImage(
      {required this.name,
      required this.gifPath,
      required this.accent,
      required this.size});

  IconData get _icon {
    final n = name.toLowerCase();
    if (n.contains('squat') || n.contains('lunge')) return Icons.directions_run_rounded;
    if (n.contains('push') || n.contains('dip')) return Icons.fitness_center;
    if (n.contains('plank') || n.contains('core') || n.contains('crunch')) return Icons.self_improvement_rounded;
    if (n.contains('jump') || n.contains('burpee')) return Icons.bolt_rounded;
    if (n.contains('shoulder') || n.contains('pike')) return Icons.sports_handball_rounded;
    return Icons.fitness_center;
  }

  @override
  Widget build(BuildContext context) {
    if (gifPath != null) {
      return Image.asset(
        gifPath!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: accent.withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(_icon, color: accent, size: size * 0.5),
      );
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
      );
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _Chip({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const _SectionHeader(this.title, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
        ],
      );
}

class _StepTile extends StatelessWidget {
  final int number;
  final String text;
  final Color accent;
  final bool isActive;
  final VoidCallback onTap;
  const _StepTile(
      {required this.number,
      required this.text,
      required this.accent,
      required this.isActive,
      required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isActive
                ? accent.withOpacity(0.12)
                : const Color(0xFF111827),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? accent.withOpacity(0.4) : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: isActive ? accent : Colors.white.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text('$number',
                      style: TextStyle(
                          color: isActive ? Colors.white : Colors.white38,
                          fontSize: 12,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text,
                    style: TextStyle(
                        color: isActive ? Colors.white : Colors.white70,
                        fontSize: 14,
                        height: 1.5)),
              ),
            ],
          ),
        ),
      );
}

class _BulletTile extends StatelessWidget {
  final String text;
  final Color color;
  const _BulletTile({required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 6),
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.5)),
            ),
          ],
        ),
      );
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color color;
  const _InfoCard(
      {required this.icon,
      required this.title,
      required this.body,
      required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(body,
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      );
}
