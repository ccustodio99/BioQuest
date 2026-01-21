# AGENTS.md - BioQuest (Flutter) Agent Instructions

This file is for coding agents (and fast-onboarding humans). It complements
`README.md` by documenting the precise build/test workflow, conventions, and
guardrails that apply when working in this repo.

Scope rule: If there are multiple `AGENTS.md` files, the closest one to the
file you are editing takes precedence (subdirectory instructions override
root instructions).

---

## 1) Mission and Non-Goals

### Mission
BioQuest is an offline-first station-map quiz game designed to motivate
learning through:
- progression (stations -> checkpoints -> boss)
- short quiz encounters
- immediate feedback and explanations
- mastery gating (unlock rules)

### Non-Goals (unless explicitly requested)
- Adding account systems or cloud sync
- Collecting personally identifiable data
- Introducing network dependencies for core gameplay
- Large refactors without clear benefit and test coverage

---

## 2) Agent Operating Principles

1. Keep changes minimal and reviewable.
2. Always run checks before finishing:
   - `dart format . --set-exit-if-changed`
   - `dart analyze`
   - `flutter test --coverage`
3. Never commit secrets.
4. Maintain offline-first behavior (content loads from assets).
5. Update docs and content schema if behavior changes.

---

## 3) Quick Start (Local Dev)

### Prerequisites
- Flutter SDK (stable)
- Android Studio or VS Code with Flutter extensions
- Xcode (macOS) for iOS builds

### Common commands
```bash
flutter doctor
flutter pub get
flutter run
```

### Quality gates (required)
```bash
dart format . --set-exit-if-changed
dart analyze
flutter test --coverage
```

---

## 4) Repository Orientation

### Actual layout
- `lib/`
  - `app/` - app shell and router
  - `features/` - feature modules
    - `content/` - JSON parsing, content providers
    - `daily_challenge/`
    - `map/`
    - `progress/`
    - `quiz/`
    - `results/`
    - `settings/`
    - `splash/`
    - `station/`
    - `worlds/`
  - `shared/` - theme and shared UI
  - `widgets/` - app-wide widgets (e.g., station node icon)
- `assets/`
  - `content/` - world JSON and learning materials index
  - `learning_materials/` - PDFs, docs, slides
  - `map_nodes/`, `sprites/`, `backgrounds/`, `branding/`
- `test/` - unit and widget tests

### Core runtime flows
- Bootstrap: load `assets/content/worlds.json`, then selected world JSON
- Map: show stations and lock/unlock gating
- Station preview -> quiz session -> results
- Daily challenge and learning materials from map header
- Settings (sound toggle, reset progress)

---

## 5) Build and Test Instructions

### Local build sanity checks
- Android debug:
  ```bash
  flutter run
  ```
- Android release artifact:
  ```bash
  flutter build appbundle --release
  ```
- iOS (macOS only):
  ```bash
  flutter build ipa --release
  ```

### Testing strategy
Minimum expectations for any feature PR:
- Unit tests for pure logic (scoring, unlocking, answer validation)
- Widget tests for high-risk UI flows (quiz navigation, result screen)

If tests do not exist yet:
- Add at least one test that guards your change.
- Document what you manually verified (device type, OS version).

---

## 6) Coding Conventions

### Dart/Flutter style
- Prefer small, composable widgets.
- Avoid business logic in widget build methods.
- Extract domain logic to services/controllers.
- Use immutable models where practical.
- Use explicit naming: `StationProgress`, `WorldContent`, `QuizResult`.

### Error handling
- Fail gracefully on content errors:
  - show a user-friendly error state (e.g., "Content pack invalid")
  - log technical details in debug only

### Performance
- Avoid rebuilding the entire map/quiz unnecessarily.
- Keep asset decoding/slicing efficient; cache where appropriate.

---

## 7) Content and JSON Schema Rules

BioQuest depends on stable JSON content packs.

### World index (`assets/content/worlds.json`)
Required:
- `worldId`, `title`, `subtitle`, `assetPath`
Optional:
- `cover_asset` or `coverAsset`
Extra metadata is allowed but currently ignored by the app.

### World (`assets/content/world_<n>.json`)
Top-level fields:
- `worldId`, `title`, `subtitle`, `stations[]`, optional `zones[]`

Station:
- `id`, `title`, `passPercent`, `isCheckpoint`, `isBoss`, `microLesson`,
  `questions[]`
