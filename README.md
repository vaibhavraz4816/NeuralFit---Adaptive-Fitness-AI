<div align="center">

# 🧠🏋️ NeuralFit — Adaptive Fitness Training System

### Dynamic Workout Optimization Using Reinforcement Learning

*An AI coach that reads your body's daily readiness and prescribes a workout for exactly that day — not a generic 12-week PDF.*

![Python](https://img.shields.io/badge/Python-3.10+-3776AB?style=flat&logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=flat&logo=fastapi&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?style=flat&logo=flutter&logoColor=white)
![Stable Baselines3](https://img.shields.io/badge/RL-PPO%20(Stable--Baselines3)-blueviolet?style=flat)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-DB-4169E1?style=flat&logo=postgresql&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat)

</div>

---

## Overview

Most fitness apps hand every user the same static plan and ignore how they actually feel that morning. **NeuralFit** treats a daily workout prescription as a **sequential decision-making problem** and solves it with **Proximal Policy Optimization (PPO)**.

Each morning, the user logs three simple signals — sleep duration, resting heart rate, and subjective fatigue. The backend converts these into a single **readiness score**, feeds it (along with the user's experience level, goal, and yesterday's feedback) into a trained PPO policy, and the policy outputs a target training **intensity**. A deterministic coaching layer then translates that intensity into an actual session — exercise count, sets, reps, and rest — and the app explains, in plain English, *why* today's session looks the way it does.

The system closes the loop with a post-workout **Rate of Perceived Exertion (RPE)** check-in, so tomorrow's plan is shaped by how today's session actually felt.

This repository contains both halves of the system:

| | |
|---|---|
| 📱 **`adaptive_fitness_app/`** | Flutter mobile client (onboarding, daily check-in, live workout player, history, analytics) |
| ⚙️ **`backend/`** | FastAPI service — readiness engine, PPO inference, workout generator, feedback loop, PPO training pipeline |

---

## Project Objectives

- [x] Development of a mobile-based application to provide customized daily workouts and collect data about individual readiness.
- [x] Mathematical modeling of the process of fitness training as a decision-making task by means of reinforcement learning.
- [x] Designing a Proximal Policy Optimization (PPO) algorithm to predict the optimum intensity of workouts.
- [x] Proposing a method to calculate readiness based on hours slept, resting heart rate, and level of tiredness.
- [x] Developing a feedback loop for adapting workouts based on the Rate of Perceived Exertion (RPE).
- [x] Creating a workout generator to convert the outcomes of AI algorithms into workouts.
- [x] Introduction of explainable feedback to increase engagement and facilitate understanding.
- [x] System validation through functional testing and end-to-end testing.

---

## Screenshots

<table>
<tr>
<td width="50%" align="center">
<img src="docs/screenshots/morning-readiness-checkin.png" alt="Morning readiness check-in screen" width="280"/>
<br/><sub>Morning check-in — sleep, resting HR & fatigue feed the readiness model</sub>
</td>
<td width="50%" align="center">
<img src="docs/screenshots/ai-daily-dashboard.png" alt="AI-generated daily dashboard" width="280"/>
<br/><sub>Daily dashboard — AI Insight explains today's prescription in plain language</sub>
</td>
</tr>
</table>

---

## How It Works

```mermaid
flowchart LR
    subgraph Mobile["📱 Flutter App"]
        A[Morning Check-in<br/>sleep · HR · fatigue] --> B[api_service.dart]
        H[Post-workout RPE<br/>feedback] --> B
    end

    subgraph API["⚙️ FastAPI Backend"]
        B -->|POST /sync-readiness| C[compute_readiness<br/>rl_env.py]
        C --> D["PPO Policy<br/>(Stable-Baselines3)"]
        D --> E[Feedback delta<br/>direct RPE injection]
        E --> F[workout_engine.py<br/>coach logic → sets/reps/rest]
        F --> G[(PostgreSQL<br/>SQLAlchemy)]
        F -->|workout JSON + AI insight| B
        B -->|POST /log-workout| G
    end

    style Mobile fill:#0A0E1A,color:#fff,stroke:#0055FF
    style API fill:#0A0E1A,color:#fff,stroke:#0055FF
```

**Pipeline, end to end:**

1. **Readiness scoring** — `sleep_hours`, `resting_hr`, and `fatigue_level` are combined into one normalized readiness score (0–1).
2. **PPO inference** — a 4-dimensional state `[readiness, prev_feedback, experience, goal]` is passed to the trained policy, which outputs a target intensity (1–10).
3. **Direct feedback injection** — yesterday's RPE (Too Easy → Too Hard) is applied as an immediate additive delta on top of the PPO output, so the loop reacts in one day rather than waiting on the policy to re-learn.
4. **Deterministic workout generation** — `workout_engine.py` turns readiness + intensity + feedback into an actual session: exercise count, sets, rep ranges, and rest, adjusted for experience level and training goal.
5. **Explainable AI insight** — a natural-language summary is generated that always matches exactly what was prescribed, so the user understands *why*, not just *what*.
6. **Closing the loop** — after the workout, the user rates it (RPE); that rating becomes tomorrow's `prev_feedback` input.

---

## The Reinforcement Learning Core

The core insight of this project: **don't make PPO do everything.** Session structure (how many exercises, how many sets, how much rest) is handled by well-understood, auditable coaching rules. PPO is scoped to the one sub-problem it's genuinely good at — mapping a readiness/feedback/experience/goal state to a target intensity — which keeps the policy simple, fast to train, and safe to reason about.

### Readiness formula

```
readiness = (sleep_score × 0.50) + (fatigue_score × 0.35) + (hr_score × 0.15)
```

| Component | Weight | Rationale |
|---|---|---|
| Sleep duration | 50% | Most predictive recovery metric in the sports-science literature |
| Subjective fatigue | 35% | Direct self-reported signal |
| Resting heart rate | 15% | Useful but the noisiest of the three |

### Environment (`rl_env.py`)

| | Dimension | Range |
|---|---|---|
| **State** | `readiness`, `prev_feedback`, `experience`, `goal` | `[0–1], [-2–2], [0–2], [0–2]` |
| **Action** | `intensity` | `1.0 – 10.0` |
| **Reward** | Gaussian proximity to the ideal intensity for that state: `5·exp(-0.5·(error/1.5)²)`, +1.0 bonus for error < 0.5 | — |

### Training configuration (`train_rl.py`)

| Hyperparameter | Value |
|---|---|
| Algorithm | PPO (`stable-baselines3`) |
| Policy network | MLP, `[128, 128]` |
| Timesteps | 500,000 |
| `n_steps` / `batch_size` / `n_epochs` | 2048 / 64 / 10 |
| Learning rate | 3e-4 |
| Clip range | 0.2 |
| Entropy coefficient | 0.01 |

The training script runs a **pre-training sanity check** (verifies the reward landscape doesn't have an exploitable "universal best" action), validates the environment with `check_env`, trains with `EvalCallback` + `CheckpointCallback`, then runs a **post-training diagnostic** across nine hand-picked readiness/feedback scenarios before auto-selecting the best checkpoint.

> **Design note:** an earlier iteration used a separate `coach_validator.py` "safety-rail" layer to sanity-check PPO's output before it reached the user. Testing showed it was silently suppressing legitimate high-intensity prescriptions on high-readiness days, so it was removed in favor of the simpler, more predictable direct-feedback-injection design described above — a good example of choosing empirical simplicity over defensive complexity.

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Mobile app** | Flutter (Dart), Provider (state management), `http`, `shared_preferences` |
| **Backend API** | FastAPI, Uvicorn, Pydantic |
| **AI / RL** | Stable-Baselines3 (PPO), Gymnasium, PyTorch, NumPy |
| **Database** | PostgreSQL via SQLAlchemy ORM |
| **Architecture** | REST/JSON between client and server; readiness + RL inference + deterministic coaching logic layered in the backend |

---

## Project Structure

```
neuralfit-adaptive-fitness-ai/
├── backend/
│   ├── main.py                 # FastAPI app — endpoints, PPO inference, insight text
│   ├── database.py             # SQLAlchemy models (User, WorkoutLog, FeedbackEpisode, ...)
│   ├── workout_engine.py       # Deterministic coach logic → exercises/sets/reps/rest
│   ├── feedback_learner.py     # RPE history tracking + intensity/volume deltas
│   ├── rl_env.py                # Gymnasium environment + compute_readiness()
│   ├── train_rl.py             # PPO training pipeline, sanity checks, diagnostics
│   ├── seed_db.py              # Seeds the exercise library table
│   ├── config.py               # Settings (DATABASE_URL, etc.)
│   ├── ppo_fitness_model.zip   # Trained policy loaded at runtime
│   ├── requirements.txt
│   └── .env.example
│
├── adaptive_fitness_app/
│   └── lib/
│       ├── main.dart
│       ├── providers/
│       │   └── app_state.dart
│       ├── services/
│       │   └── api_service.dart
│       ├── widgets/
│       │   ├── weight_picker.dart
│       │   └── exercise_card.dart
│       └── screens/
│           ├── onboarding_screen.dart
│           ├── dashboard_screen.dart
│           ├── checkin_screen.dart
│           ├── generating_plan_screen.dart
│           ├── workout_screen.dart
│           ├── workout_active_screen.dart
│           ├── feedback_screen.dart
│           ├── history_screen.dart
│           ├── analytics_screen.dart
│           ├── exercise_library_screen.dart
│           ├── body_stats_screen.dart
│           ├── profile_screen.dart
│           └── main_shell.dart
│
├── docs/
│   └── screenshots/
├── .gitignore
├── LICENSE
└── README.md
```

---

## Getting Started

### Prerequisites

- Python 3.10+
- PostgreSQL (local install or a free cloud instance — e.g. Supabase, Neon, Railway)
- Flutter SDK 3.x + Dart
- Android emulator / iOS simulator / physical device

### Backend setup

```bash
cd backend
python -m venv venv

# Windows
venv\Scripts\activate
# macOS / Linux
source venv/bin/activate

pip install -r requirements.txt

# Configure environment
cp .env.example .env
# → edit .env with your real PostgreSQL connection string

# Seed the exercise library
python seed_db.py

# Run the API (auto-reload during development)
uvicorn main:app --reload
```

The API will be live at `http://localhost:8000` — interactive Swagger docs at `http://localhost:8000/docs`.

> The trained PPO model (`ppo_fitness_model.zip`) is loaded automatically on startup. If it's missing or fails to load, `main.py` falls back to a deterministic rule-based intensity formula so the API still runs.

**(Optional) Retrain the PPO model from scratch:**

```bash
python train_rl.py
# Runs sanity checks → trains 500k timesteps → saves ppo_fitness_model.zip
# Monitor training: tensorboard --logdir ./training_logs_final/
```

### Frontend setup

```bash
cd adaptive_fitness_app
flutter pub get
```

Point the app at your backend in `lib/services/api_service.dart`:

```dart
// Android emulator → host machine:
static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

// Physical device on the same network → your machine's LAN IP:
static const String baseUrl = 'http://192.168.1.X:8000/api/v1';

// iOS simulator:
static const String baseUrl = 'http://localhost:8000/api/v1';
```

```bash
flutter run
```

---

## API Reference

| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/v1/users/` | Create a new user profile |
| `POST` | `/api/v1/sync-readiness/` | Submit today's sleep/HR/fatigue → returns the AI-generated workout plan + insight text |
| `POST` | `/api/v1/log-workout/` | Log completed workout + RPE feedback → returns next day number |
| `GET` | `/api/v1/health/` | Health check — confirms the PPO model loaded successfully |

Full interactive documentation is auto-generated by FastAPI at `/docs` once the server is running.

---

## Roadmap

- [ ] Wearable integration (HRV, sleep stages) to enrich the readiness signal
- [ ] Expand the RL state space (nutrition, training age, injury history)
- [ ] Containerize the backend (Docker) for one-command deployment
- [ ] CI pipeline for automated backend testing

---

## About the Developer

Built by **Vaibhav**, MCA (Vellore Institute of Technology). This project also underpins an academic dissertation on reinforcement-learning-based adaptive fitness training.

Feel free to connect — replace with your links:

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=flat&logo=linkedin&logoColor=white)](#)
[![Portfolio](https://img.shields.io/badge/Portfolio-000000?style=flat&logo=vercel&logoColor=white)](#)

---

## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for details.

## Acknowledgments

- [Stable-Baselines3](https://stable-baselines3.readthedocs.io/) for the PPO implementation
- [FastAPI](https://fastapi.tiangolo.com/) and [Flutter](https://flutter.dev/) documentation and communities
- School of Computer Science Engineering and Information Systems, VIT Vellore
