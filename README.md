# BioQuest — Station-Based Quiz Mobile Learning App (Offline-first, Flutter)

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)](#tech-stack)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)](#build--release)
[![Status](https://img.shields.io/badge/Status-MVP%20Prototype-orange)](#project-status)
[![License](https://img.shields.io/badge/License-TBD-lightgrey)](#license)

BioQuest is a Candy-Crush-inspired **map + stations + checkpoints + boss levels** progression game, but the core gameplay is **quiz-based** (Multiple Choice, True/False, Multi-select). Learners complete short quiz “stations,” earn stars, and **unlock** the next station by meeting the pass mark. Content is **bundled offline** as JSON assets; progress is stored **locally** on-device.

---

## Table of Contents

- [Project Status](#project-status)
- [Why BioQuest](#why-bioquest)
- [Key Features](#key-features)
- [App Flow](#app-flow)
- [Screens](#screens)
- [Tech Stack](#tech-stack)
- [Repository Structure](#repository-structure)
- [Getting Started](#getting-started)
- [Configuration](#configuration)
- [Assets (UI/Wireframes)](#assets-uiwireframes)
- [Content Authoring (JSON)](#content-authoring-json)
- [Difficulty & Progression Design](#difficulty--progression-design)
- [Scoring, Stars, and Unlocking](#scoring-stars-and-unlocking)
- [Persistence & Data Model](#persistence--data-model)
- [Testing](#testing)
- [Build & Release](#build--release)
- [Research-Ready Setup](#research-ready-setup)
- [Privacy & Data Handling](#privacy--data-handling)
- [Troubleshooting](#troubleshooting)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [Citation](#citation)
- [License](#license)
- [References](#references)

---

## Project Status

**MVP Prototype** (offline-first)
- Loads quiz content from `assets/content/*.json`
- Station map progression (lock/unlock)
- Quiz engine: **MCQ / True-False / Multi-select**
- Immediate feedback + short explanations
- Results screen with review and retry
- Local persistence (best %, stars, attempts)

> If you plan to deploy BioQuest in a real classroom study, see [Research-Ready Setup](#research-ready-setup).

---

## Why BioQuest

Learners often find review sessions repetitive or unstructured. BioQuest addresses this with:
- **Chunked practice** (small stations = manageable learning)
- **Immediate corrective feedback** (reduces misconceptions quickly)
- **Mastery gating** (checkpoints/boss stations for consolidation)
- **Gameful progression** (unlocks and stars sustain motivation)
- **Offline-first** design (usable in low-connectivity environments)

---

## Key Features

### Gameplay + Learning
- **World Map** with Station nodes connected by a path
- **Stations** (short quizzes), **Checkpoints** (milestones), **Boss stations** (mastery)
- **Micro-lessons** per station (fast remediation)
- Question types (MVP):
  - `mcq` — single answer
  - `tf` — true/false
  - `msq` — multi-select (exact match)

### Feedback + Review
- Submit → immediate feedback panel:
  - Correct/Incorrect
  - Correct answer
  - Short explanation
- Results page:
  - score %
  - pass/fail
  - stars (0–3)
  - missed-item review
  - retry / continue

### Offline-first
- Content bundled in the Flutter asset bundle
- Progress saved locally using `shared_preferences`

---

## App Flow

### End-to-end user journey
1. Launch app
2. Load world content (JSON assets)
3. Load saved progress (local)
4. World Map → tap unlocked station
5. Station Preview → start quiz
6. Quiz loop (Q1..Qn) with feedback after each item
7. Results:
   - **PASS** → unlock next station + save best score/stars/attempts
   - **FAIL** → retry station (no unlock)
8. Return to map / continue

### Navigation diagram
```
MapScreen -> StationScreen -> QuizScreen -> ResultScreen -> MapScreen
```

---

## Screens

- Splash / Loading
- World Map (stations path)
- Station Preview (pass mark, question count, micro-lesson preview)
- Quiz Player (MCQ/TF/MSQ)
- Results + Review (missed items, retry/continue)
- Settings / About / Privacy (recommended)

---

## Tech Stack

- Flutter (Dart)
- `shared_preferences` for local key-value persistence
- `collection` for Set equality (multi-select exact match)

---

## Repository Structure

Typical structure (adjust to your repo as needed):

```
bioquest/
  lib/
    main.dart
    routing.dart
    models/
      content_models.dart
    screens/
      map_screen.dart
      station_screen.dart
      quiz_screen.dart
      result_screen.dart
    services/
      app_controller.dart
      content_service.dart
      progress_service.dart
  assets/
    content/
      world1.json
    ui/
    backgrounds/
  pubspec.yaml
  README.md
```

Architecture pattern:
**Screens → Controller → Services → Models → Assets**

---

## Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- Android Studio or VS Code with Flutter extension
- Android emulator or physical device (USB debugging enabled)

Verify Flutter installation:
```bash
flutter doctor
```

### Install dependencies
```bash
flutter pub get
```

### Run (debug)
```bash
flutter run
```

---

## Configuration

### 1) Register assets in `pubspec.yaml`

**Example**
```yaml
flutter:
  assets:
    - assets/content/
    - assets/ui/
    - assets/backgrounds/
```

> Note: YAML indentation matters. If assets do not load, check spacing carefully.

### 2) Versioning

Update `pubspec.yaml`:
```yaml
version: 1.0.0+1
```

- `1.0.0` = user-facing version
- `+1` = build number (must increment for store uploads)

---

## Assets (UI/Wireframes)

BioQuest supports using PNG assets for:
- Station nodes (locked/unlocked/passed/checkpoint/boss)
- Buttons (Start / Next / Retry / Hint / Report)
- Icons (settings, timer, stars)
- Background tile (map texture)

Suggested placement:
- `assets/ui/` — icons, buttons, nodes
- `assets/backgrounds/` — map tiles, splash art

Usage example:
```dart
Image.asset('assets/ui/btn_start.png');
```

---

## Content Authoring (JSON)

### Where content lives
- `assets/content/world1.json` (MVP)
- Add more worlds later (e.g., `world2.json`, `world_ecology.json`)

### JSON schema (overview)

Top-level (World):
- `worldId` (string)
- `title` (string)
- `subtitle` (string)
- `stations` (array)

Station:
- `id` (string, unique)
- `title` (string)
- `passPercent` (int 0–100)
- `isCheckpoint` (bool)
- `isBoss` (bool)
- `microLesson` (object)
  - `title` (string)
  - `points` (array of strings)
- `questions` (array)

Question (common fields):
- `id` (string, unique)
- `type` (`mcq` | `tf` | `msq`)
- `topic` (string)
- `difficulty` (`easy` | `medium` | `hard`)
- `stem` (string)
- `explanation` (string)

#### MCQ example
```json
{
  "id": "1-1-q1",
  "type": "mcq",
  "topic": "Cells",
  "difficulty": "easy",
  "stem": "Which organelle contains DNA?",
  "options": ["Nucleus", "Ribosome", "Golgi", "Lysosome"],
  "answerIndex": 0,
  "explanation": "The nucleus stores DNA and regulates gene expression."
}
```

#### True/False example
```json
{
  "id": "1-2-q3",
  "type": "tf",
  "topic": "Ecology",
  "difficulty": "easy",
  "stem": "Energy is recycled completely at every trophic level.",
  "answerBool": false,
  "explanation": "Energy is lost as heat; it does not recycle completely."
}
```

#### Multi-select example
```json
{
  "id": "2-1-q4",
  "type": "msq",
  "topic": "Genetics",
  "difficulty": "medium",
  "stem": "Select all nitrogenous bases in DNA.",
  "options": ["Adenine", "Uracil", "Cytosine", "Thymine"],
  "answerIndices": [0, 2, 3],
  "explanation": "DNA contains A, C, G, and T. Uracil is in RNA."
}
```

### Content QA checklist
- IDs are **unique** across stations/questions
- Answer indices are valid (`0..options.length-1`)
- Every question includes `explanation`
- Avoid ambiguous phrasing; keep distractors plausible but fair

---

## Difficulty & Progression Design

You can increase difficulty by:
- raising `passPercent` over time
- increasing question count per station
- mixing question `difficulty` tags by station number

Recommended ramp (example):
- Stations 1–3: 5–7 items, pass 60–70, 70% easy / 30% medium
- Stations 4–8: 8–10 items, pass 70–80, 40% easy / 50% medium / 10% hard
- Stations 9+: 10–12 items, pass 80–85, 20% easy / 50% medium / 30% hard
- Checkpoints: 10–15 items, pass 80–85
- Boss: 15–20 items, pass 85+

---

## Scoring, Stars, and Unlocking

### Scoring
```
scorePercent = (correct / total) * 100
```

### Pass rule
- PASS if `scorePercent >= passPercent`

### Stars (recommended)
- Fail: **0 stars**
- Pass:
  - `>= 90%` → **3 stars**
  - `>= 75%` → **2 stars**
  - `>= passPercent` → **1 star**

### Unlocking
- Station 1 starts unlocked
- Passing Station `i` unlocks Station `i+1`
- Failing does not unlock the next station
- Replays can improve best percent/stars

---

## Persistence & Data Model

Progress is stored locally using `shared_preferences` as a JSON string (recommended: versioned key like `bioquest_progress_v1`).

Per station:
- `unlocked` (bool)
- `bestStars` (0–3)
- `bestPercent` (0–100)
- `attempts` (int)

Example:
```json
{
  "1-1": {"unlocked": true, "bestStars": 2, "bestPercent": 80, "attempts": 3},
  "1-2": {"unlocked": true, "bestStars": 1, "bestPercent": 70, "attempts": 1},
  "1-3": {"unlocked": false, "bestStars": 0, "bestPercent": 0, "attempts": 0}
}
```

---

## Testing

### Manual QA checklist (MVP)
- Fresh install: only Station 1 unlocked
- PASS Station 1 → Station 2 unlocks
- FAIL Station 1 → Station 2 stays locked
- MSQ exact match logic works (subset/superset fails)
- Progress persists after restart
- Works in airplane mode

### Run tests
```bash
flutter test
```

Recommended next tests:
- JSON parsing validity
- Unlock/stars boundary values
- Persistence save/load equivalence

---

## Build & Release

### Build modes
- Debug (fast iteration; hot reload)
- Profile (performance testing)
- Release (store builds; optimized)

### Android (Play Store preferred: AAB)
```bash
flutter build appbundle --release
```

Output:
```
build/app/outputs/bundle/release/app.aab
```

### Android (APK for sideload/testing)
```bash
flutter build apk --release --split-per-abi
```

Outputs:
```
build/app/outputs/apk/release/app-armeabi-v7a-release.apk
build/app/outputs/apk/release/app-arm64-v8a-release.apk
build/app/outputs/apk/release/app-x86_64-release.apk
```

### App signing (Android)
- Configure signing before publishing.
- Keep keystore/passwords **out of version control**.
- If you use a `key.properties` / `keystore.properties` file, add it to `.gitignore`.

### iOS (App Store / TestFlight)
```bash
flutter build ipa --release
```

Outputs typically include:
- archive in `build/ios/archive/`
- `.ipa` in `build/ios/ipa/`

> You need macOS + Xcode for iOS builds and App Store submission.

---

## Research-Ready Setup

If BioQuest is used as a research intervention, typical evaluation components:
- **Pretest–posttest** (learning gain)
- **SUS** (System Usability Scale)
- Acceptance survey (e.g., TAM: perceived usefulness/ease of use)
- Usage metrics (optional, offline):
  - station attempts
  - completion rates
  - best percent
  - time-on-task

Suggested dataset variables:
- `pretest_score`, `posttest_score`
- `sus_score`
- `pu_mean`, `peou_mean`
- `attempts_by_station`, `best_percent_by_station`

---

## Privacy & Data Handling

**MVP privacy posture**
- Stores only local progress (unlocks, stars, best %, attempts).
- No internet required for normal operation.
- No personal identifiers required unless intentionally added.

If you add study IDs or export features, include:
- informed consent
- anonymization
- secure storage and access controls
- a clear privacy statement

---

## Troubleshooting

### Assets not loading
- Confirm `pubspec.yaml` indentation and paths.
- Run:
```bash
flutter clean
flutter pub get
flutter run
```

### JSON parse errors
- Validate commas, quotes, and brackets.
- Ensure `answerIndex` and `answerIndices` match `options` length.

### Release build crashes but debug works
- Check for missing assets included only in debug workflows.
- Verify null-safety issues and run tests in profile/release.

---

## Roadmap

- Multi-world selection screen
- More question types (matching, ordering, diagram labeling)
- Practice mode (missed-only; spaced repetition)
- Adaptive difficulty by performance
- Teacher mode (assign station sets; export anonymized summaries)
- Content tools (Google Sheets → JSON exporter + JSON linter)
- Optional cloud sync (explicit consent + privacy controls)

---

## Contributing

Contributions are welcome for:
- new question types
- accessibility improvements (text size, reduced motion)
- content tooling (exporters, validators)
- automated tests

Workflow:
1. Fork the repo
2. Create a branch: `feature/<short-name>`
3. Commit with clear messages
4. Open a PR with screenshots + test notes

---

## Citation

If you use BioQuest in a thesis/paper:
> **BioQuest: Station-Based Quiz Mobile Learning Application (Flutter, Offline-first).**  
> Repository: `<your-repo-url>`  
> Version: `<tag or commit hash>`  
> Accessed: `<date>`

---

## License

Choose one and add it to `LICENSE`:
- MIT (recommended for open-source)
- Academic use only (restricted distribution)
- Institutional license (if required)

---

## References

- Flutter assets and images: https://docs.flutter.dev/ui/assets/assets-and-images
- Flutter pubspec options: https://docs.flutter.dev/tools/pubspec
- Flutter iOS deployment: https://docs.flutter.dev/deployment/ios
- Flutter Android deployment (official translation): https://docs.flutter.tw/deployment/android/
- shared_preferences package: https://pub.dev/packages/shared_preferences
- Android app signing guidance: https://developer.android.com/guide/publishing/app-signing.html
