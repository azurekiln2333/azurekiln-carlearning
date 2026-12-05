# Design

The old checkout is the initial source of truth. Its six existing commits contain application sources but omit platform scaffolding and much of Trellis. An initial main establishes that existing history; a migration branch adds reviewed missing sources, tracking policy and cloud workflows through a PR. After cloud validation and merge, both old and new checkouts fast-forward to GitHub main.

## Change boundary
The gap is repository completeness and portable cloud delivery. Changes belong in Git tracking rules, portable agent/project policy, Trellis task records, CI workflows and CI helper scripts. Platform configuration changes are limited to those required for cloud builds and signing alignment. Existing UI, product behavior, defaults, feature entry points and question data stay unchanged. No local validation commands that generate application output are allowed.

Four Herdr Pi workers own independent scopes: cloud workflow implementation; tracking/agent integration audit; signing reference audit; independent completeness review. The coordinator owns Git mutations, task records, integration, source identity checks and handoff. A watchdog monitors rate limits and session turns without altering product files.

Formal production signing remains owned by the private qflistudio-release service; public CI must never contain private key material. Exact supported signing integration is established from that repository before claiming parity.

Old-only ignored source or user data must be preserved outside Git if sensitive. Disposable generated outputs are excluded from the new checkout and from public GitHub. The old directory is retained for the user's deletion decision.
