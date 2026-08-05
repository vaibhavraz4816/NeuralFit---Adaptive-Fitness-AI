"""
train_rl.py  —  NeuralFit PPO Training FINAL

The model now has ONE job: predict the right intensity for a given readiness.
This is achievable with PPO. Everything else (exercises, sets, rest) is handled
by deterministic coach logic in workout_engine.py.

Expected diagnostic output after training:
  readiness=0.10  → intensity ≈ 2.0–3.0
  readiness=0.30  → intensity ≈ 3.5–4.5
  readiness=0.50  → intensity ≈ 5.0–6.0
  readiness=0.70  → intensity ≈ 6.5–7.5
  readiness=0.90  → intensity ≈ 8.0–9.0
"""

import os
import numpy as np
import torch
from stable_baselines3 import PPO
from stable_baselines3.common.env_checker import check_env
from stable_baselines3.common.monitor import Monitor
from stable_baselines3.common.callbacks import EvalCallback, CheckpointCallback
from stable_baselines3.common.vec_env import DummyVecEnv

from rl_env import AdaptiveFitnessEnv, compute_readiness


def pre_training_sanity_check():
    """
    Verify the reward landscape BEFORE training.
    Checks that the optimal action for each readiness level is unique,
    not a single universal value.
    """
    print("\n" + "="*60)
    print("PRE-TRAINING SANITY CHECK")
    print("="*60)

    env = AdaptiveFitnessEnv()
    test_cases = [
        # (readiness, feedback, experience, goal, expected_ideal_range)
        (0.10, 0.0, 1.0, 1.0, (1.5, 3.5)),   # Low readiness → low intensity
        (0.50, 0.0, 1.0, 1.0, (4.5, 6.5)),   # Medium → medium
        (0.90, 0.0, 1.0, 1.0, (7.5, 9.5)),   # High → high
        (0.90, 2.0, 1.0, 1.0, (6.0, 8.5)),   # High readiness but prev too hard
        (0.50,-2.0, 1.0, 1.0, (5.5, 7.5)),   # Medium readiness + prev too easy
    ]

    all_ok = True
    universal_best = 6.5  # the "exploit" value previous models found

    for readiness, feedback, experience, goal, (exp_min, exp_max) in test_cases:
        state = np.array([readiness, feedback, experience, goal], dtype=np.float32)

        # Score the "exploit" action vs the expected optimal
        env.state = state
        _, exploit_r, _, _, info = env.step(np.array([universal_best]))

        env.state = state
        # Use the exact ideal calculated by the environment
        optimal_i = info['ideal_intensity']  
        _, optimal_r, _, _, _ = env.step(np.array([optimal_i]))

        ok = optimal_r > exploit_r
        if not ok:
            all_ok = False

        print(
            f"readiness={readiness:.2f} fb={feedback:+.0f}  "
            f"ideal={info['ideal_intensity']:.1f}  "
            f"exploit_r={exploit_r:.2f}  optimal_r={optimal_r:.2f}  "
            f"{'OK' if ok else 'FAIL'}"
        )

    print("="*60)
    if all_ok:
        print("SANITY CHECK PASSED — proceeding to training.\n")
    else:
        print("SANITY CHECK FAILED — reward function is broken. Do not train.")
        raise SystemExit(1)


def main():
    device = "cuda" if torch.cuda.is_available() else "cpu"
    print(f"Training on: {device.upper()}")

    log_dir        = "./training_logs_final/"
    checkpoint_dir = "./model_checkpoints_final/"
    os.makedirs(log_dir,        exist_ok=True)
    os.makedirs(checkpoint_dir, exist_ok=True)

    # ── Step 0: Sanity check ──────────────────────────────────────────────────
    pre_training_sanity_check()

    # ── Step 1: Validate env ──────────────────────────────────────────────────
    raw_env = AdaptiveFitnessEnv()
    print("Validating environment API...")
    check_env(raw_env)
    print(f"Obs space: {raw_env.observation_space.shape}  "
          f"Act space: {raw_env.action_space.shape}  ✓\n")

    train_env = Monitor(AdaptiveFitnessEnv(), log_dir)
    eval_env  = DummyVecEnv([lambda: Monitor(AdaptiveFitnessEnv(), log_dir)])

    # ── Step 2: Callbacks ─────────────────────────────────────────────────────
    eval_callback = EvalCallback(
        eval_env,
        best_model_save_path = checkpoint_dir,
        log_path             = log_dir,
        eval_freq            = 20_000,
        n_eval_episodes      = 50,
        deterministic        = True,
        verbose              = 0,      # silent during eval
    )
    checkpoint_callback = CheckpointCallback(
        save_freq   = 100_000,
        save_path   = checkpoint_dir,
        name_prefix = "ppo_final_ckpt",
        verbose     = 0,
    )

    # ── Step 3: Model ─────────────────────────────────────────────────────────
    # Smaller network is BETTER here — the task is simple (4D→1D regression).
    # Larger networks overfit or find shortcuts faster.
    print("Initialising PPO (simple intensity predictor)...")
    model = PPO(
        policy        = "MlpPolicy",
        env           = train_env,
        verbose       = 1,
        device        = device,
        policy_kwargs = dict(net_arch=[128, 128]),  # Small: 4D→128→128→1D
        n_steps       = 2048,
        batch_size    = 64,
        n_epochs      = 10,
        ent_coef      = 0.01,    # Low entropy: we want to converge to ideal
        learning_rate = 3e-4,    # Standard LR, no schedule needed for simple task
        clip_range    = 0.2,
        normalize_advantage = True,
        tensorboard_log = log_dir,
    )

    # ── Step 4: Train ─────────────────────────────────────────────────────────
    total_steps = 500_000   # Enough for simple 4D→1D task (trains in ~5min)
    print(f"Training for {total_steps:,} steps...")
    print("TensorBoard: tensorboard --logdir ./training_logs_final/\n")

    model.learn(
        total_timesteps = total_steps,
        callback        = [eval_callback, checkpoint_callback],
        tb_log_name     = "PPO_NeuralFit_Final",
        progress_bar    = True,
    )

    model.save("ppo_fitness_model")
    print("\nFinal model saved as 'ppo_fitness_model.zip'")

    # ── Step 5: Diagnostic ────────────────────────────────────────────────────
    run_diagnostic(model)

    # ── Step 6: Auto-select best checkpoint ───────────────────────────────────
    auto_select_best(model, checkpoint_dir)


