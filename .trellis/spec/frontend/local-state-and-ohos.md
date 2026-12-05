# Flutter Local State and OHOS

## Scenario: Offline Study Data

### 1. Scope / Trigger

- Trigger: Features that load the bundled question bank, update practice state, or save user-created notebooks.
- Flow: Flutter screen -> `StudyController` -> typed model -> `LocalStateRepository` -> application documents directory.
- The built-in question bank is a read-only asset. User state must never rewrite or embed modifications into that asset.

### 2. Signatures

```dart
static Future<StudyController> load({
  QuestionBankRepository? questionBankRepository,
  LocalStateRepository? stateRepository,
})

Future<LocalStudyState> LocalStateRepository.load()
Future<void> LocalStateRepository.save(LocalStudyState state)

Future<AnswerResult> StudyController.answer(
  String questionId,
  String selectedOptionId, {
  bool advancePracticePosition = true,
})
```

Use `saveCustomQuestion` and notebook CRUD methods on `StudyController` for user data. Screens must not write JSON files or update `LocalStudyState` directly.

### 3. Contracts

- Asset: `assets/question_bank.json` has `schemaVersion: 1`, `sourceLabel`, and `questions`. Each question has a stable `id`, `subject`, `category`, `type`, `stem`, `options`, `correctOptionId`, `explanation`, and `isOfficial: false`.
- Durable file: `study_state.json` in `getApplicationDocumentsDirectory()`. The top-level object has `schemaVersion: 1`, `notebooks`, `customQuestions`, `answerHistory`, `wrongQuestions`, and `practicePositions`.
- Dates are ISO 8601 strings. Subjects serialize as `subject1` or `subject4`; question types serialize as `judgement` or `singleChoice`.
- Missing state initializes `LocalStudyState.empty()`. Unsupported schema versions and malformed JSON fail loading; do not silently replace a user's state with empty data.
- Saves write and flush `study_state.json.tmp`, preserve the previous file as `.bak`, then rename the temporary file into place. Startup restores the backup if the primary file is absent.
- Wrong records retain `firstWrongAt`, `lastWrongAt`, `wrongCount`, and optional `resolvedAt`. A correct answer resolves an active record without deleting answer history. A later wrong answer reactivates it.
- `advancePracticePosition` is true only for sequential built-in subject practice. Wrong-question review and custom notebook practice still record answers but do not move the built-in question cursor.
- Add both `path_provider` and `path_provider_ohos` as direct dependencies. The OHOS implementation must be present in `.flutter-plugins-dependencies`; do not hand-edit generated plugin registrants.

### 4. Validation & Error Matrix

| Condition | Behavior |
| --- | --- |
| Asset missing, malformed, duplicated, or not 2,000 questions per subject | Fail startup with a visible retry state. |
| State file missing | Start with empty user state. |
| State schema unsupported or JSON malformed | Keep the file untouched and show startup failure. |
| Selected option is not part of the question | Reject the answer before persisting history. |
| Custom notebook name or question fields are invalid | Reject the mutation and keep the existing state. |
| File write or rename fails | Surface a save error; retain the previous file or backup for recovery. |

### 5. Good / Base / Bad Cases

- Good: answer an active wrong question correctly; `resolvedAt` is set and the prior incorrect answer remains in `answerHistory`.
- Base: first launch has no `study_state.json`; the bundled questions load and empty local state is used.
- Bad: catch a parse error and overwrite the state file with an empty state. This destroys recoverable user data and is forbidden.

### 6. Tests Required

- Model round-trip: serialize and decode each state record, including resolved and active wrong questions.
- Persistence: missing file initializes empty state; save/reload preserves notebooks, questions, answer history, and progress; interrupted replacement restores `.bak`.
- Controller: incorrect then correct review moves one question from active to resolved while retaining both answer records; another incorrect answer reactivates it.
- Progress: review and custom-question answers leave `practicePositions` unchanged; sequential built-in answers advance it once.
- OHOS release check: run `flutter analyze`, `dart run tool/validate_question_bank.dart`, and `flutter build hap --debug --no-codesign`.

### 7. Wrong vs Correct

Wrong: a screen writes to `study_state.json` or rewrites the built-in asset when a user edits a question.

Correct: the screen calls `StudyController.saveCustomQuestion`; the controller validates and serializes a custom question into `LocalStudyState`, while the bundled bank remains read-only.

Wrong: depend on `path_provider` alone and assume its federated package registers an OHOS implementation.

Correct: declare `path_provider_ohos` directly, resolve packages, and confirm the OHOS plugin graph before building the HAP.
