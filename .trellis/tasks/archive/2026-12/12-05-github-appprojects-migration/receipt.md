# Migration acceptance receipt

Date: 2026-12-05. Public repository: `azurekiln2333/azurekiln-carlearning`.

## Source and cloud acceptance

- Preserved the original six commits; original main was `98896d8243aad8ef8b3760e6d3e57da58a43efe9`.
- Migration PR #1 merged as `900ef9f4d182c3c0dc4afd4969df35b931b056cb`, tree `7b1a8b13f313bd15570315ab8f4f27187dc5be21`.
- PR run `47516256638` succeeded at `24454632b319da1cfbfc3b1d9175440d3a9781c7`.
- Main run `47519864363`: push, branch main, attempt 1, completed/success, completed 2026-12-05T13:12:30Z. All ten required jobs succeeded: hosted-runner guard, application analysis/tests/question validation, seven platform builds, aggregate acceptance. Tag-only draft publication was correctly skipped.
- Android uses official Flutter 3.41.9 / `00b0c91f06209d9e4a41f71b7a512d6eb3b9c694`. This preserves the existing Gradle 8.14, AGP 8.11.1 and Kotlin 2.2.20 configuration. Desktop/iOS/web use Flutter 3.50.0; OHOS uses 3.41.10-ohos-1.0.1. Immutable pins are in the workflow and setup helpers.
- Android APKs are debug-signed; iOS and OHOS packages are unsigned; macOS is ad-hoc signed. Web is compilation evidence, with no claim of web persistence support. Checksums/provenance and 14-day retention are recorded per package.

## Old/new/GitHub identity

Old checkout: `D:/MyOtherNewProj/carlearning`. New checkout: `E:/MyNewProjects/AppProjects/azurekiln-carlearning`.

The new checkout was cloned from GitHub only after the merged main run succeeded. At the accepted application revision above, both clean main checkouts and GitHub have the same commit and tree. Independent read-only inspection compared all 995 tracked paths, modes, blob identities and working-file Git hashes: no missing file or Git-content difference. GitHub's recursive tree response was not truncated. Nineteen physical byte hashes differed only by CRLF/LF; all nineteen matched after line-ending normalization.

Application `lib/`, `assets/`, `pubspec.yaml` and `pubspec.lock` are unchanged from the preserved original main. All 154 native/web platform source files were added to tracking without modifying their original content.

Tracked integration inventory at this revision: Trellis 70, Claude 53, Codex 8, shared skills 46 and Pi 8 files. `.trellis/.developer` contains `lichengyu`; `.trellis/.version` contains `0.6.17`. Neither is ignored. Tracked-but-ignored files, tracked generated-output/credential candidates and AI attribution in the 18 reachable commits: zero. Both fetch and push use the canonical GitHub HTTPS remote. Only main remains, with no open PR.

This receipt and its archive/journal changes are documentation-only descendants. After their push, acceptance requires a fresh successful first-attempt push workflow at the final main SHA, fast-forward of both checkouts, and another commit/tree/status comparison. The final SHA/run/artifact receipt is supplied to the new coordinator and central signer without rewriting this document to reference its own commit.

## Preservation and worktrees

The old checkout is retained. Its excluded files are generated builds, SDK/dependency/cache trees, IDE state, machine configuration and Trellis runtime, with no additional application source discovered. The earlier physical audit counted 754 excluded files; this is a timestamped inventory, not a claim about later cache counts.

Fifteen old-only local configuration/runtime files (10,468 bytes) were copied and SHA256-checked into `E:/MyNewProjects/Temp/ARecyclerBin/azurekiln-carlearning-preservation-20261205/old-local-state/`; `inventory.json` records each file. This private local copy includes IDE settings, local.properties, machine-specific OHOS package/lock files and Trellis runtime. None is added to public Git. Generated binaries and build trees were not copied into the new checkout. User study storage is outside the repository through path_provider.

Obsolete coordination scripts/prompts/reports were moved, without deleting files, to `E:/MyNewProjects/Temp/ARecyclerBin/azurekiln-carlearning-migration-20261205/` after checking that no process depended on that directory. The active watchdog has its own separate directory.

Each application checkout has only its own primary worktree. No auxiliary application worktree remains. The related private-service worktree remains clean/detached at `23a725216ba3739e212019a7237368e130e7263e` in `E:/MyNewProjects/Temp/ARecyclerBin/qflistudio-release-carlearning-20261205`; it remains registered to the private repository and is preserved for user-managed recycling.

After final main acceptance and new-coordinator acknowledgment, the old application directory is no longer required for source or retained local settings. Close its old Herdr terminals before the user removes it. This migration does not delete that directory.

## Herdr handoff

New workspace `w8Y` uses the new checkout. Coordinator `w8Y:p1` (`car-main-new`) is gpt-6-astra with ultra reasoning. Workers `p2` CI, `p3` tracking, `p4` signing and `p5` review use newapi/gpt-6.1-sol with max thinking. Watchdog `p7` uses newapi/deepseek-v4.1-flash with max thinking. All five Pi model settings were verified from live sessions.

Hidden companion PID 164712 reads `E:/MyNewProjects/Temp/azurekiln-carlearning-watchdog-20261205/config.json`; `heartbeat.json` provides live evidence. The same process covers both workspaces' twelve panes, rotates Pi sessions at 95 user or assistant messages while retaining assignments, and recovers stopped transport/rate-limit failures. Normal idle completion is not a failure. Three failed Sol concurrency recoveries allow DeepSeek fallback; a new task restores Sol. Old workspace-only supervisor PID 164160 was identity-checked and stopped to prevent duplicate control.

The new coordinator acknowledged the source/CI/signing/task/team handoff through Herdr, independently confirmed its clean checkout, exact commit/tree and gpt-6-astra/ultra model, and remains read-only while the old coordinator commits this final documentation. It receives the final exact-main receipt and ownership release after final cloud acceptance. The bootstrap-guidelines and driving-study tasks remain open; their product acceptance is outside this migration.

## Central signing receipt and limits

Android-only registration was integrated through private-service PR #9; exact task revision `23a725216ba3739e212019a7237368e130e7263e`, Check run `47510627810` succeeded. Later central work is independently owned. Registry `profileSecret: null` skips OHOS production signing; applicationId stays `com.example.carlearning`.

At main `900ef9f4d182c3c0dc4afd4969df35b931b056cb`:

- `.github/release-artifacts.json` blob: `e2803016a22637d67d0e29869972f3e97cc96319`.
- `.github/workflows/app-installers.yml` blob: `c283e4aa35c8a74aa9eefaacd4a9fd3ea3ad3097`.
- Run `47519864363`, push/main/attempt 1, completed/success.
- Artifact `carlearning-android-debug-apk`, ID `15933355273`, digest `sha256:3c3a19b4b42c53ca347f42a9ebcb2359693486a6b776334b91b28895f360ede9`, size 24,101,045 bytes, expired false, expires 2026-12-19T12:36:55Z.

This exact receipt was sent through Herdr to central owner `w82:p1`, with notice that final documentation would advance main. No artifact was downloaded locally and no production signing was dispatched. The central snapshot contains no credentials; all five Android signing prerequisites remain absent. Actual APK identity and production fingerprint have not been verified. Policy/ownership matches qflistudio-next; cryptographic certificate equality is not established.

## Execution boundary

Application tests, analysis, dependency installation and all builds ran in GitHub Actions. One signing worker previously ran a local manifest positive/negative validator; this was stopped and recorded in journal session 1. No local Flutter/application build or test was executed. All subsequent inspections were source/text/hash/Git/API metadata reads and task-management operations.
