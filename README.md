# BioQuest - Station-Based Quiz Learning Game (Flutter, Offline-first)

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)](#tech-stack)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)](#build--release)
[![License](https://img.shields.io/badge/License-MIT-green)](#license)

BioQuest is an offline-first station-map quiz game that turns learning content
into a guided journey of stations, checkpoints, and boss encounters. Players
progress by passing short quizzes, earning stars, and unlocking the next stop.

## Table of Contents

- [Project Status](#project-status)
- [Key Features](#key-features)
- [App Flow](#app-flow)
- [Architecture and DFD](#architecture-and-dfd)
- [Tech Stack](#tech-stack)
- [Content and Data](#content-and-data)
- [Scoring and Unlocking](#scoring-and-unlocking)
- [Offline Persistence](#offline-persistence)
- [Project Structure](#project-structure)
- [Setup](#setup)
- [CI and Quality Gates](#ci-and-quality-gates)
- [Build and Release](#build-and-release)
- [Assets](#assets)
- [Security](#security)
- [Contributing](#contributing)
- [License](#license)

## Project Status

- MVP-ready: station map, quizzes (MCQ/TF/MSQ), scoring, checkpoints, daily
  challenge, learning materials.
- Offline-first: content and progress are stored locally.
- CI workflows are included for format/analyze/test and release builds.

## Key Features

- Station map progression with checkpoints and boss badges.
- MCQ, True/False, and Multi-select quizzes with explanations and hints.
- Micro-lesson card per station; hints fall back to the first micro-lesson bullet.
- Boosters: Hint and 50/50 (hides two incorrect options on MCQ).
- Daily Challenge: 5 rotating questions per day with streak rewards.
- Learning materials library that opens PDFs/Docs/PPTs from assets.
- Local progress tracking (best percent, stars, attempt logs, boosters).

## App Flow

Core navigation:

1. Splash
2. World select
3. Map
4. Station preview
5. Quiz
6. Results
7. Map

Optional branches from the map header:

- Daily Challenge
- Learning Materials
- Settings

## Architecture and DFD

- Data Flow Diagram blueprint (L0 + L1, formal numbered Mermaid):
  [DFD_BLUEPRINT.md](DFD_BLUEPRINT.md)

## Tech Stack

- Flutter + Dart
- State management: Riverpod (`flutter_riverpod`)
- Local persistence: `shared_preferences`
- Learning material viewer: `open_filex` + `path_provider`

## Content and Data

### World index

`assets/content/worlds.json`

Required fields per world:
- `worldId`
- `title`
- `subtitle`
- `assetPath`

Optional fields:
- `cover_asset` or `coverAsset` (shown on the world select screen)
- Extra metadata (e.g., `language`, `audience`) is currently ignored by the app.

### World data

`assets/content/world_<n>.json`

Top-level fields:
- `worldId`, `title`, `subtitle`
- `stations[]`
- `zones[]` (optional; validated but map visuals are currently defined in code)

Station fields:
- `id`, `title`, `passPercent`, `isCheckpoint`, `isBoss`, `microLesson`,
  `questions[]`
- Optional: `stationSpriteAsset`, `stationHeroAsset`, `questionSelection`

Micro-lesson:
- String (single bullet), or
- Object with `title`, `bullets` (3-7 entries), and optional `imageAsset`

Question selection rule (optional):
```
"questionSelection": {
  "total": 8,
  "difficulty": { "easy": 50, "medium": 30, "hard": 20 }
}
```

Question types:
- `mcq`: `options[]`, `answerIndex`
- `tf`: `answerBool`
- `msq`: `options[]`, `answerIndices[]` (exact match)

All questions must include `explanation` and `difficulty` (`easy`, `medium`,
`hard`). Optional fields: `topic`, `subtopic`, `cognitive`, `hint`.

### Learning materials

`assets/content/learning_materials.json`

```
{
  "learningMaterials": [
    {
      "id": "lm_cell_theory_reference",
      "title": "Cell Theory Reference",
      "subtitle": "One-page overview",
      "assetPath": "assets/learning_materials/cell_theory_reference.pdf",
      "fileType": "pdf",
      "worldIds": ["world_1"]
    }
  ]
}
```

If `worldIds` is omitted or empty, the material is shown for all worlds.

### Zone visuals

Map zone colors and sprites are defined in
`lib/features/map/world_map_models.dart`. If you reorder or add stations,
update the zone definitions there (or rely on the fallback zone generator).

## Scoring and Unlocking

- `scorePercent = correct / total * 100`
- Pass if `scorePercent >= passPercent`
- Stars:
  - `>= 90%` -> 3 stars
  - `>= 75%` -> 2 stars
  - `>= passPercent` -> 1 star
  - below pass -> 0 stars

Unlocking:
- Station 1 is unlocked by default.
- Passing station `i` unlocks station `i + 1`.
- Worlds unlock when the previous world is fully passed.
- Best percent and best stars are retained across retries.

Daily Challenge uses a fixed `passPercent` of 75.

## Offline Persistence

Stored with `shared_preferences`:
- Progress key: `bioquest_progress_v1` (versioned JSON)
- Selected world: `bioquest_selected_world_id`
- Settings: `bioquest_settings_sound_enabled`

Progress JSON tracks per-world station results, attempt logs (capped at 200),
booster inventory, and daily challenge streaks.

## Project Structure

```
lib/
  app/
  features/
    content/
    daily_challenge/
    map/
    progress/
    quiz/
    results/
    settings/
    splash/
    station/
    worlds/
  shared/
  widgets/
assets/
  branding/
  backgrounds/
  content/
  learning_materials/
  map_nodes/
  sprites/
test/
tools/
scripts/
```

## Setup

### Prerequisites
- Flutter SDK (stable)
- Android Studio or Xcode for device builds

### Run locally
```bash
flutter pub get
flutter run
```

### Quality checks
```bash
dart format . --set-exit-if-changed
dart analyze
flutter test --coverage
```

## CI and Quality Gates

Workflows live in `.github/workflows/`:
- `flutter.yml` runs format/analyze/test and builds an Android AAB.
- `release.yml` builds Android AAB + iOS IPA for tags `v*`.

## Build and Release

### Android (AAB)
```bash
flutter build appbundle --release
```

### iOS (IPA, unsigned)
```bash
flutter build ipa --release --no-codesign
```

Release workflow builds artifacts on tag pushes (`v*`) and attaches them to a
GitHub release.

## Assets

Map node sprites used by `StationNodeIcon`:
- `assets/map_nodes/station_locked.png`
- `assets/map_nodes/station_unlocked.png`

Keep these square and consistent in size to preserve glow and badge alignment.
The `tools/crop_station_nodes.py` script can still generate these assets from a
strip if needed.

## Security

Do not open public issues for security reports. See `SECURITY.md`.

## Contributing

See `CONTRIBUTING.md` for development workflow and PR expectations.

## License

MIT - see `LICENSE`.
