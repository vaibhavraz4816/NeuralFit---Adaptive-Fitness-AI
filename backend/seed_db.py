from database import SessionLocal, ExerciseLibrary # type: ignore

def seed_exercises():
    db = SessionLocal()
    
    # Clear out any old exercises to prevent duplicates and ensure a fresh start
    db.query(ExerciseLibrary).delete()
    db.commit()

    # The massive, categorized library for the AI Engine
    initial_exercises = [
        # ==========================================
        # 1. LOSE WEIGHT (Cardio / HIIT / Metabolic)
        # ==========================================
        # Bodyweight
        {"name": "Burpees", "primary_goal": "Lose Weight", "base_difficulty": 8.5, "target_muscle": "Full Body", "is_bodyweight": True},
        {"name": "Jumping Jacks", "primary_goal": "Lose Weight", "base_difficulty": 3.0, "target_muscle": "Full Body", "is_bodyweight": True},
        {"name": "Mountain Climbers", "primary_goal": "Lose Weight", "base_difficulty": 6.0, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "High Knees", "primary_goal": "Lose Weight", "base_difficulty": 5.0, "target_muscle": "Lower Body", "is_bodyweight": True},
        {"name": "Squat Jumps", "primary_goal": "Lose Weight", "base_difficulty": 7.0, "target_muscle": "Lower Body", "is_bodyweight": True},
        {"name": "Skater Jumps", "primary_goal": "Lose Weight", "base_difficulty": 6.5, "target_muscle": "Lower Body", "is_bodyweight": True},
        {"name": "Plank Jacks", "primary_goal": "Lose Weight", "base_difficulty": 5.5, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Shadow Boxing", "primary_goal": "Lose Weight", "base_difficulty": 4.5, "target_muscle": "Upper Body", "is_bodyweight": True},
        
        # Equipment / Weights
        {"name": "Kettlebell Swings", "primary_goal": "Lose Weight", "base_difficulty": 7.5, "target_muscle": "Full Body", "is_bodyweight": False},
        {"name": "Dumbbell Thrusters", "primary_goal": "Lose Weight", "base_difficulty": 8.0, "target_muscle": "Full Body", "is_bodyweight": False},
        {"name": "Battle Ropes", "primary_goal": "Lose Weight", "base_difficulty": 8.5, "target_muscle": "Upper Body", "is_bodyweight": False},
        {"name": "Rowing Machine", "primary_goal": "Lose Weight", "base_difficulty": 7.0, "target_muscle": "Full Body", "is_bodyweight": False},
        {"name": "Box Jumps", "primary_goal": "Lose Weight", "base_difficulty": 7.5, "target_muscle": "Lower Body", "is_bodyweight": False},
        {"name": "Medicine Ball Slams", "primary_goal": "Lose Weight", "base_difficulty": 6.5, "target_muscle": "Full Body", "is_bodyweight": False},
        {"name": "Treadmill Sprints", "primary_goal": "Lose Weight", "base_difficulty": 8.0, "target_muscle": "Lower Body", "is_bodyweight": False},
        {"name": "Dumbbell Snatch", "primary_goal": "Lose Weight", "base_difficulty": 7.5, "target_muscle": "Full Body", "is_bodyweight": False},

        # ==========================================
        # 2. BUILD MUSCLE (Hypertrophy / Strength)
        # ==========================================
        # Bodyweight
        {"name": "Push-ups", "primary_goal": "Build Muscle", "base_difficulty": 5.0, "target_muscle": "Upper Body", "is_bodyweight": True},
        {"name": "Pull-ups", "primary_goal": "Build Muscle", "base_difficulty": 8.0, "target_muscle": "Upper Body", "is_bodyweight": True},
        {"name": "Pike Push-ups", "primary_goal": "Build Muscle", "base_difficulty": 6.5, "target_muscle": "Upper Body", "is_bodyweight": True},
        {"name": "Diamond Push-ups", "primary_goal": "Build Muscle", "base_difficulty": 7.0, "target_muscle": "Upper Body", "is_bodyweight": True},
        {"name": "Dips", "primary_goal": "Build Muscle", "base_difficulty": 7.0, "target_muscle": "Upper Body", "is_bodyweight": True},
        {"name": "Bodyweight Squats", "primary_goal": "Build Muscle", "base_difficulty": 4.0, "target_muscle": "Lower Body", "is_bodyweight": True},
        {"name": "Walking Lunges", "primary_goal": "Build Muscle", "base_difficulty": 5.5, "target_muscle": "Lower Body", "is_bodyweight": True},
        {"name": "Pistol Squats", "primary_goal": "Build Muscle", "base_difficulty": 9.0, "target_muscle": "Lower Body", "is_bodyweight": True},
        {"name": "Bulgarian Split Squats (Bodyweight)", "primary_goal": "Build Muscle", "base_difficulty": 6.5, "target_muscle": "Lower Body", "is_bodyweight": True},
        {"name": "Glute Bridges", "primary_goal": "Build Muscle", "base_difficulty": 3.5, "target_muscle": "Lower Body", "is_bodyweight": True},
        {"name": "Inverted Rows", "primary_goal": "Build Muscle", "base_difficulty": 6.0, "target_muscle": "Upper Body", "is_bodyweight": True},

        # Equipment / Weights
        {"name": "Barbell Bench Press", "primary_goal": "Build Muscle", "base_difficulty": 7.5, "target_muscle": "Upper Body", "is_bodyweight": False},
        {"name": "Dumbbell Shoulder Press", "primary_goal": "Build Muscle", "base_difficulty": 6.5, "target_muscle": "Upper Body", "is_bodyweight": False},
        {"name": "Lat Pulldowns", "primary_goal": "Build Muscle", "base_difficulty": 5.5, "target_muscle": "Upper Body", "is_bodyweight": False},
        {"name": "Barbell Squats", "primary_goal": "Build Muscle", "base_difficulty": 8.5, "target_muscle": "Lower Body", "is_bodyweight": False},
        {"name": "Deadlifts", "primary_goal": "Build Muscle", "base_difficulty": 9.0, "target_muscle": "Full Body", "is_bodyweight": False},
        {"name": "Leg Press", "primary_goal": "Build Muscle", "base_difficulty": 6.0, "target_muscle": "Lower Body", "is_bodyweight": False},
        {"name": "Dumbbell Bicep Curls", "primary_goal": "Build Muscle", "base_difficulty": 4.0, "target_muscle": "Upper Body", "is_bodyweight": False},
        {"name": "Tricep Cable Pushdowns", "primary_goal": "Build Muscle", "base_difficulty": 4.5, "target_muscle": "Upper Body", "is_bodyweight": False},
        {"name": "Leg Extensions", "primary_goal": "Build Muscle", "base_difficulty": 5.0, "target_muscle": "Lower Body", "is_bodyweight": False},
        {"name": "Seated Cable Rows", "primary_goal": "Build Muscle", "base_difficulty": 5.5, "target_muscle": "Upper Body", "is_bodyweight": False},
        {"name": "Romanian Deadlifts (RDLs)", "primary_goal": "Build Muscle", "base_difficulty": 7.0, "target_muscle": "Lower Body", "is_bodyweight": False},
        {"name": "Dumbbell Lateral Raises", "primary_goal": "Build Muscle", "base_difficulty": 5.0, "target_muscle": "Upper Body", "is_bodyweight": False},

        # ==========================================
        # 3. KEEP FIT (Core / Mobility / Endurance)
        # ==========================================
        # Bodyweight
        {"name": "Plank", "primary_goal": "Keep Fit", "base_difficulty": 6.0, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Russian Twists", "primary_goal": "Keep Fit", "base_difficulty": 5.5, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Dead Bug", "primary_goal": "Keep Fit", "base_difficulty": 4.0, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Bird-Dog", "primary_goal": "Keep Fit", "base_difficulty": 3.0, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Bicycle Crunches", "primary_goal": "Keep Fit", "base_difficulty": 5.0, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Leg Raises", "primary_goal": "Keep Fit", "base_difficulty": 5.5, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Superman Holds", "primary_goal": "Keep Fit", "base_difficulty": 4.5, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Arm Circles", "primary_goal": "Keep Fit", "base_difficulty": 1.5, "target_muscle": "Upper Body", "is_bodyweight": True},
        {"name": "Inchworms", "primary_goal": "Keep Fit", "base_difficulty": 4.0, "target_muscle": "Full Body", "is_bodyweight": True},
        {"name": "Cat-Cow Stretches", "primary_goal": "Keep Fit", "base_difficulty": 1.0, "target_muscle": "Core", "is_bodyweight": True},
        {"name": "Side Planks", "primary_goal": "Keep Fit", "base_difficulty": 6.5, "target_muscle": "Core", "is_bodyweight": True},

        # Equipment / Weights
        {"name": "Resistance Band Pull-Aparts", "primary_goal": "Keep Fit", "base_difficulty": 3.0, "target_muscle": "Upper Body", "is_bodyweight": False},
        {"name": "Goblet Squats", "primary_goal": "Keep Fit", "base_difficulty": 5.0, "target_muscle": "Lower Body", "is_bodyweight": False},
        {"name": "Cable Woodchoppers", "primary_goal": "Keep Fit", "base_difficulty": 6.0, "target_muscle": "Core", "is_bodyweight": False},
        {"name": "Medicine Ball Russian Twists", "primary_goal": "Keep Fit", "base_difficulty": 6.5, "target_muscle": "Core", "is_bodyweight": False},
        {"name": "Dumbbell Lunges", "primary_goal": "Keep Fit", "base_difficulty": 6.0, "target_muscle": "Lower Body", "is_bodyweight": False},
        {"name": "Swiss Ball Crunches", "primary_goal": "Keep Fit", "base_difficulty": 4.5, "target_muscle": "Core", "is_bodyweight": False},
        {"name": "Farmer's Walk", "primary_goal": "Keep Fit", "base_difficulty": 6.0, "target_muscle": "Full Body", "is_bodyweight": False},
    ]

    for ex_data in initial_exercises:
        new_exercise = ExerciseLibrary(**ex_data)
        db.add(new_exercise)

    db.commit()
    db.close()
    print(f"✅ Successfully added {len(initial_exercises)} dynamic exercises to the AI Library!")

if __name__ == "__main__":
    seed_exercises()