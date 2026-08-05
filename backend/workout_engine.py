import random
import logging
from sqlalchemy.orm import Session
from database import ExerciseLibrary, User

logger = logging.getLogger(__name__)

_TIMED_KEYWORDS = {
    "plank", "hold", "wall sit", "dead bug", "superman hold",
    "bird dog", "flutter kicks", "mountain climbers", "isometric",
    "glute bridge hold", "hollow body", "l-sit",
}

def generate_workout_json(
    db: Session,
    user: User,
    ai_intensity: float,
    readiness: float,
    feedback_rpe: int,
    day_number: int = 1,
) -> list[dict]:
    """
    Main entry point. Generates the full workout plan.
    Args:
        ai_intensity: PPO model output (1.0–10.0)
        readiness:    computed readiness score (0.0–1.0)
        feedback_rpe: yesterday's user feedback (-2 to +2)
        day_number:   used for exercise rotation
    """
    # ── Step 1: Compute session parameters from coach tables ──────────────────
    params = _compute_session_params(readiness, feedback_rpe, user, ai_intensity)

    logger.info(
        f"Session params: exercises={params['exercise_count']} "
        f"sets={params['sets']} rest={params['rest_seconds']}s "
        f"reps_range={params['rep_range']} "
        f"(readiness={readiness:.2f} rpe={feedback_rpe} intensity={ai_intensity:.1f})"
    )

    # ── Step 2: Select exercises ───────────────────────────────────────────────
    exercises = _select_exercises(
        db, user, ai_intensity, params["exercise_count"], day_number
    )

    # ── Step 3: Build the workout plan ────────────────────────────────────────
    plan = []
    for ex in exercises:
        reps_str = _compute_reps(ex, params, user.goal)
        plan.append({
            "name":             ex.name,
            "target_muscle":    ex.target_muscle,
            "sets":             params["sets"],
            "reps_or_duration": reps_str,
            "rest_seconds":     params["rest_seconds"],
        })

    return plan


def _compute_session_params(
    readiness: float,
    feedback_rpe: int,
    user: User,
    ai_intensity: float,
) -> dict:
    """
    Pure deterministic coach logic. No PPO involvement.
    Returns: exercise_count, sets, rest_seconds, rep_range
    """
    # ── Base values from readiness ────────────────────────────────────────────
    if readiness < 0.35:
        # Low recovery: minimum session, longest rest
        base_exercises = 3
        base_sets      = 2
        base_rest      = 90  # Updated logic: 90s for poor metrics
        rep_range      = (8, 12)
    elif readiness < 0.60:
        # Moderate recovery: standard session, medium rest
        base_exercises = 4
        base_sets      = 3
        base_rest      = 60  # Updated logic: 60s for moderate metrics
        rep_range      = (10, 14)
    elif readiness < 0.85:
        # Good recovery: productive session, short rest
        base_exercises = 6
        base_sets      = 4
        base_rest      = 45  # Updated logic: 45s for good metrics
        rep_range      = (10, 15)
    else:
        # Peak recovery: full push session, short rest
        base_exercises = 7
        base_sets      = 5
        base_rest      = 30  # Updated logic: 30s for peak metrics
        rep_range      = (10, 15)

    # ── Apply RPE feedback modifier ───────────────────────────────────────────
    # This is the key feedback loop: direct, immediate, predictable
    fb = int(feedback_rpe)
    ex_delta   = 0
    sets_delta = 0

    if fb <= -2:       # Too Easy yesterday
        ex_delta   = +1
        sets_delta = +1
    elif fb == -1:     # A Little Easy
        ex_delta   = +1
    elif fb == 0:      # Just Right
        pass
    elif fb == 1:      # A Little Hard
        ex_delta   = -1
    elif fb >= 2:      # Too Hard yesterday
        ex_delta   = -1
        sets_delta = -1

    exercise_count = max(3, min(6, base_exercises + ex_delta))
    sets           = max(1, min(5, base_sets + sets_delta))

    # ── Apply experience modifier ─────────────────────────────────────────────
    exp = user.experience_level
    if exp == "Beginner":
        sets           = max(1, sets - 1)
        exercise_count = max(3, exercise_count - 1)
    elif exp == "Advanced":
        sets           = min(5, sets + 1)

    # ── Apply goal modifier to rest ───────────────────────────────────────────
    if user.goal == "Build Muscle":
        base_rest = min(120, base_rest + 15)  # Muscle needs full ATP recovery
        rep_range = (6, 10)                   # Lower reps, heavier load
    elif user.goal == "Lose Weight":
        base_rest = max(20, base_rest - 10)   # Lowered max boundary to allow 20s rest
        rep_range = (15, 20)                  # Higher reps, metabolic stress
    # Keep Fit: use defaults from readiness table

    # ── High intensity rest rule removed to enforce user readiness logic ──────

    # ── Snap rest to nearest 5s for clean UX ──────────────────────────────────
    rest_seconds = int(round(base_rest / 5.0) * 5)

    return {
        "exercise_count": exercise_count,
        "sets":           sets,
        "rest_seconds":   rest_seconds,
        "rep_range":      rep_range,
    }


