"""
main.py  —  NeuralFit FastAPI Backend FINAL

PIPELINE:
  Morning metrics → readiness_score → PPO(intensity) → coach_logic → exercises
  1. Compute readiness from sleep/HR/fatigue (deterministic)
  2. Build 4-dim state for PPO: [readiness, prev_feedback, experience, goal]
  3. PPO predicts intensity (the ONE thing it's trained to do well)
  4. Apply direct feedback delta on top of PPO intensity
  5. workout_engine uses readiness + intensity + feedback to generate exercises
     (exercise count, sets, rest are ALL deterministic coach logic, not PPO)
  6. Build insight text that ALWAYS matches what was actually prescribed

NO COACH VALIDATOR — it was suppressing intensity incorrectly.
Feedback is applied as a direct additive delta, not through the reward function.
"""

import logging
from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel
import numpy as np
import uvicorn

import database
import workout_engine
from rl_env import compute_readiness
from stable_baselines3 import PPO

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)
logger = logging.getLogger(__name__)

app = FastAPI(title="NeuralFit AI Backend Final", version="4.0.0")

# ── Load PPO model ─────────────────────────────────────────────────────────────
try:
    logger.info("Loading PPO model...")
    fitness_ai_model = PPO.load("ppo_fitness_model")
    logger.info("PPO model loaded OK")
except Exception as e:
    logger.warning(f"PPO load failed: {e}. Using rule-based fallback.")
    fitness_ai_model = None


# ── DB dependency ──────────────────────────────────────────────────────────────
def get_db():
    db = database.SessionLocal()
    try:
        yield db
    finally:
        db.close()


# ── Pydantic schemas ───────────────────────────────────────────────────────────
class UserCreate(BaseModel):
    name: str
    gender: str
    goal: str
    experience_level: str
    weight: float
    height: float
    equipment: str
    focus_area: str

class ReadinessCreate(BaseModel):
    user_id: int
    day_number: int
    sleep_hours: float
    resting_hr: int
    fatigue_level: int

class WorkoutFeedback(BaseModel):
    user_id: int
    day_number: int
    ai_target_intensity: float
    ai_volume_multiplier: float
    ai_rest_duration: float
    user_feedback_rpe: int


# ── Feedback delta table (direct injection, no PPO needed) ────────────────────
_FEEDBACK_INTENSITY_DELTA = {
    -2: +1.5,   # Too Easy → push significantly harder
    -1: +0.7,   # A Little Easy → push a bit 
     0:  0.0,   # Just Right → no change 
     1: -0.7,   # A Little Hard → back off a bit 
     2: -1.5,   # Too Hard → back off significantly
}


# ── Endpoints ──────────────────────────────────────────────────────────────────

@app.post("/api/v1/users/")
def create_user(user: UserCreate, db: Session = Depends(get_db)):
    db_user = database.User(**user.model_dump())
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    logger.info(f"User created: id={db_user.id} name={db_user.name}")
    return {"status": "success", "id": db_user.id, "message": "Profile created!"}


