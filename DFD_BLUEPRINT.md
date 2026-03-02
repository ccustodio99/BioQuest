# BioQuest Application DFD Blueprint

This document provides a formal, numbered Data Flow Diagram (DFD) blueprint for the BioQuest mobile app runtime.

## Scope

- System of interest: `BioQuest mobile app runtime`
- In scope: splash-to-map bootstrap, world selection, map/station gating, quiz attempt lifecycle, results persistence, daily challenge, learning materials, settings/reset
- Out of scope: cloud sync, account/auth, backend/network APIs, telemetry

## External Entities

- `E1 Learner`
- `E2 Device Clock`
- `E3 External File Handler Apps` (OS app intents for non-PDF learning materials)

## Internal Data Stores

- `D1 Content Assets` (bundled JSON + media)
- `D2 Progress Store` (`bioquest_progress_v1`)
- `D3 Selected World Store` (`bioquest_selected_world_id`)
- `D4 Settings Store` (`bioquest_settings_sound_enabled`)
- `D5 Temp Material File Cache` (runtime temp copy before non-PDF open)

## Level 0 DFD (Context)

```mermaid
flowchart LR
  E1["E1 Learner"]
  E2["E2 Device Clock"]
  E3["E3 External File Handler Apps"]
  P0(("P0 BioQuest App"))

  E1 -->|"navigation/actions, answers, booster usage, settings/reset commands"| P0
  P0 -->|"rendered screens, feedback/explanations, unlock/progress/status"| E1

  E2 -->|"current date/time"| P0

  P0 -->|"open-file requests (non-PDF learning materials)"| E3
  E3 -->|"file-open status/error"| P0
```

## Level 1 DFD (Decomposition)

```mermaid
flowchart LR
  E1["E1 Learner"]
  E2["E2 Device Clock"]
  E3["E3 External File Handler Apps"]

  P10(("1.0 Content Loader & Validator"))
  P20(("2.0 World Selection & Unlock Resolver"))
  P30(("3.0 Map/Station Session Orchestrator"))
  P40(("4.0 Quiz Engine & Grading"))
  P50(("5.0 Results & Progress Persistence"))
  P60(("6.0 Learning Materials Handler"))
  P70(("7.0 Settings Manager"))

  D1[("D1 Content Assets")]
  D2[("D2 Progress Store")]
  D3[("D3 Selected World Store")]
  D4[("D4 Settings Store")]
  D5[("D5 Temp Material File Cache")]

  D1 -->|"world index/world content/learning material payload"| P10

  P10 -->|"world index"| P20
  P10 -->|"world content"| P20
  P10 -->|"world content"| P30
  P10 -->|"learning material payload"| P60

  D2 -->|"progress state"| P20
  D3 -->|"selected world id"| P20
  P20 -->|"selected world id"| D3
  P20 -->|"current world summary/world availability"| P30
  P20 -->|"rendered screens, unlock/progress/status"| E1

  E1 -->|"navigation/actions"| P30
  D2 -->|"progress state"| P30
  P30 -->|"quiz session"| P40
  P30 -->|"rendered screens, unlock/progress/status"| E1

  E1 -->|"answers, booster usage"| P40
  D2 -->|"progress state (booster inventory)"| P40
  P40 -->|"quiz attempt"| P50
  P40 -->|"feedback/explanations"| E1

  E2 -->|"current date/time"| P50
  D2 -->|"progress state"| P50
  P50 -->|"progress state updates"| D2
  P50 -->|"unlock/progress/status"| E1
  P50 -->|"updated progress/unlocks"| P30

  E1 -->|"learning material open command"| P60
  P60 -->|"PDF render payload"| E1
  P60 -->|"temp material bytes"| D5
  P60 -->|"open-file request"| E3
  E3 -->|"file-open status/error"| P60
  P60 -->|"file-open status/error"| E1

  E1 -->|"settings/reset commands"| P70
  D4 -->|"settings state"| P70
  P70 -->|"settings state"| D4
  P70 -->|"reset progress command"| P50
  P70 -->|"clear selected world id"| D3
  P70 -->|"settings state/status"| E1
```

## Process Decomposition Notes

