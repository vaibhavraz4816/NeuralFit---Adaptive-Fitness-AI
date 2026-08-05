"""
database.py  —  NeuralFit SQLAlchemy models (v3.0)

Changes from v2:
  - WorkoutLog: added `shaped_reward` column (float) to store the
    learning system's computed reward for each session
  - WorkoutLog: added `rl_contribution` column (float) to record
    how much of the final prescription came from the RL model vs. validator
  - New table: FeedbackEpisode — stores the full 14-dim state vector
    alongside action and reward for offline analysis and fine-tuning
    (mirrors what ExperienceReplayBuffer writes to JSONL, but in SQL
    so you can run analytics queries against it)
  - All secrets remain in .env via config.py
"""

from sqlalchemy import (
    Column, Integer, String, Float, ForeignKey, Boolean, Text, DateTime
)
from sqlalchemy.orm import declarative_base, sessionmaker
from sqlalchemy import create_engine
from datetime import datetime

from config import settings

engine = create_engine(
    settings.database_url,
    pool_pre_ping=True,
)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()


# ── Models ────────────────────────────────────────────────────────────────────

class User(Base):
    __tablename__ = "users"
    id               = Column(Integer, primary_key=True, index=True)
    name             = Column(String, index=True)
    gender           = Column(String)
    goal             = Column(String)
    experience_level = Column(String)
    weight           = Column(Float)
    height           = Column(Float)
    current_day      = Column(Integer, default=1)
    equipment        = Column(String)
    focus_area       = Column(String)


class ExerciseLibrary(Base):
    __tablename__    = "exercise_library"
    id               = Column(Integer, primary_key=True, index=True)
    name             = Column(String, index=True)
    primary_goal     = Column(String)
    base_difficulty  = Column(Float)
    target_muscle    = Column(String)
    is_bodyweight    = Column(Boolean, default=True)


class DailyReadiness(Base):
    __tablename__  = "daily_readiness"
    id             = Column(Integer, primary_key=True, index=True)
    user_id        = Column(Integer, ForeignKey("users.id"))
    day_number     = Column(Integer)
    sleep_hours    = Column(Float)
    resting_hr     = Column(Integer)
    fatigue_level  = Column(Integer)


class ExerciseHistory(Base):
    __tablename__  = "exercise_history"
    id             = Column(Integer, primary_key=True, index=True)
    user_id        = Column(Integer, ForeignKey("users.id"))
    day_number     = Column(Integer)
    exercise_name  = Column(String)


class WorkoutLog(Base):
    __tablename__        = "workout_logs"
    id                   = Column(Integer, primary_key=True, index=True)
    user_id              = Column(Integer, ForeignKey("users.id"))
    day_number           = Column(Integer)
    ai_target_intensity  = Column(Float)
    ai_volume_multiplier = Column(Float)
    ai_rest_duration     = Column(Float)
    user_feedback_rpe    = Column(Integer)   # -2 … +2

    # v3 additions
    shaped_reward        = Column(Float, nullable=True)   # feedback_learner computed reward
    rl_contribution      = Column(Float, nullable=True)   # 0–1: how much came from RL
    readiness_score      = Column(Float, nullable=True)   # 0–1 physiology readiness


class FeedbackEpisode(Base):
    """
    Full 14-dim state vector + action + reward stored per completed workout.
    Mirrors ExperienceReplayBuffer JSONL but in SQL for queryability.
    """
    __tablename__   = "feedback_episodes"
    id              = Column(Integer, primary_key=True, index=True)
    user_id         = Column(Integer, ForeignKey("users.id"), index=True)
    day_number      = Column(Integer)
    created_at      = Column(DateTime, default=datetime.utcnow)

    # State: stored as comma-separated float string for portability
    state_vector    = Column(Text)     # "0.1,8.0,60.0,3.0,..." (14 values)
    action_vector   = Column(Text)     # "6.5,1.1,45.0"
    shaped_reward   = Column(Float)
    feedback_rpe    = Column(Integer)
    readiness       = Column(Float)


Base.metadata.create_all(bind=engine)
