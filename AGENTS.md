<!-- TRELLIS:START -->
# Trellis Instructions

These instructions are for AI assistants working in this project.

This project is managed by Trellis. The working knowledge you need lives under `.trellis/`:

- `.trellis/workflow.md` — development phases, when to create tasks, skill routing
- `.trellis/spec/` — package- and layer-scoped coding guidelines (read before writing code in a given layer)
- `.trellis/workspace/` — per-developer journals and session traces
- `.trellis/tasks/` — active and archived tasks (PRDs, research, jsonl context)

If a Trellis command is available on your platform (e.g. `/trellis:finish-work`, `/trellis:continue`), prefer it over manual steps. Not every platform exposes every command.

If you're using Codex or another agent-capable tool, additional project-scoped helpers may live in:
- `.agents/skills/` — reusable Trellis skills
- `.codex/agents/` — optional custom subagents

Managed by Trellis. Edits outside this block are preserved; edits inside may be overwritten by a future `trellis update`.

<!-- TRELLIS:END -->

# Repository and cloud execution policy

- Canonical repository: `https://github.com/azurekiln2333/azurekiln-carlearning.git` (public).
- Canonical checkout: `E:/MyNewProjects/AppProjects/azurekiln-carlearning`.
- Follow `C:/Users/lichengyu/.codex/AGENTS.md` when available. The portable rules below apply on every machine and override older task examples that run validation locally.
- Run all tests, analyzers, dependency installation, SDK setup, builds and packaging only on GitHub-hosted Actions runners. Do not run Flutter, Dart, Gradle, CMake, Ninja, Xcode or Hvigor validation/build commands locally. Do not create local build environments or download artifacts into this checkout. Disable IDE automatic dependency setup/build/test.
- Local work is source editing, text/metadata/hash inspection, Git operations and Herdr coordination. Read cloud job results with `gh`; fix failures before claiming completion.
- Preserve existing UI, features, defaults and behavior. Change only the user's requested scope. Coordinate shared-file changes and preserve other agents' work.
- Keep all durable Trellis 0.6.17 specs, tasks, journals, scripts, `.developer`, and Claude/Codex/Pi integrations tracked. Ignore runtime/session state, raw conversations, caches, machine paths, secrets and generated artifacts. Do not overwrite the tracked developer identity merely to initialize a new session.
- Production signing follows qflistudio-next: private keys stay in the private `qflistudio-release` repository's protected signing service. Public CI creates unsigned or debug-signed packages and records their exact signing state. Never place signing keys/passwords/tokens in this public repository.
- Before each commit inspect `git status`; stage only the completed change. Use Conventional Commits with an English imperative subject of at most 72 characters. Do not add AI attribution, `Co-Authored-By`, or `Generated with` trailers. Push each completed change.
- Code and workflow changes require a branch and PR. All PR CI must succeed before merging. Documentation/Trellis-only changes may go directly to main. Build/test workflows include `pull_request` triggers. Leave only main after integration; archive obsolete unmerged branches with a pushed `archive/<branch>` tag before deleting them.
- Temporary files, clones and worktrees belong only under `E:/MyNewProjects/Temp/<repo>-<purpose>-<YYYYMMDD>`. After validation/integration move them into `E:/MyNewProjects/Temp/ARecyclerBin/`; use `git worktree move` for worktrees. Do not delete files yourself or remove the old workspace without the user's decision.
- Herdr coordinator: `gpt-6-astra`, reasoning `ultra`. Four Pi workers: `newapi/gpt-6.1-sol`, thinking `max`. Watchdog: `newapi/deepseek-v4.1-flash`. Use PowerShell for `/new`, `/model` and `/thinking` commands (or set `MSYS_NO_PATHCONV=1` in Git Bash).
- Watchdog monitors only its assigned workspace. On confirmed stopped rate-limit/connection failures, send the coordinator `continue`. Reset Pi sessions before the 100-turn limit, preserve the full assignment, and reassign after `/new`. After three failed concurrency retries use DeepSeek for that worker, restoring Sol for the next task. Never interpret normal idle completion as failure.
- Report conclusions first, then exact file/line, commit SHA or Actions run ID evidence. At completion verify clean worktrees, no open PRs, only main branches and successful workflows for final main.
