#!/usr/bin/env bash
# Source this guard before any dependency resolution, SDK setup or packaging.
set -euo pipefail

if [ "${GITHUB_ACTIONS:-}" != true ] || [ "${CI:-}" != true ] || \
   [ "${RUNNER_ENVIRONMENT:-}" != github-hosted ] || \
   [ -z "${GITHUB_RUN_ID:-}" ] || [ -z "${GITHUB_SHA:-}" ] || \
   [ -z "${GITHUB_WORKSPACE:-}" ] || [ -z "${RUNNER_TEMP:-}" ]; then
  echo '::error::This script requires a GitHub-hosted Actions runner.' >&2
  exit 1
fi
