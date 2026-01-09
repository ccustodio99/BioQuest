# Contributing to BioQuest

Thanks for considering a contribution. BioQuest is built to support learning through game-like progression. Contributions that improve **clarity**, **accessibility**, and **learning outcomes** are especially welcome.

## Ground Rules

- Be respectful and constructive. Follow `CODE_OF_CONDUCT.md`.
- Prefer small, focused pull requests.
- Document user-facing changes (README or in-app copy).

## Development Setup

### Prerequisites
- Flutter SDK
- Android Studio / Xcode (for device builds)

### Install dependencies
```bash
flutter pub get
```

### Run the app
```bash
flutter run
```

### Quality checks (required)
```bash
dart format .
dart analyze
flutter test --coverage
```

> CI will run these checks automatically on PRs.

## Branching & Commits

Suggested branch names:
- `feature/<short-name>`
- `fix/<short-name>`
- `docs/<short-name>`

Commit messages:
- Use clear, imperative messages (e.g., `Add station unlock rules`)
- Reference issues when applicable (`Fixes #123`)

## Pull Requests

A good PR:
- Explains **what** changed and **why**
- Includes screenshots for UI changes
- Adds tests or explains why testing is not applicable
- Keeps scope minimal (one change-set per PR)

## Adding / Editing Questions

If questions are bundled as JSON in `assets/questions/`:
- Validate JSON formatting
- Keep difficulty tags consistent
- Provide explanations for correct answers where possible

## Reporting Bugs

Please use the Bug Report issue form. If you suspect a security issue, follow `SECURITY.md` instead of opening a public issue.

## Code Review Expectations

Maintainers may request:
- Smaller PRs
- Refactoring for readability
- Accessibility improvements (font scaling, contrast, tap targets)
- Localization readiness (string extraction)

