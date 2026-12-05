# Execution

1. Read global/QFLI/project rules; audit Git remotes, files, ignore rules, authors and worktrees.
2. Create this task and dispatch the four existing Pi workers plus a watchdog through Herdr.
3. Create public GitHub repository, establish main from preserved history, then work on a migration branch.
4. Commit complete reviewed platform scaffolding and portable Trellis integrations; exclude secrets, caches and build artifacts.
5. Add cloud CI/CD and signing policy aligned with qflistudio-next. Open a PR. Inspect Actions logs remotely and fix failures until required jobs pass.
6. Merge, remove merged branches, and verify final main workflows.
7. Pull old checkout to main; clone/pull GitHub main into the requested new directory. Compare commits, trees and worktree files. Inventory ignored old-only data and remaining worktrees.
8. Create the new Herdr team, deliver a concrete handoff, obtain acknowledgment, and record completion evidence.

## Validation
Read-only Git/text/hash inspections are permitted locally. Flutter/Dart/Gradle/Hvigor tests, analyzers, installation and builds are executed only by GitHub Actions. All artifacts stay on GitHub. Before each commit inspect status and stage only the intended files. Use Conventional Commits without AI trailers. Push each completed change. Do not remove the old checkout.
