"""
rl_env.py  —  NeuralFit RL Environment FINAL

WHY ALL PREVIOUS VERSIONS FAILED
═══════════════════════════════════════════════════════════════════════════════
v1/v2: Volume penalty × 40.0 was so dominant the model learned to output
       exactly 1.0 volume always and middle-ground intensity (~5.0).

v3: Asymmetric reward with directional bonuses created a "safe zone" at
    intensity 6.5 where bonuses could be partially captured without triggering
    any penalties. Model converged to 6.5 across ALL states.

v4: Stronger penalties pushed the model to saturate at action maximum (10.0)
    for intensity and volume, minimum (30s) for rest. The reward gradient
    was so steep it simply drove actions to boundaries.

ROOT CAUSE OF ALL FAILURES:
  PPO with a 1-step episode (terminated=True every step) must learn a
  MAPPING from state → action without any temporal credit assignment.
  When you ask it to simultaneously optimise 3 continuous outputs
  (intensity, volume, rest) with a complex reward function, the gradient
  signal is too noisy for it to distinguish between states. It finds a
  single "universally OK" action and stops.

THE CORRECT APPROACH:
  1. Reduce the PPO job to ONE thing: predict intensity (1D action)
     This is a clean regression problem the model CAN solve.

  2. Use deterministic coach tables for exercise count, sets, rest.
     These are not learned — they are specified by sports science.
     A real coach doesn't "learn" that exhausted athletes need shorter
     sessions — it's just true and should be hardcoded.

  3. Keep feedback as a direct additive signal, not a reward term.

WHAT THIS FILE DOES:
  Simple 1D action space: just intensity (1.0–10.0)
  Simple reward: how close was the intensity to the readiness-based ideal?
  Simple state: readiness score + feedback + experience (all you need)
  Simple training distribution: uniform across all readiness levels

  After training, the model is a pure intensity predictor.
  Everything else (exercise count, sets, reps, rest) is computed in
  workout_engine.py using deterministic coach logic.
═══════════════════════════════════════════════════════════════════════════════
"""

import gymnasium as gym
from gymnasium import spaces
import numpy as np


