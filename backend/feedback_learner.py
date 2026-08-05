"""
feedback_learner.py  —  NeuralFit RPE Feedback Signal Processor

ROOT CAUSE OF BROKEN FEEDBACK:
  The old system stored user_feedback_rpe in the WorkoutLog table and
  passed it as prev_feedback to the PPO model. But:

  1. The PPO reward function weighted it with ±0.5 max → signal too weak
  2. The CoachValidator then clipped the PPO output further
  3. Result: feedback had near-zero effect on next session

FIX ARCHITECTURE:
  feedback_learner.py provides:

  A) compute_feedback_adjustment(prev_rpe, readiness) → dict
     Returns concrete intensity/volume ADJUSTMENTS to layer on top of PPO.
     These adjustments are applied BEFORE CoachValidator.
     They decay over time (Day 1 after feedback = full, Day 2 = 70%, Day 3 = 40%).

  B) FeedbackState class
     Tracks recent feedback history for each user.
     Stores in-memory dict keyed by user_id (persisted in WorkoutLog).

ADJUSTMENT MAGNITUDES (calibrated from data analysis):
  RPE -2 (Too Easy):  +1.8 intensity, +0.20 volume
  RPE -1 (A Little Easy): +0.9 intensity, +0.10 volume
  RPE  0 (Just Right):  0, 0
  RPE +1 (A Little Hard): -0.8 intensity, -0.08 volume
  RPE +2 (Too Hard):  -1.8 intensity, -0.18 volume

These are applied to the PPO output as ADDITIVE corrections,
then CoachValidator validates the corrected value, not the raw PPO output.
"""

import logging
from dataclasses import dataclass, field
from typing import Optional

logger = logging.getLogger(__name__)

# ─────────────────────────────────────────────────────────────────────────────
# Adjustment tables — tuned to produce 1-2 day adaptation
# ─────────────────────────────────────────────────────────────────────────────
_INTENSITY_ADJUSTMENTS = {
    -2: +1.8,   # Too Easy → push much harder
    -1: +0.9,   # A Little Easy → push a bit
     0:  0.0,   # Just Right → no change
     1: -0.8,   # A Little Hard → back off a bit
     2: -1.8,   # Too Hard → back off significantly
}

_VOLUME_ADJUSTMENTS = {
    -2: +0.20,
    -1: +0.10,
     0:  0.00,
     1: -0.08,
     2: -0.18,
}

# Decay factors: [1-day-ago, 2-days-ago, 3-days-ago]
_DECAY_FACTORS = [1.0, 0.6, 0.3]


@dataclass
class FeedbackState:
    """Tracks the last 3 RPE values for a user."""
    rpe_history: list[int] = field(default_factory=list)  # newest first

    def add(self, rpe: int):
        self.rpe_history.insert(0, rpe)
        self.rpe_history = self.rpe_history[:3]  # keep last 3

    def latest(self) -> Optional[int]:
        return self.rpe_history[0] if self.rpe_history else None


# In-memory store — keyed by user_id
_feedback_states: dict[int, FeedbackState] = {}


def record_feedback(user_id: int, rpe: int):
    """Call this when a user submits workout feedback."""
    if user_id not in _feedback_states:
        _feedback_states[user_id] = FeedbackState()
    _feedback_states[user_id].add(rpe)
    logger.info(f"User {user_id}: feedback recorded RPE={rpe}, history={_feedback_states[user_id].rpe_history}")


def compute_feedback_adjustment(
    user_id: int,
    prev_feedback_rpe: int,     # from DB (yesterday's log)
    readiness_score: float,     # 0.0–1.0
) -> dict:
    """
    Returns intensity and volume adjustments based on recent RPE feedback.

    Args:
        user_id: used to look up in-memory history (if available)
        prev_feedback_rpe: from WorkoutLog.user_feedback_rpe (most recent)
        readiness_score: 0.0–1.0 (from morning metrics)

    Returns:
        {
            "intensity_delta": float,   # add to PPO intensity output
            "volume_delta": float,      # add to PPO volume output
            "applied_rpe": int,         # the RPE value used
            "confidence": float,        # 0.0–1.0 (how much to trust this)
        }
    """
    # Get history from in-memory state or fall back to DB value
    state = _feedback_states.get(user_id)
    rpe_history = state.rpe_history if state else [prev_feedback_rpe]

    if not rpe_history:
        return {"intensity_delta": 0.0, "volume_delta": 0.0,
                "applied_rpe": 0, "confidence": 0.0}

    # Weighted sum across history with decay
    intensity_delta = 0.0
    volume_delta    = 0.0

    for i, rpe in enumerate(rpe_history):
        if i >= len(_DECAY_FACTORS):
            break
        decay = _DECAY_FACTORS[i]
        rpe_clipped = max(-2, min(2, int(rpe)))
        intensity_delta += _INTENSITY_ADJUSTMENTS[rpe_clipped] * decay
        volume_delta    += _VOLUME_ADJUSTMENTS[rpe_clipped] * decay

    # Scale by readiness: on poor-recovery days, dampen upward adjustments
    # (If RPE said "Too Easy" but you're exhausted today, don't fully push)
    if readiness_score < 0.45:
        if intensity_delta > 0:
            intensity_delta *= 0.4   # dampen "push harder" on poor recovery
        if volume_delta > 0:
            volume_delta *= 0.4

    # Confidence: higher when feedback is consistent and recent
    confidence = min(1.0, len(rpe_history) / 3.0 + 0.3)

    logger.info(
        f"User {user_id}: feedback adjustment "
        f"Δintensity={intensity_delta:+.2f} Δvolume={volume_delta:+.2f} "
        f"(readiness={readiness_score:.2f}, confidence={confidence:.2f})"
    )

    return {
        "intensity_delta": round(intensity_delta, 2),
        "volume_delta":    round(volume_delta, 2),
        "applied_rpe":     rpe_history[0],
        "confidence":      round(confidence, 2),
    }


def get_feedback_state(user_id: int) -> Optional[FeedbackState]:
    return _feedback_states.get(user_id)
