# AGENTS.md — BioQuest (Flutter) Agent Instructions

This file is **for coding agents** (and fast-onboarding humans). It complements `README.md` by documenting the **precise build/test/release workflow, conventions, and guardrails** an agent should follow when working in this repo. citeturn0search0turn0search7

> **Scope rule:** If there are multiple `AGENTS.md` files, the **closest** one to the file you are editing should take precedence (subdirectory instructions override root instructions). citeturn0search0turn0search1

---

## 1) Mission & Non‑Goals

### Mission
BioQuest is an **offline-first station-map quiz game** designed to motivate learning through:
- progression (stations → checkpoints → boss),
- short quiz encounters,
- immediate feedback and explanations,
- mastery gating (unlock rules).

### Non‑Goals (unless explicitly requested)
- Adding account systems or cloud sync
- Collecting personally identifiable data
- Introducing network dependencies for core gameplay
- Large refactors without clear benefit and test coverage

---

## 2) Agent Operating Principles

1. **Keep changes minimal and reviewable.**
   - Prefer small PRs; avoid “rewrite everything” refactors.
2. **Always run checks before finishing:**
   - `dart format`, `dart analyze`, `flutter test`.
3. **Never commit secrets.**
   - Do not add keystores, `key.properties`, `.env`, API keys, or tokens.
4. **Maintain offline-first behavior.**
   - Gameplay must work in airplane mode; content loads from assets.
5. **Update docs + content schema when you change behavior.**
   - If you change scoring, unlocking, JSON schema, or screens, update `README.md` or relevant docs.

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

> The CI workflow is designed to run these checks automatically if configured. citeturn0search7

---

## 4) Repository Orientation

> If the repo structure differs, locate the equivalents by searching `lib/`, `assets/`, and `test/`.

### Typical layout
- `lib/` — app code
  - `screens/` — UI screens
  - `services/` — content loading, progress persistence
  - `models/` — content + progress models
- `assets/`
  - `content/` or `questions/` — JSON quiz content
  - `ui/`, `backgrounds/` — UI graphics, map tiles, icons
- `.github/workflows/` — CI + release automation

### Core runtime flows
- **Bootstrap:** load world JSON + load local progress
- **Map:** show stations; enforce lock/unlock
- **Quiz:** render question types; validate answers; feedback
- **Results:** compute score/stars; persist progress; unlock next

---

## 5) Build & Test Instructions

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
  - show a user-friendly error state (e.g., “Content pack invalid”)
  - log technical details in debug only (avoid leaking content in production logs)

### Performance
- Avoid rebuilding the entire map/quiz unnecessarily.
- Keep asset decoding/slicing efficient; cache where appropriate.

---

## 7) Content & JSON Schema Rules

BioQuest depends on stable JSON content packs. When you touch content parsing or schema:

### Required guarantees
- Station IDs and question IDs must be unique within the loaded world.
- Answer indices must be in bounds.
- Every question must include an explanation (for formative feedback).

### Suggested schema (baseline)
**World**
- `worldId`, `title`, `subtitle`, `stations[]`

**Station**
- `id`, `title`, `passPercent`, `isCheckpoint`, `isBoss`, `microLesson`, `questions[]`

**Question types**
- `mcq`: `options[]`, `answerIndex`
- `tf`: `answerBool`
- `msq`: `options[]`, `answerIndices[]` (exact match)

### Schema change policy
If you change schema:
1. Update the parser with backwards compatibility if possible.
2. Update sample JSON and documentation.
3. Add tests validating schema parsing and error messages.

---

## 8) Scoring, Stars, and Unlocking Rules (Default)

> If the repo implements different thresholds, treat the code as source of truth and update this section to match.

- `scorePercent = correct / total * 100`
- PASS if `scorePercent >= passPercent`

**Stars (recommended default)**
- Fail: 0
- Pass:
  - ≥ 90% → 3 stars
  - ≥ 75% → 2 stars
  - ≥ passPercent → 1 star

**Unlocking**
- Station 1 unlocked by default
- Passing station `i` unlocks `i+1`
- Track best percent + best stars; retries can improve bests

---

## 9) Data Persistence Rules (Offline)

Default: local persistence via `shared_preferences` (non-critical storage).
- Store progress as versioned JSON (e.g., `bioquest_progress_v1`)
- Never store PII by default

If you add exports or analytics:
- Require explicit consent
- Default to anonymized identifiers
- Document data retention and security posture

---

## 10) UI/UX Guardrails (Production Readiness)

### Accessibility & usability
- Respect text scaling (`MediaQuery.textScaleFactor`)
- Ensure tappable targets are reasonably sized
- Maintain readable contrast (even if grayscale assets are used for prototypes)

### Localization readiness (recommended)
- Avoid hard-coded strings deep in widgets if you anticipate translation.
- Centralize user-facing strings where practical.

---

## 11) Security & Privacy

- Do not add tracking without a clear privacy policy.
- Do not log quiz answers or user behavior in production unless explicitly required.
- Keep secrets out of the repo. Use environment variables/CI secrets for deployment.

For vulnerability reporting, follow `SECURITY.md` (if present). GitHub supports a dedicated security policy file for private reporting flows. citeturn0search7

---

## 12) PR / Commit Expectations (Agent Mode)

### Before you open a PR
- Run:
  ```bash
  dart format . --set-exit-if-changed
  dart analyze
  flutter test
  ```
- Ensure the app launches and the main flow works:
  - Map → Station → Quiz → Result → Map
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
- Use Play Console “App signing” and CI secrets for signing automation.

### iOS
- Builds require signing for App Store distribution.
- CI may build unsigned IPAs; final publishing requires proper certs/profiles.

---

## 14) Known Risk Areas (Be Careful)

- JSON parsing: malformed content can crash boot flow—always validate inputs.
- Unlock logic regressions: add tests for boundary cases.
- Multi-select grading: enforce exact match to avoid false positives.
- Asset paths: `pubspec.yaml` asset registration is indentation-sensitive.

---

## 15) When Unsure

If repo reality differs from this file:
1. Search for existing conventions (`analysis_options.yaml`, existing tests, services).
2. Follow the established patterns.
3. Update this `AGENTS.md` so future agents have accurate guidance.

---

## Appendix: Why this file exists

AGENTS.md is intended to be a predictable place where humans write **agent-focused instructions**: build steps, tests, conventions, and project rules that don’t belong in a human-facing README. citeturn0search0turn0search3turn0search7
