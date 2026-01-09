# BioQuest — Station-Based Quiz Mobile Learning App (Offline-first, Flutter)
[![Flutter CI](../../actions/workflows/flutter.yml/badge.svg)](../../actions/workflows/flutter.yml)

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)](#tech-stack)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)](#build--release)
[![Release](https://img.shields.io/badge/Release-Store--ready%20checklist-informational)](#release-checklist)
[![License](https://img.shields.io/badge/License-TBD-lightgrey)](#license)

BioQuest is a Candy-Crush-inspired **map + stations + checkpoints + boss levels** progression app, but the gameplay is **quiz-based** (Multiple Choice, True/False, Multi-select). Learners complete short quiz “stations,” earn stars, and **unlock** the next station by meeting the pass mark. Quiz content is **bundled offline** as JSON assets; learner progress is stored **locally** on-device.

---

## Table of Contents

- [Project Status](#project-status)
- [Key Features](#key-features)
- [Screens & UX Flow](#screens--ux-flow)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Repository Structure](#repository-structure)
- [Getting Started](#getting-started)
- [Configuration](#configuration)
- [Assets](#assets)
- [Content Authoring (JSON)](#content-authoring-json)
- [Difficulty, Scoring & Progression](#difficulty-scoring--progression)
- [Persistence & Data Model](#persistence--data-model)
- [Testing](#testing)
- [Build & Release](#build--release)
- [Release Checklist](#release-checklist)
- [Privacy & Data Handling](#privacy--data-handling)
- [Troubleshooting](#troubleshooting)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [Citation](#citation)
- [License](#license)
- [Helpful Official References](#helpful-official-references)

---

## Project Status

**MVP-to-Deployable** (offline-first)
- Content loading from `assets/content/*.json`
- Station map progression (lock/unlock)
- Quiz engine: **MCQ / True-False / Multi-select**
- Immediate feedback + short explanations per item
- Results screen with missed-item review and retry
- Local persistence (best %, stars, attempts)

> This repository is structured to be production-deployable. To publish to Google Play / App Store, follow the signing and release steps under [Build & Release](#build--release) and the [Release Checklist](#release-checklist).

---

## Key Features

### Learning + Gameplay
- **World Map** with stations connected by a path
- **Stations** (short quizzes), **Checkpoints** (milestones), **Boss stations** (mastery)
- **Micro-lessons** per station (fast remediation)
- Question types (MVP):
  - `mcq` — single answer
  - `tf` — true/false
  - `msq` — multi-select (exact match)

### Feedback + Review
- Submit → immediate feedback:
  - Correct/Incorrect
  - Correct answer
  - Short explanation
- Results:
  - score %
  - pass/fail
  - stars (0–3)
  - missed-item review
  - retry / continue

### Offline-first
- Content bundled in the Flutter asset bundle
- Progress saved locally via shared preferences (non-critical storage)

---

## Screens & UX Flow

**End-to-end**
1. Launch / load assets
2. World Map (stations path)
3. Station Preview (pass mark, question count, micro-lesson)
4. Quiz Player (Q1..Qn)
5. Results + Review
6. Map updates: unlock next station if passed

**Navigation**
```
MapScreen -> StationScreen -> QuizScreen -> ResultScreen -> MapScreen
```

---

## Tech Stack

- Flutter (Dart)
- `shared_preferences` (simple key-value persistence)
- `collection` (Set equality for MSQ exact-match checking)

---

## Architecture

**Pattern**
- UI Screens → App Controller → Services → Models → Assets

**Core modules**
- `ContentService`: loads and parses `world*.json` from assets
- `ProgressService`: loads/saves progress (unlocks, stars, best %, attempts)
- `QuizEngine`: validates answers, calculates score/stars, emits feedback

---

## Repository Structure

Typical structure (adapt to your repo):

```
bioquest/
  lib/
    main.dart
    routing.dart
    models/
      content_models.dart
    screens/
      splash_screen.dart
      map_screen.dart
      station_screen.dart
      quiz_screen.dart
      result_screen.dart
      settings_screen.dart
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

---

## Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- Android Studio or VS Code with Flutter extensions
- Android emulator or physical device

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
Example:
```yaml
flutter:
  assets:
    - assets/content/
    - assets/ui/
    - assets/backgrounds/
```

> YAML indentation matters. If assets don’t load, validate spacing carefully.

### 2) Versioning (`pubspec.yaml`)
```yaml
version: 1.0.0+1
```
- `1.0.0` = user-facing version
- `+1` = build number (must increment for store uploads)

---

## Assets

Recommended placement:
- `assets/ui/` — icons, buttons, station nodes, badges
- `assets/backgrounds/` — map tiles, splash art
- `assets/content/` — world JSON files

Usage example:
```dart
Image.asset('assets/ui/btn_start.png');
```

---

## Content Authoring (JSON)

### Location
- MVP uses: `assets/content/world1.json`

### JSON schema (overview)

World:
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
- `microLesson`:
  - `title` (string)
  - `points` (string[])
- `questions` (array)

Question (common):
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
- Every question has an `explanation`
- Avoid trick questions; keep distractors plausible and fair

---

## Difficulty, Scoring & Progression

### Difficulty ramp (recommended)
- Stations 1–3: 5–7 items, pass 60–70
- Stations 4–8: 8–10 items, pass 70–80
- Stations 9+: 10–12 items, pass 80–85
- Checkpoints: 10–15 items, pass 80–85
- Boss: 15–20 items, pass 85+

### Scoring
```
scorePercent = (correct / total) * 100
```

### Stars (recommended)
- Fail: 0 stars
- Pass:
  - `>= 90%` → 3 stars
  - `>= 75%` → 2 stars
  - `>= passPercent` → 1 star

### Unlocking
- Station 1 starts unlocked
- Passing Station `i` unlocks Station `i+1`
- Failing does not unlock the next station
- Replays can improve best percent/stars

---

## Persistence & Data Model

Progress is stored locally using shared preferences as a JSON string (versioned key recommended, e.g., `bioquest_progress_v1`).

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

> Note: `shared_preferences` is not intended for critical data and writes are asynchronous. Use a database (e.g., Drift/Isar) if you later need stronger guarantees.

---

## Testing

### Manual QA checklist
- Fresh install: only Station 1 unlocked
- PASS Station 1 → Station 2 unlocks
- FAIL Station 1 → Station 2 stays locked
- MSQ exact match works (subset/superset fails)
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

### Android (Google Play)

#### 1) Build an Android App Bundle (AAB)
```bash
flutter build appbundle --release
```
Output:
```
build/app/outputs/bundle/release/app.aab
```

#### 2) Sign and configure Play App Signing
- You must sign your release upload and configure Play App Signing in Play Console.
- Follow Google’s official guidance on release signing and upload/app signing keys.

> Keep your keystore and passwords out of Git history. Add any `key.properties` files to `.gitignore`.

#### 3) Optional: Build split APKs for sideload/testing
```bash
flutter build apk --release --split-per-abi
```

---

### iOS (TestFlight / App Store)

#### 1) Build IPA
```bash
flutter build ipa --release
```
Outputs:
- `.xcarchive` in `build/ios/archive/`
- `.ipa` in `build/ios/ipa/`

#### 2) Upload to App Store Connect
Use Xcode distribute flow or Apple Transport tools as described in Flutter’s iOS release guide.

> iOS builds require macOS + Xcode and an Apple Developer account.

---

## Release Checklist

### Before publishing (both platforms)
- [ ] Update `version:` in `pubspec.yaml`
- [ ] Replace placeholder app name, bundle ID, and icons
- [ ] Confirm all assets are registered and load in **release mode**
- [ ] Verify offline content works in airplane mode
- [ ] Add a Privacy Policy (even if “no data collected”)
- [ ] Create store listing materials: screenshots, short description, full description

### Android (Play Store)
- [ ] Create Play Console app entry
- [ ] Upload AAB
- [ ] Enable/confirm **Play App Signing**
- [ ] Fill out Data safety + privacy declarations
- [ ] Test via Internal testing track before Production

### iOS (App Store)
- [ ] Configure bundle ID + signing in Xcode
- [ ] Upload build to App Store Connect
- [ ] Configure TestFlight testing
- [ ] Submit for App Review with privacy details

---

## Privacy & Data Handling

**Default MVP posture**
- Stores only local progress on-device (unlocks, stars, best %, attempts)
- No account/login required
- No network required to play

If you add analytics or research exports later, implement:
- explicit consent
- anonymized identifiers
- secure storage
- clear user-facing privacy disclosure

---

## Troubleshooting

### Assets not loading
- Validate `pubspec.yaml` indentation and paths
- Run:
```bash
flutter clean
flutter pub get
flutter run
```

### JSON parse errors
- Validate commas, quotes, braces
- Ensure answer indices match `options` length

### Release build issues
- Ensure assets are included and referenced correctly
- Test in `--release` or `--profile` mode, not only debug

---

## Roadmap

- Multi-world selection + scalable content packs
- More question types (matching, ordering, diagram labeling)
- Practice mode (missed-only; spaced repetition)
- Adaptive difficulty by performance
- Teacher mode (assign station sets; export anonymized summaries)
- Content tools (Sheets → JSON exporter + JSON linter)
- Optional cloud sync (explicit consent + privacy controls)

---

## Contributing

Contributions are welcome:
1. Fork the repo
2. Create a branch: `feature/<short-name>`
3. Commit with clear messages
4. Open a PR with screenshots + test notes

Suggested contribution areas:
- new question types
- accessibility (text size, reduced motion)
- content tooling
- tests and CI

---

## Citation

If you use BioQuest in a thesis/paper:
> **BioQuest: Station-Based Quiz Mobile Learning Application (Flutter, Offline-first).**  
> Repository: `<your-repo-url>`  
> Version: `<tag or commit hash>`  
> Accessed: `<date>`

---


## Continuous Integration

This repo includes a GitHub Actions workflow at `.github/workflows/flutter.yml` that runs on pushes and PRs:
- `dart format` (format enforcement)
- `dart analyze` (static analysis)
- `flutter test --coverage` (tests + coverage artifact)
- Android release build (AAB) as an artifact
- iOS build (IPA, no codesign) on tags `v*` or manual dispatch

If your team is not ready to enforce formatting yet, remove the **Check formatting** step in the workflow.

## License

Choose one and add it to `LICENSE`:
- MIT (recommended for open-source)
- Academic use only (restricted distribution)
- Institutional license (if required)

---

## Helpful Official References

- Flutter assets and images: https://docs.flutter.dev/ui/assets/assets-and-images  
- Flutter: Build and release iOS: https://docs.flutter.dev/deployment/ios  
- Android app signing (Google): https://developer.android.com/guide/publishing/app-signing.html  
- Play Console integrity & signing (Play App Signing overview): https://play.google.com/console/about/app-integrity  
- shared_preferences plugin docs: https://pub.dev/packages/shared_preferences