def run_diagnostic(model):
    """Test the trained model across readiness levels and feedback states."""
    print("\n" + "="*70)
    print("DIAGNOSTIC: Intensity prediction by readiness")
    print("="*70)
    print(f"{'State':<40} {'Predicted I':>12}  {'Ideal I':>9}  {'Error':>7}  Status")
    print("-"*70)

    test_cases = [
        # (label, readiness, feedback, experience, goal, expected_min, expected_max)
        ("Low readiness  (sleep≈4h, fat=8)",   0.12, 0.0,  1.0, 1.0, 1.5, 3.5),
        ("Moderate-low   (sleep≈5h, fat=6)",   0.28, 0.0,  1.0, 1.0, 2.5, 4.5),
        ("Moderate       (sleep≈7h, fat=5)",   0.52, 0.0,  1.0, 1.0, 4.5, 6.5),
        ("Moderate-high  (sleep≈8h, fat=3)",   0.72, 0.0,  1.0, 1.0, 6.0, 8.0),
        ("Peak           (sleep≈9h, fat=1)",   0.92, 0.0,  1.0, 1.0, 7.5, 9.5),
        ("Peak + Too Hard prev",               0.92, 2.0,  1.0, 1.0, 6.0, 8.0),
        ("Peak + Too Easy prev",               0.92,-2.0,  1.0, 1.0, 8.0,10.0),
        ("Low  + Beginner",                    0.12, 0.0,  0.0, 1.0, 1.0, 3.0),
        ("Peak + Advanced",                    0.92, 0.0,  2.0, 1.0, 8.0,10.0),
    ]

    all_pass = True
    for label, readiness, feedback, experience, goal, exp_min, exp_max in test_cases:
        state = np.array([readiness, feedback, experience, goal], dtype=np.float32)
        action, _ = model.predict(state, deterministic=True)
        predicted = float(np.clip(action[0], 1.0, 10.0))
        ideal_base = 2.0 + readiness * 7.0
        ok = exp_min <= predicted <= exp_max
        all_pass = all_pass and ok
        print(
            f"{label:<40} {predicted:>12.2f}  {ideal_base:>9.1f}  "
            f"{abs(predicted - ideal_base):>7.2f}  {'PASS' if ok else 'FAIL'}"
        )

    print("="*70)
    if all_pass:
        print("\nAll tests PASSED. Model is ready for deployment.")
    else:
        print("\nSome tests FAILED. Using best checkpoint (see below).")
    return all_pass


def auto_select_best(final_model, checkpoint_dir: str):
    """Load best checkpoint and compare. Save better one as ppo_fitness_model."""
    best_path = os.path.join(checkpoint_dir, "best_model.zip")
    if not os.path.exists(best_path):
        print("No best_model.zip found — keeping final model.")
        return

    try:
        best_model = PPO.load(best_path)
    except Exception as e:
        print(f"Could not load best checkpoint: {e}")
        return

    def score(m) -> float:
        test_states = [
            (0.10, 2.25),  # low readiness ideal ≈ 2.7
            (0.30, 4.10),  # moderate-low ideal ≈ 4.1
            (0.50, 5.50),  # moderate ideal ≈ 5.5
            (0.70, 6.90),  # moderate-high ideal ≈ 6.9
            (0.90, 8.30),  # peak ideal ≈ 8.3
        ]
        total = 0.0
        for readiness, ideal in test_states:
            state = np.array([readiness, 0.0, 1.0, 1.0], dtype=np.float32)
            action, _ = m.predict(state, deterministic=True)
            predicted = float(np.clip(action[0], 1.0, 10.0))
            total -= abs(predicted - ideal)
        return total

    final_score = score(final_model)
    best_score  = score(best_model)

    print(f"\nFinal model score:      {final_score:.3f}")
    print(f"Best checkpoint score:  {best_score:.3f}")

    if best_score > final_score:
        best_model.save("ppo_fitness_model")
        print("Best checkpoint saved as ppo_fitness_model.zip ✓")
    else:
        print("Final model is better — kept as ppo_fitness_model.zip ✓")


if __name__ == "__main__":
    main()
