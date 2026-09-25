# Implementation Plan

## Ordered Work

1. **Build the question corpus**
   - Define the serialized question schema and category distribution for both subjects.
   - Produce exactly 2,000 unique questions for each subject, with explanations and non-official markers.
   - Add `tool/validate_question_bank.dart`; reject wrong totals, duplicated IDs/stems, missing fields, invalid answers, and category gaps.
   - Verify the validator reports exactly 2,000 per subject and 4,000 total.
   - Commit: `feat: add original driving question bank`.

2. **Add models and local persistence**
   - Add `path_provider` 2.1.5 and direct `path_provider_ohos` 2.2.1 dependencies.
   - Implement immutable question, notebook, and answer-history models plus JSON serialization.
   - Implement versioned local state storage under the application documents directory with temp-file replacement and startup recovery for missing state.
   - Keep bundled bank and mutable user state in separate repositories/files.
   - Commit: `feat: persist local study and notebook data`.

3. **Implement study state and practice flow**
   - Add a `ChangeNotifier` controller for subject selection, repeatable sequential/random practice, answer feedback, explanations, progress, and wrong-question state transitions.
   - Correct review moves an item from active mistakes to resolved history without deleting historical answers.
   - Commit: `feat: add repeatable driving practice and wrong review`.

4. **Build the Material 3 app experience**
   - Replace the starter counter with a learning home, practice screen, active/history wrong-question views, and personal notebook/question CRUD.
   - Add responsive empty, validation, loading, and save-failure states.
   - Keep all labels and behavior suitable for Chinese-language use; visibly mark the built-in bank as non-official.
   - Commit: `feat: add Material 3 learning and notebook screens`.

5. **Verify and close**
   - Run `flutter analyze`.
   - Run `dart run tool/validate_question_bank.dart`.
   - Build the implemented OHOS app using `flutter build hap --debug --no-codesign` and record the HAP result. Signed device installation remains dependent on local DevEco automatic signing.
   - Review `git diff --check` and confirm every code batch has its own conventional commit; stage only files changed for this task.

## Change Boundary

Expected product files are `pubspec.yaml`, generated `pubspec.lock`/OHOS plugin registration, `lib/**`, `assets/question_bank.json`, and `tool/validate_question_bank.dart`. Add the three Trellis planning artifacts to the planning commit. Do not stage the untracked starter project files wholesale. Avoid manual edits to generated OHOS files.

## Rollback Points

- If the OHOS path-provider implementation fails during plugin registration or HAP build, remove that dependency pair before changing the host shell; reassess an OHOS-native bridge only with concrete build evidence.
- Keep question assets, persistence, state logic, and UI in separate commits so a failing HAP or data validation step can be isolated and reverted by commit.
