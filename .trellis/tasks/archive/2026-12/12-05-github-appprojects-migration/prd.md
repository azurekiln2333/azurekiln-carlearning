# GitHub and AppProjects Migration

## Goal
Preserve the complete application and durable Trellis history in the public repository `azurekiln2333/azurekiln-carlearning`, then migrate the working checkout to `E:/MyNewProjects/AppProjects/azurekiln-carlearning`.

## Requirements
- Preserve existing application behavior and every source platform.
- Track Trellis 0.6.17, `.developer`, tasks, specs, journals, Claude configuration, Codex integration and Pi integration; exclude runtime state and secrets.
- Use the same cloud-only execution and signing ownership rules as qflistudio-next. All tests, analysis, dependency installation, builds and packaging run only on GitHub-hosted Actions runners.
- Commit no build outputs, credentials, AI attribution or raw session logs.
- Publish code/workflow changes through a branch and passing PR; leave only main after integration.
- Push the verified old checkout before cloning/pulling the new checkout from GitHub.
- Compare old/new/GitHub source identity and inventory remaining worktrees before assessing whether the old directory can be removed.
- Hand off via Herdr to one Codex (gpt-6-astra, ultra), four Pi workers (newapi/gpt-6.1-sol, max), and one Pi watchdog (newapi/deepseek-v4.1-flash).

## Acceptance
- [x] Public GitHub repository contains all intended source and portable project metadata.
- [x] PR and merged main workflows pass; immutable SHAs and run IDs are recorded in receipt.md. Final documentation descendants require their own exact-main run before the coordinator releases ownership.
- [x] Both checkouts are clean and match GitHub main's commit and tree at the accepted application revision; final documentation is fast-forwarded to both.
- [x] Trellis/Claude/Codex/Pi tracking and commit attribution are audited.
- [x] Old-only ignored data and worktrees are inventoried and preservation status recorded.
- [x] New Herdr workspace has the requested team and an acknowledged handoff.
