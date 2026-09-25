# Technical Design

## Boundaries

- Implement the product in Flutter under `lib/` and `assets/`; keep the generated OHOS host shell intact unless the build proves a host change is required.
- Use the repository's Flutter OHOS SDK (3.27.5-ohos-1.0.1, Dart 3.11.5) and current HarmonyOS 5.1 target.
- The first release is offline and local-only. There is no account, server, cloud synchronization, or import flow.

## Architecture

- `lib/models/`: immutable question, notebook, answer-history, and wrong-question state models with explicit JSON conversion.
- `lib/data/`: bundled question-bank loader, schema validation, and local JSON persistence repository.
- `lib/state/`: one `ChangeNotifier` study controller for loading, answering, wrong-question transitions, and notebook CRUD.
- `lib/features/`: Material 3 screens for learning, practice, wrong questions, and personal notebooks.
- `assets/question_bank.json`: pre-generated, versioned built-in question records; load once at startup and keep immutable in memory.
- `tool/validate_question_bank.dart`: deterministic content validation for count, subject distribution, duplicate IDs/stems, required fields, and answer-option references.

Use Flutter SDK primitives (`ChangeNotifier`, `ListenableBuilder`) instead of adding a state-management framework. Keep question/business rules in models, repository, and controller, not in widgets.

## Question Contract

Each built-in question has a stable ID, subject (`subject1` or `subject4`), category, type (`singleChoice` or `judgement`), stem, ordered options, one correct option ID, explanation, and a non-official content marker. Each custom question additionally records its owning notebook and custom origin. The app visibly labels the built-in bank as original, non-official training material.

Generate exactly 2,000 records per subject from categorized, controlled rule/scenario material. Avoid repeated stems and meaningless numeric/name substitutions. Run structural validation over every record; explanations and answers must be reviewed together before accepting a generated batch.

## Local Data Flow

`question_bank.json asset -> bank loader/validator -> immutable question collection -> study controller -> screens`

`answer/custom edit -> controller validation -> versioned user-state model -> JSON encoder -> application documents file -> reload on startup`

Persist a versioned `study_state.json` under the application documents directory. Store custom notebooks/questions, answer history, active/resolved wrong-question state, and practice progress. Write to a temporary sibling file and replace the state file only after the new JSON is flushed. Decode and validate once at startup; a missing file initializes an empty state. Keep the built-in asset separate from mutable user state.

Resolve a wrong question after a correct review by setting its resolved timestamp/state; retain the answer history for past-error statistics. The default wrong-question view filters to active items, with a separate history view.

## OHOS Persistence Compatibility

- The local cache contains `path_provider` 2.1.5 and `path_provider_ohos` 2.2.1. Add both as direct dependencies because the federated `path_provider` package does not declare an OHOS default implementation in its cached pubspec.
- Use `getApplicationDocumentsDirectory()` for durable app-private JSON. Do not depend on shared-preferences, database, or filesystem plugins without an OHOS implementation.
- Let Flutter regenerate `GeneratedPluginRegistrant.ets`; no manual ArkTS persistence bridge is planned.
- Baseline evidence: `flutter build hap --debug --no-codesign` succeeds and produces an unsigned HAP. Ordinary `flutter build hap --debug` stops because `ohos/build-profile.json5` has no signing config. Do not place local P12 paths/passwords in committed files; use DevEco automatic signing for device installation.

## Material 3 Experience

Use a compact `NavigationBar` with learning, wrong questions, and personal notebooks. The learning screen exposes both subjects and resume/progress information. Practice keeps question number/progress, readable answer options, submit feedback, explanation, and next-question action in a stable layout. Wrong questions have active/history filtering and subject filters. Notebook screens provide empty states, create/edit/delete actions, and question management. Use Material 3 controls, restrained road-safety colors, and no promotional onboarding.

## Risks

- Original, non-official questions may not match current official wording or exam coverage. Keep provenance visible, derive questions from categorized rule/scenario material, and do not describe the bank as official.
- A large authored bank can contain subtle answer/explanation mistakes. Validation catches structural defects and duplicates, not legal correctness; review each batch against its supporting rule notes.
- Device installation requires local signing configuration even though unsigned HAP compilation works.