@app.post("/api/v1/sync-readiness/")
def sync_readiness(data: ReadinessCreate, db: Session = Depends(get_db)):
    # ── 1. Save readiness ─────────────────────────────────────────────────────
    db_readiness = database.DailyReadiness(**data.model_dump())
    db.add(db_readiness)
    db.commit()

    # ── 2. Fetch user ─────────────────────────────────────────────────────────
    user = db.query(database.User).filter(database.User.id == data.user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    # ── 3. Fetch yesterday's log ──────────────────────────────────────────────
    prev_log = db.query(database.WorkoutLog).filter(
        database.WorkoutLog.user_id == user.id,
        database.WorkoutLog.day_number == (data.day_number - 1),
    ).first()
    prev_feedback = int(prev_log.user_feedback_rpe) if prev_log else 0

    # ── 4. Compute readiness (0.0–1.0) ───────────────────────────────────────
    readiness = compute_readiness(
        sleep_hours  = data.sleep_hours,
        resting_hr   = float(data.resting_hr),
        fatigue_level = float(data.fatigue_level),
    )
    logger.info(
        f"Day {data.day_number}: sleep={data.sleep_hours}h "
        f"HR={data.resting_hr} fatigue={data.fatigue_level} "
        f"→ readiness={readiness:.3f} prev_rpe={prev_feedback}"
    )

    # ── 5. PPO predicts intensity ─────────────────────────────────────────────
    goal_map = {"Lose Weight": 0.0, "Build Muscle": 1.0, "Keep Fit": 2.0}
    exp_map  = {"Beginner": 0.0, "Intermediate": 1.0, "Advanced": 2.0}
    
    goal_val = goal_map.get(user.goal, 2.0)
    exp_val  = exp_map.get(user.experience_level, 1.0)

    if fitness_ai_model:
        # 4-dim state: [readiness, prev_feedback, experience, goal]
        state = np.array(
            [readiness, float(prev_feedback), exp_val, goal_val],
            dtype=np.float32,
        )
        action, _ = fitness_ai_model.predict(state, deterministic=True)
        ppo_intensity = float(np.clip(action[0], 1.0, 10.0))
    else:
        # Rule-based fallback (always works, same formula as ideal in rl_env)
        exp_lift = {0.0: -0.5, 1.0: 0.0, 2.0: 0.8}.get(exp_val, 0.0)
        ppo_intensity = float(np.clip(2.0 + readiness * 7.0 + exp_lift, 1.0, 10.0))

    # ── 6. Apply feedback delta (DIRECT, no PPO involvement) ─────────────────
    # This is the core feedback loop. No matter what the PPO says,
    # if the user said "Too Hard" yesterday, we reduce by 1.5 immediately.
    fb_delta      = _FEEDBACK_INTENSITY_DELTA.get(prev_feedback, 0.0)
    ai_intensity  = round(float(np.clip(ppo_intensity + fb_delta, 1.0, 10.0)), 1)

    logger.info(
        f"Intensity: PPO={ppo_intensity:.2f} + fb_delta={fb_delta:+.1f} "
        f"→ final={ai_intensity:.1f}"
    )

    # ── 7. Generate exercises (all volume/count/rest logic is in workout_engine)
    exercises = workout_engine.generate_workout_json(
        db          = db,
        user        = user,
        ai_intensity = ai_intensity,
        readiness   = readiness,
        feedback_rpe = prev_feedback,
        day_number  = data.day_number,
    )

    # ── 8. Compute volume multiplier for response (Flutter uses this) ─────────
    # Volume = what fraction of maximum effort today
    # Derived from readiness so it's always consistent
    volume_multiplier = round(0.60 + readiness * 0.80, 2)  # range: 0.60–1.40
    
    if prev_feedback >= 2:
        volume_multiplier = max(0.60, volume_multiplier - 0.15)
    elif prev_feedback <= -2:
        volume_multiplier = min(1.50, volume_multiplier + 0.15)

    # Rest duration from the first exercise (they're all the same)
    rest_duration = exercises[0]["rest_seconds"] if exercises else 60

    # ── 9. Build insight text ─────────────────────────────────────────────────
    insight = _build_insight(
        user         = user,
        readiness    = readiness,
        ai_intensity = ai_intensity,
        volume       = volume_multiplier,
        rest         = rest_duration,
        prev_feedback = prev_feedback,
        exercise_count = len(exercises),
        sets         = exercises[0]["sets"] if exercises else 3,
        day_number   = data.day_number,
    )

    logger.info(
        f"Plan: {len(exercises)} exercises × {exercises[0]['sets'] if exercises else 0} sets "
        f"@ intensity {ai_intensity} · {rest_duration}s rest"
    )

    return {
        "status":            "success",
        "target_intensity":  ai_intensity,
        "volume_multiplier": volume_multiplier,
        "rest_duration":     float(rest_duration),
        "ai_insight_text":   insight,
        "exercises":         exercises,
        "readiness_score":   readiness,
    }


@app.post("/api/v1/log-workout/")
def log_workout(feedback: WorkoutFeedback, db: Session = Depends(get_db)):
    user = db.query(database.User).filter(
        database.User.id == feedback.user_id
    ).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    db_log = database.WorkoutLog(**feedback.model_dump())
    db.add(db_log)

    user.current_day += 1
    next_day = user.current_day
    
    db.commit()

    logger.info(
        f"User {feedback.user_id} day {feedback.day_number} logged "
        f"RPE={feedback.user_feedback_rpe} next_day={next_day}"
    )

    return {"status": "success", "message": "Logged!", "next_day": next_day}


@app.get("/api/v1/health/")
def health():
    return {
        "status":       "ok",
        "model_loaded": fitness_ai_model is not None,
        "version":      "4.0.0",
    }


# ── Insight text builder ───────────────────────────────────────────────────────
def _build_insight(
    user, readiness: float, ai_intensity: float, 
    volume: float, rest: int, prev_feedback: int, 
    exercise_count: int, sets: int, day_number: int,
) -> str:
    """
    Always describes what was ACTUALLY prescribed.
    """
    name     = user.name.split()[0] if user.name else "Athlete"
    vol_pct  = int(volume * 100)
    readiness_pct = int(readiness * 100)

    # ── Opening: prioritize critical readiness, then feedback ─────────────────
    if day_number == 1:
        opening = f"Welcome to NeuralFit, {name}. Day 1 establishes your AI baseline. "
        
    # PRIORITY 1: Critically Low Readiness (Under 40%)
    elif readiness < 0.40:
        opening = (
            f"Your metrics are critically low today, {name} — sleep and fatigue "
            f"point toward recovery. I am overriding previous feedback to protect you. "
        )
        
    # PRIORITY 2: Low / Sub-optimal Readiness (40% - 59%)
    elif readiness < 0.60 and prev_feedback < 0:
        opening = (
            f"Your readiness is on the lower side ({readiness_pct}%) today. Even though yesterday "
            f"felt easy, I'm keeping the volume controlled to respect your recovery. "
        )
    elif readiness < 0.60:
        opening = (
            f"Your metrics are a bit low today, {name} — {readiness_pct}% readiness. "
            f"I've scaled back the session so you can focus on quality and not overtrain. "
        )
        
    # PRIORITY 3: Feedback-driven adjustments (Only triggers if readiness is > 60%)
    elif prev_feedback == -2:
        opening = f"You said yesterday felt too easy, {name} — I've added more volume today. "
    elif prev_feedback == -1:
        opening = f"Yesterday felt a bit easy — I've stepped it up slightly today. "
    elif prev_feedback == 2:
        opening = f"Yesterday pushed you hard, {name} — I've dialled back to protect recovery. "
    elif prev_feedback == 1:
        opening = f"Yesterday was a touch tough — today's slightly more manageable. "
        
    # PRIORITY 4: Standard Moderate to Peak readiness (No extreme feedback)
    elif readiness < 0.80:
        opening = f"Your readiness is moderate today, {name} — {readiness_pct}%. A balanced, standard session ahead. "
    elif readiness >= 0.85:
        opening = f"Great recovery overnight, {name}. Your body is ready to push hard today. "
    else:
        opening = f"Solid recovery, {name} — {readiness_pct}% readiness. Good session ahead. "

    # ── Middle: exactly what was prescribed ───────────────────────────────────
    middle = (
        f"Today's prescription: intensity {ai_intensity}/10 "
        f"with {rest}s rest intervals. "
    )

    # ── Close: what to expect in the session ─────────────────────────────────
    if exercise_count >= 5:
        close = f"{exercise_count} exercises · {sets} sets each. Give it everything."
    elif exercise_count == 4:
        close = f"{exercise_count} exercises · {sets} sets each. Controlled effort."
    else:
        close = f"{exercise_count} exercises · {sets} set{'s' if sets > 1 else ''} each. Quality over quantity today."

    return opening + middle + close


if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)