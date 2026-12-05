# Development and delivery

The canonical public repository is `azurekiln2333/azurekiln-carlearning`. The Windows working directory is `E:/MyNewProjects/AppProjects/azurekiln-carlearning`.

## Cloud-only validation

All SDK installation, dependency resolution, analysis, tests, builds and packaging run on GitHub-hosted Actions runners. Local work is limited to source editing and Git/text/metadata inspection. Do not enable automatic IDE dependency setup, tests or builds. Build artifacts stay on GitHub.

The `App installers` workflow validates the existing Flutter application and question corpus, and builds the seven existing platform scaffolds. It runs for pull requests, main pushes and manual dispatches. Package provenance describes the source revision, toolchains, signing state and checksums. The web archive is compilation evidence: the existing application persists through `dart:io` and `path_provider` and has no web storage implementation.

## Signing ownership

The signing policy matches `qflistudio-next`: public CI produces debug-signed Android APKs and unsigned OHOS/iOS packages; private signing remains in `azurekiln2333/qflistudio-release`. Existing application identifiers stay `com.example.carlearning`.

`.github/release-artifacts.json` is the Android acquisition contract. The private registry entry uses `profileSecret: null`, so it registers Android only. OHOS production signing requires a matching bundle-specific provisioning profile plus HAP/APP acquisition support; an unsigned HAP build does not establish production signing.

On 2026-12-05, GitHub's Actions-secret metadata reported zero configured secrets in the private signing service, qflistudio-next and this repository. Production certificate equality has not been established. Android production signing requires the centrally managed `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, and `RELEASE_GH_TOKEN`. Do not copy keys or passwords into this repository.

The private service requires a successful first-attempt non-PR source run at the exact main revision. A passing PR or rerun does not substitute for that source artifact run. Production signing is a separate manually dispatched operation after credentials are provisioned.

## Source and Trellis portability

Track Trellis 0.6.17, `.trellis/.developer`, specs, tasks, journals, scripts and portable Claude/Codex/Pi integration. Ignore runtime sessions, local authentication, SDK paths, dependency directories and generated artifacts. OHOS runner configuration is generated in Actions; old machine-specific `ohos/package.json` and `local.properties` are excluded.

Migration evidence and the handoff belong in `.trellis/tasks/12-05-github-appprojects-migration/`. Preserve the unfinished driving-study task until its product acceptance requirements are independently verified. The migration must not mark unfinished product work complete.