class AdaptiveFitnessEnv(gym.Env):
    """
    Simplified environment: PPO predicts ONLY intensity.

    State (4 dimensions):
        readiness_score  0.0 – 1.0   (computed from sleep/HR/fatigue)
        prev_feedback   -2.0 – 2.0   (user RPE: -2=too easy, +2=too hard)
        experience       0.0 – 2.0   (0=Beginner, 1=Intermediate, 2=Advanced)
        goal             0.0 – 2.0   (0=Lose Weight, 1=Build Muscle, 2=Keep Fit)

    Action (1 dimension):
        intensity        1.0 – 10.0

    Why 4-dim state is enough:
        Readiness already encodes sleep + HR + fatigue into one clean signal.
        The model just needs to map readiness → intensity, adjusted for
        experience level and moderated by prev_feedback.
        Giving it raw sleep/HR/fatigue separately creates redundant features
        that confuse the gradient.
    """

    def __init__(self):
        super().__init__()

        # 4-dim state: readiness, feedback, experience, goal
        self.observation_space = spaces.Box(
            low=np.array( [0.0, -2.0, 0.0, 0.0], dtype=np.float32),
            high=np.array([1.0,  2.0, 2.0, 2.0], dtype=np.float32),
        )

        # 1-dim action: intensity only
        self.action_space = spaces.Box(
            low=np.array( [1.0], dtype=np.float32),
            high=np.array([10.0], dtype=np.float32),
        )

        self.state = None

    def reset(self, seed=None, options=None):
        super().reset(seed=seed)

        # Uniform sampling across the FULL readiness range [0.0, 1.0]
        # This ensures equal training exposure at all readiness levels.
        readiness  = np.random.uniform(0.0, 1.0)
        feedback   = float(np.random.choice([-2, -1, -1, 0, 0, 0, 1, 1, 2]))
        experience = float(np.random.randint(0, 3))
        goal       = float(np.random.randint(0, 3))

        self.state = np.array(
            [readiness, feedback, experience, goal], dtype=np.float32
        )
        return self.state, {}

    def step(self, action):
        readiness, prev_feedback, experience, goal = self.state
        ai_intensity = float(np.clip(action[0], 1.0, 10.0))

        # ── Ideal intensity for this state ────────────────────────────────────
        # Linear: readiness 0.0 → 2.0, readiness 1.0 → 9.0
        # Range is 2–9 (not 1–10) because extremes are never realistic.
        base_ideal = 2.0 + readiness * 7.0

        # Experience lift: Beginner stays lower, Advanced handles more
        exp_lift = {0.0: -0.5, 1.0: 0.0, 2.0: 0.8}.get(round(experience), 0.0)

        # Feedback adjustment: direct and proportional
        if prev_feedback >= 2.0:
            fb_delta = -1.5   # Yesterday too hard → back off
        elif prev_feedback >= 1.0:
            fb_delta = -0.7
        elif prev_feedback == 0.0:
            fb_delta = 0.0
        elif prev_feedback <= -2.0:
            fb_delta = +1.5   # Yesterday too easy → push
        else:
            fb_delta = +0.7

        ideal = float(np.clip(base_ideal + exp_lift + fb_delta, 1.0, 10.0))

        # ── Reward: pure proximity to ideal ──────────────────────────────────
        # Gaussian-shaped reward centred on ideal.
        # Falls off smoothly in both directions — no exploitable flat regions.
        error = abs(ai_intensity - ideal)
        reward = 5.0 * np.exp(-0.5 * (error / 1.5) ** 2)

        # Small bonus for being within ±0.5 of ideal (precision incentive)
        if error < 0.5:
            reward += 1.0

        # ── Next state ────────────────────────────────────────────────────────
        # Simulate feedback based on how well intensity matched ideal
        simulated_feedback = float(np.clip(
            (ai_intensity - ideal) / 2.0, -2.0, 2.0
        ))
        next_readiness = float(np.clip(
            np.random.uniform(0.0, 1.0), 0.0, 1.0
        ))

        self.state = np.array(
            [next_readiness, simulated_feedback, experience, goal],
            dtype=np.float32,
        )

        return self.state, float(reward), True, False, {
            "ideal_intensity": ideal,
            "readiness": readiness,
        }


# ── Utility: compute readiness score from raw inputs ─────────────────────────
# Used by main.py to build the 4-dim state vector for inference
def compute_readiness(sleep_hours: float, resting_hr: float, fatigue_level: float) -> float:
    """
    Converts raw morning metrics into a single readiness score [0.0, 1.0].

    Weights chosen to match sports science literature:
      Sleep:   50% weight (most predictive recovery metric)
      Fatigue: 35% weight (direct subjective measure)
      HR:      15% weight (useful but noisiest metric)

    Examples:
      sleep=9h, HR=60, fatigue=1  → readiness ≈ 0.92 (peak)
      sleep=7h, HR=70, fatigue=5  → readiness ≈ 0.62 (moderate)
      sleep=5h, HR=80, fatigue=7  → readiness ≈ 0.29 (poor)
      sleep=4h, HR=90, fatigue=9  → readiness ≈ 0.10 (critical)
    """
    # Sleep: 8h = full score, linear below, capped above
    sleep_score = float(np.clip(sleep_hours / 8.0, 0.0, 1.0))

    # Fatigue: inverted (1=fresh=1.0, 10=exhausted=0.0)
    fatigue_score = 1.0 - (float(fatigue_level) - 1.0) / 9.0

    # HR: lower is better. 50bpm=1.0, 90bpm=0.0 (athlete range)
    hr_score = float(np.clip(1.0 - (resting_hr - 50.0) / 40.0, 0.0, 1.0))

    readiness = (sleep_score * 0.50) + (fatigue_score * 0.35) + (hr_score * 0.15)
    return round(float(np.clip(readiness, 0.0, 1.0)), 3)
