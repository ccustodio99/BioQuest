# BioQuest — Station-Based Quiz Mobile Learning App (Offline-first, Flutter)

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)](#tech-stack)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)](#build--release)
[![CI](https://github.com/<OWNER>/<REPO>/actions/workflows/flutter.yml/badge.svg)](#ci--quality-gates)
[![License](https://img.shields.io/badge/License-MIT-green)](#license)

BioQuest is a Candy-Crush-inspired **map + stations + checkpoints** quiz game: learners “hop” across a path of **stations**, answering questions to unlock the next checkpoint. Difficulty scales per station and per world, encouraging *mastery through progression*.

> Replace `<OWNER>/<REPO>` in the CI badge once you create the repository.

---

## Table of Contents

- [Project Status](#project-status)
- [Key Features](#key-features)
- [Game Loop](#game-loop)
- [App Flow](#app-flow)
- [Tech Stack](#tech-stack)
- [Local Data & Offline-first Design](#local-data--offline-first-design)
- [Project Structure](#project-structure)
- [Setup](#setup)
- [CI & Quality Gates](#ci--quality-gates)
- [Build & Release](#build--release)
- [Security](#security)
- [Contributing](#contributing)
- [Funding](#funding)
- [License](#license)

---

## Project Status

- **MVP-ready**: Station map, quizzes (MCQ/True-False), scoring, checkpoint gating.
- **Offline-first**: Questions ship as bundled JSON. Player progress is stored locally.
- **CI enabled**: Lint/analyze/test + build artifacts via GitHub Actions.

---

## Key Features

### Learning + game mechanics
- **Stations / checkpoints / worlds**: A level-select map where each station is a quiz encounter.
- **Progress gates**: Must reach a threshold (e.g., 70%) to unlock the next station/checkpoint.
- **Increasing difficulty**: Question banks are tagged by difficulty and unlocked per station.
- **Hearts / stamina (optional)**: Prevent spam retries; regain over time or via achievements.
- **Stars / mastery**: Earn 1–3 stars per station based on accuracy and streak.
- **Daily challenge + boosters**: A short per-world daily set rewards hint/50–50 boosters with streak bonuses.

### Quiz formats
- Multiple Choice (single correct)
- True/False
- (Optional) Multi-select / Fill-in-the-blank / Ordering

### Feedback and motivation
- Instant feedback per question (explain why)
- End-of-station summary (accuracy, time, streak, weakest topics)
- Badges/achievements (e.g., “3-station streak”)

---

## Game Loop

1. **Choose World** → 2. **Select Station** → 3. **Answer N questions**  
4. **Compute score/stars** → 5. **Unlock next station/checkpoint** → 6. Repeat

---

## App Flow

High-level screens:

1. Splash / Onboarding
2. Login (optional) or Guest Mode
3. Home Dashboard
4. World Map (path view with stations)
5. Station Intro (rules, difficulty, #questions)
6. Quiz Session
7. Results + Rewards
8. Review Mistakes (optional)
9. Settings / About

---

## Tech Stack

- **Flutter** (UI)
- **Dart** (logic)
- **Local persistence**: SharedPreferences / Hive / SQLite (choose one)
- **State management**: Provider / Riverpod / Bloc (choose one)

---

## Local Data & Offline-first Design

### Bundled questions
- `assets/content/worlds.json` (world index)
- `assets/content/world_<n>.json` (world data + stations + questions)
- Validate structure at build time (recommended)

### Map zones (optional)
World JSON can define map sections with a `zones` array:
- `label`: zone name shown on the map
- `stationIds`: ordered station id list for the zone
- Zones must cover every station in order (no gaps, no overlaps)

### Micro-lesson cards
Each station includes a `microLesson` card:
- `title`: short heading
- `bullets`: 3-7 bullet strings
- `imageAsset` (optional asset path)

### Question tags + selection rules
- Questions include `difficulty` (`easy`/`medium`/`hard`) and optional `topic`, `subtopic`, `cognitive`, `hint`.
- Stations can use `questionSelection` to sample from a question bank:
  - `total`: number of questions to draw
  - `difficulty`: weight map, e.g. `{ "easy": 50, "medium": 30, "hard": 20 }`

### Local progress
Suggested fields:
- `unlockedWorlds`, `unlockedStations`
- `stationStars`, `bestScores`, `attemptHistory`
- `lastPlayed`, `totalCorrect`, `streakBest`

### Offline logs (research-ready)
- Attempts per station/session with time-on-task
- Wrong answers grouped by topic/subtopic/difficulty

---

## Project Structure

Example:

```
lib/
  core/
    routing/
    theme/
    utils/
  features/
    map/
    quiz/
    progress/
  data/
    models/
    repositories/
assets/
  images/
  icons/
  questions/
test/
.github/
  workflows/
```

---

## Setup

### Prerequisites
- Flutter SDK installed
- Android Studio / Xcode (for device builds)

### Run locally
```bash
flutter pub get
flutter run
```

### Run tests
```bash
flutter test --coverage
```

### Station node icons
The world map now uses two dedicated sprites:
- `assets/map_nodes/station_locked.png` for locked nodes
- `assets/map_nodes/station_unlocked.png` for unlocked/complete nodes

Keep these files square (ideally 72×72+) and same aspect ratio as the originals so the glow and badge effects stay aligned. Replace both PNGs if you need a new look instead of editing the old strip; the legacy `tools/crop_station_nodes.py` script can still generate them from a strip if you prefer, but it is no longer required for normal edits.

---

## CI & Quality Gates

This repo includes:
- `.github/workflows/flutter.yml` — runs format/analyze/tests on PRs and pushes
- `.github/workflows/release.yml` — builds release artifacts on version tags (`v*`)

GitHub Actions uses standard community patterns for Flutter setup and builds.

---

## Build & Release

### Android (AAB)
```bash
flutter build appbundle --release
```

Output:
- `build/app/outputs/bundle/release/app-release.aab`

### iOS (IPA, unsigned in CI)
```bash
flutter build ipa --release --no-codesign
```

> For App Store distribution you must configure Apple signing (certs, profiles).

### Automated releases (tags)
Create a release tag:
```bash
git tag v1.0.0
git push origin v1.0.0
```

The release workflow will:
- build Android AAB
- build iOS IPA (unsigned)
- attach artifacts to a GitHub Release

---

## Security

Please do **not** open public issues for security reports. See `SECURITY.md` for reporting instructions and disclosure expectations.

---

## Contributing

We welcome contributions that improve learning outcomes and code quality.

- Read `CONTRIBUTING.md` for development workflow and PR rules
- Follow the Code of Conduct in `CODE_OF_CONDUCT.md`

---

## Funding

If you want to support development, configure `.github/FUNDING.yml`.

---

## License

MIT — see `LICENSE`.