- `1.0 Content Loader & Validator`: loads local JSON assets, decodes and validates content packs.
- `2.0 World Selection & Unlock Resolver`: determines accessible world and selection state from content + progress + selected world preference.
- `3.0 Map/Station Session Orchestrator`: resolves station accessibility and prepares station quiz sessions.
- `4.0 Quiz Engine & Grading`: grades MCQ/TF/MSQ answers, applies boosters, and emits `quiz attempt` data.
- `5.0 Results & Progress Persistence`: applies attempts, updates station bests, attempts log, daily challenge streak/rewards, and writes progress.
- `6.0 Learning Materials Handler`: opens PDFs in-app; for non-PDF writes temp file and invokes external file handlers.
- `7.0 Settings Manager`: reads/writes sound setting, triggers progress reset, and clears selected world preference.

## Data Dictionary

| Data Flow / Store Payload | Description |
|---|---|
| `world index` | `worldId`, `title`, `subtitle`, `assetPath`, optional cover metadata |
| `world content` | world title/subtitle + stations/questions/micro-lessons/optional zones |
| `quiz session` | `sessionId`, `type`, `passPercent`, `questions[]`, `stationId?`, `worldId` |
| `quiz attempt` | percent/stars/correct totals/result list/wrong-by-topic/subtopic/difficulty |
| `progress state` | world records, attempt logs, booster inventory, daily challenge progress |
| `selected world id` | currently selected world identifier |
| `settings state` | `soundEnabled` |
| `learning material payload` | `assetPath`, `fileType`, optional `worldIds` filter |
| `daily challenge date key` | date key format `YYYY-MM-DD` |
| `file-open status` | external open result (`done` or error message) |

## L0-L1 Balancing Matrix

| L0 External Flow | L1 Representation |
|---|---|
| `E1 -> P0 navigation/actions, answers, booster usage, settings/reset commands` | `E1 -> P30`, `E1 -> P40`, `E1 -> P60`, `E1 -> P70` |
| `P0 -> E1 rendered screens, feedback/explanations, unlock/progress/status` | `P20 -> E1`, `P30 -> E1`, `P40 -> E1`, `P50 -> E1`, `P60 -> E1`, `P70 -> E1` |
| `E2 -> P0 current date/time` | `E2 -> P50` |
| `P0 -> E3 open-file requests (non-PDF)` | `P60 -> E3` |
| `E3 -> P0 file-open status/error` | `E3 -> P60` |

## Validation Scenarios

1. Bootstrap: `1.0 -> 2.0 -> 3.0` uses world index, selected world id, and progress state.
2. Station quiz: `3.0 -> 4.0 -> 5.0` covers session creation, grading, and persistence.
3. Unlock progression: `5.0 -> D2 -> 2.0/3.0` reflects pass-unlock behavior.
4. Daily challenge: `E2 -> 5.0` with date key and one-per-day reward eligibility.
5. Booster usage: `E1 -> 4.0` with progress-backed booster inventory from `D2`.
6. Learning materials: PDF in-app path and non-PDF external open path through `6.0` + `D5` + `E3`.
7. Settings reset: `E1 -> 7.0 -> 5.0` plus `7.0 -> D3` clear selection.
8. Error paths: content validation/load failure and file-open status/error are modeled as return/error data flows.

## Source Anchors

- [content_repository.dart](lib/features/content/data/content_repository.dart)
- [content_providers.dart](lib/features/content/presentation/content_providers.dart)
- [progress_store.dart](lib/features/progress/data/progress_store.dart)
- [progress_controller.dart](lib/features/progress/application/progress_controller.dart)
- [progress.dart](lib/features/progress/domain/progress.dart)
- [quiz_controller.dart](lib/features/quiz/application/quiz_controller.dart)
- [quiz_screen.dart](lib/features/quiz/quiz_screen.dart)
- [results_screen.dart](lib/features/results/results_screen.dart)
- [daily_challenge_screen.dart](lib/features/daily_challenge/daily_challenge_screen.dart)
- [learning_materials_screen.dart](lib/features/map/learning_materials_screen.dart)
- [learning_material_opener_io.dart](lib/features/map/learning_materials/learning_material_opener_io.dart)
- [settings_store.dart](lib/features/settings/settings_store.dart)
- [settings_screen.dart](lib/features/settings/settings_screen.dart)
