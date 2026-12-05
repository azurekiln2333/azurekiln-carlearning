#!/usr/bin/env bash
# Install only the exact framework revision declared by the workflow.
# Usage: bash tool/ci/setup_flutter.sh upstream|ohos
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/cloud_guard.sh"

mode="${1:?Expected upstream or ohos}"
case "$mode" in
  upstream)
    repository=https://github.com/flutter/flutter.git
    version="${FLUTTER_VERSION:?}"
    commit="${FLUTTER_COMMIT:?}"
    ;;
  ohos)
    repository=https://gitcode.com/openharmony-tpc/flutter_flutter.git
    version="${OHOS_FLUTTER_VERSION:?}"
    commit="${OHOS_FLUTTER_COMMIT:?}"
    ;;
  *) echo "::error::Unknown Flutter mode: $mode" >&2; exit 2 ;;
esac
[[ "$commit" =~ ^[0-9a-f]{40}$ ]]
root="$RUNNER_TEMP/carlearning-flutter-$mode"
if command -v cygpath >/dev/null 2>&1; then
  root="$(cygpath -u "$root")"
fi
# No shared writable SDK or build cache crosses a PR trust boundary.
if [ ! -d "$root/.git" ]; then
  git clone --depth 1 --branch "$version" "$repository" "$root"
fi
actual="$(git -C "$root" rev-parse HEAD)"
if [ "$actual" != "$commit" ]; then
  echo "::error::Flutter $version resolved to $actual, expected $commit" >&2
  exit 1
fi
export PATH="$root/bin:$PATH"
# Native Dart and Flutter on Windows need a native path, not /d/a/....
if command -v cygpath >/dev/null 2>&1; then
  native_root="$(cygpath -m "$root")"
  pub_cache="$(cygpath -m "$RUNNER_TEMP/carlearning-pub-$mode")"
else
  native_root="$root"
  pub_cache="$RUNNER_TEMP/carlearning-pub-$mode"
fi
export PUB_CACHE="$pub_cache"
{
  echo "FLUTTER_ROOT=$native_root"
  echo "CI_FLUTTER_VERSION=$version"
  echo "CI_FLUTTER_COMMIT=$commit"
  echo "CI_FLUTTER_MODE=$mode"
  echo "PUB_CACHE=$pub_cache"
} >> "$GITHUB_ENV"
echo "$native_root/bin" >> "$GITHUB_PATH"
flutter --version
flutter config --no-analytics
if [ "$mode" = ohos ]; then
  if [ "${CI_OHOS_BUILD:-false}" = true ]; then
    flutter config --enable-ohos
  else
    # Analyzer and widget tests need the fork, not the multi-gigabyte SDK.
    flutter config --no-enable-ohos
  fi
fi
case "${CI_TARGET:-}" in
  windows|linux|macos) flutter config --enable-"$CI_TARGET"-desktop ;;
  web) flutter config --enable-web ;;
esac
flutter pub get 2>&1 | tee "$RUNNER_TEMP/pub-get-$mode.log"
# SDK-pinned test packages differ between official Flutter and the OHOS fork.
# Retain the resolved lock and its digest with each job rather than editing source.
if ! git diff --quiet -- pubspec.lock; then
  echo '::notice::This SDK resolved a different lockfile; the runner lock is retained in diagnostics.'
  git --no-pager diff --stat -- pubspec.lock
fi