def _select_exercises(
    db: Session,
    user: User,
    ai_intensity: float,
    count: int,
    day_number: int,
) -> list:
    """Select exercises matching goal, equipment, focus area, and difficulty."""
    # ── Build query ───────────────────────────────────────────────────────────
    query = db.query(ExerciseLibrary).filter(
        ExerciseLibrary.primary_goal == user.goal
    )
    
    if user.equipment == "No Equipment (Bodyweight)":
        query = query.filter(ExerciseLibrary.is_bodyweight == True)

    exercises = query.all()

    # Focus area filter (with relaxed fallback)
    if user.focus_area and user.focus_area != "Full Body" and len(exercises) >= count:
        focused = [
            ex for ex in exercises
            if ex.target_muscle in {user.focus_area, "Full Body", "Core"}
        ]
        if len(focused) >= count:
            exercises = focused

    # ── Failsafe cascade ──────────────────────────────────────────────────────
    if len(exercises) < 3:
        exercises = db.query(ExerciseLibrary).filter(
            ExerciseLibrary.primary_goal == user.goal
        ).all()
        
    if len(exercises) < 3:
        exercises = db.query(ExerciseLibrary).all()

    if not exercises:
        return []

    # ── Difficulty filter: wide window so we always get enough ───────────────
    exp_offset = {"Beginner": -1.5, "Intermediate": 0.0, "Advanced": 1.5}.get(
        user.experience_level, 0.0
    )
    
    min_diff = max(1.0, ai_intensity - 2.5 + exp_offset)
    max_diff = min(10.0, ai_intensity + 3.0 + exp_offset)

    suitable = [ex for ex in exercises if min_diff <= ex.base_difficulty <= max_diff]

    if len(suitable) < count:
        # Widen until we have enough
        suitable = sorted(exercises, key=lambda e: abs(e.base_difficulty - ai_intensity))

    # ── Day-based rotation seed (same day = same workout, prevents randomness) ─
    random.seed(day_number * 37 + user.id * 13)

    # ── Select with muscle variety (max 2 per muscle group) ──────────────────
    selected = _diverse_sample(suitable, count)
    
    random.seed()  # restore true randomness
    return selected[:count]


def _diverse_sample(candidates: list, count: int) -> list:
    """Sample with muscle group diversity constraint."""
    shuffled = list(candidates)
    random.shuffle(shuffled)
    
    selected      = []
    muscle_counts = {}

    for ex in shuffled:
        if len(selected) >= count:
            break
        
        muscle = ex.target_muscle or "Full Body"
        if muscle_counts.get(muscle, 0) < 2:
            selected.append(ex)
            muscle_counts[muscle] = muscle_counts.get(muscle, 0) + 1

    # Fill without diversity constraint if needed
    for ex in shuffled:
        if len(selected) >= count:
            break
        if ex not in selected:
            selected.append(ex)

    return selected


def _compute_reps(ex, params: dict, goal: str) -> str:
    """Compute the reps or duration string for one exercise."""
    is_timed = _is_timed(ex.name)
    rep_min, rep_max = params["rep_range"]
    sets = params["sets"]

    if is_timed:
        # Hold duration scales with sets and difficulty
        if sets >= 3:
            hold_secs = 30
        elif sets == 2:
            hold_secs = 20
        else:
            hold_secs = 15
        return f"{hold_secs} seconds"

    # Mid-point of rep range
    reps = (rep_min + rep_max) // 2

    if goal == "Build Muscle":
        # Show RIR (Reps In Reserve) for muscle building
        if sets >= 4:
            rir = 0
        elif sets >= 3:
            rir = 1
        else:
            rir = 2
        return f"{reps} reps ({rir} RiR)"
    else:
        return f"{reps} reps"


def _is_timed(name: str) -> bool:
    return any(kw in name.lower() for kw in _TIMED_KEYWORDS)