- Optional: `stationSpriteAsset`, `stationHeroAsset`, `questionSelection`

Micro-lesson:
- String, or object with `title`, `bullets` (3-7 entries), optional
  `imageAsset`.

Question selection (optional):
- `total` (positive int)
- `difficulty` (weights for `easy`, `medium`, `hard`)

Question types:
- `mcq`: `options[]`, `answerIndex`
- `tf`: `answerBool`
- `msq`: `options[]`, `answerIndices[]` (exact match)

All questions must include:
- `id`, `prompt`, `explanation`, `difficulty`
- Optional: `topic`, `subtopic`, `cognitive`, `hint`

Validation guarantees:
- Station IDs and question IDs are unique.
- Answer indices are in bounds.
- Every question includes an explanation.
- Zone station lists are contiguous and cover all stations if `zones` is set.

### Learning materials (`assets/content/learning_materials.json`)
- `learningMaterials[]` with `id`, `title`, `subtitle`, `assetPath`, `fileType`
- `worldIds` optional; empty or missing means "all worlds"

---

## 8) Scoring, Stars, and Unlocking

- `scorePercent = correct / total * 100`
- PASS if `scorePercent >= passPercent`

Stars:
- Fail: 0
- Pass:
  - >= 90% -> 3 stars
  - >= 75% -> 2 stars
  - >= passPercent -> 1 star

Unlocking:
- Station 1 unlocked by default.
- Passing station `i` unlocks station `i + 1`.
- Worlds unlock when the previous world is fully passed.
- Best percent and stars are retained across retries.

Daily Challenge uses a fixed `passPercent` of 75.

---

## 9) Data Persistence Rules (Offline)

Default: local persistence via `shared_preferences`.

Keys:
- Progress: `bioquest_progress_v1` (versioned JSON)
- Selected world: `bioquest_selected_world_id`
- Sound setting: `bioquest_settings_sound_enabled`

Progress JSON includes world records, attempt logs (max 200), booster inventory,
and daily challenge streaks. Never store PII by default.

---

## 10) UI/UX Guardrails (Production Readiness)

### Accessibility and usability
- Respect text scaling (`MediaQuery.textScaleFactor`)
- Ensure tappable targets are reasonably sized
- Maintain readable contrast

### Localization readiness (recommended)
- Avoid hard-coded strings deep in widgets if you anticipate translation.
- Centralize user-facing strings where practical.

---

## 11) Security and Privacy

- Do not add tracking without a clear privacy policy.
- Do not log quiz answers or user behavior in production unless required.
- Keep secrets out of the repo. Use environment variables/CI secrets.

---

## 12) PR and Commit Expectations (Agent Mode)

### Before you open a PR
- Run:
  ```bash
  dart format . --set-exit-if-changed
  dart analyze
  flutter test --coverage
  ```
- Ensure the main flow works:
  - Map -> Station -> Quiz -> Result -> Map
  - Pass unlocks next station
  - Fail keeps next locked

### PR description should include
- Summary of changes (what/why)
- Test evidence (commands + results)
- Screenshots for UI changes (before/after)
- Any schema changes + migration notes

### Commit guidance
- Use clear, imperative commit messages:
  - `Add station unlock persistence`
  - `Fix MSQ exact-match validation`

---

## 13) Release Guidance (Real Deployment)

### Android
- Prefer AAB:
  ```bash
  flutter build appbundle --release
  ```
- Do not commit keystores or signing properties.
- Use Play Console "App signing" and CI secrets for signing automation.

### iOS
- Builds require signing for App Store distribution.
- CI may build unsigned IPAs; final publishing requires proper certs/profiles.

---

## 14) Known Risk Areas (Be Careful)

- JSON parsing: malformed content can crash boot flow.
- Unlock logic regressions: add tests for boundary cases.
- Multi-select grading: enforce exact match to avoid false positives.
- Zone visuals are defined in code (`world_map_models.dart`); update when
  station counts or ordering change.
- Asset paths: `pubspec.yaml` asset registration is indentation-sensitive.

---

## 15) When Unsure

If repo reality differs from this file:
1. Search for existing conventions (`analysis_options.yaml`, tests, services).
2. Follow established patterns.
3. Update this `AGENTS.md` so future agents have accurate guidance.

---

## Appendix: Why this file exists

`AGENTS.md` is intended to be a predictable place for agent-focused instructions
that do not belong in the human-facing README.
