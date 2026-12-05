#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/cloud_guard.sh"
target="${1:?Expected target}"
destination="$PWD/build/ci-artifacts/$target"
mkdir -p "$destination"

case "$target" in
  android)
    flutter build apk --release --split-per-abi --no-pub
    cp build/app/outputs/flutter-apk/app-*-release.apk "$destination/"
    signing=debug-key
    ;;
  linux)
    flutter build linux --release --no-pub
    tar -czf "$destination/carlearning-linux-x64.tar.gz" -C build/linux/x64/release/bundle .
    signing=unsigned
    ;;
  windows)
    flutter build windows --release --no-pub
    python tool/ci/archive_directory.py build/windows/x64/runner/Release "$destination/carlearning-windows-x64.zip"
    signing=unsigned
    ;;
  macos)
    flutter build macos --release --no-pub
    app="$(find build/macos/Build/Products/Release -maxdepth 1 -type d -name '*.app' -print -quit)"
    test -n "$app"
    ditto -c -k --sequesterRsrc --keepParent "$app" "$destination/carlearning-macos-native.zip"
    signing=ad-hoc
    ;;
  ios)
    flutter build ios --release --no-codesign --no-pub
    mkdir -p "$RUNNER_TEMP/carlearning-ipa/Payload"
    cp -R build/ios/iphoneos/Runner.app "$RUNNER_TEMP/carlearning-ipa/Payload/"
    (cd "$RUNNER_TEMP/carlearning-ipa" && zip -qry "$destination/carlearning-ios-unsigned.ipa" Payload)
    signing=unsigned
    ;;
  web)
    flutter build web --release --no-pub
    python3 tool/ci/archive_directory.py build/web "$destination/carlearning-web-compile-only.zip"
    signing=not-applicable
    ;;
  ohos)
    flutter build hap --release --target-platform ohos-arm64 --no-codesign
    hap="$(python3 - <<'PY'
from pathlib import Path
paths = sorted({*Path('build/ohos').rglob('*-unsigned.hap'), *Path('ohos/entry/build').rglob('*-unsigned.hap')})
if paths:
    print(paths[0])
PY
    )"
    test -n "$hap"
    cp "$hap" "$destination/carlearning-ohos-arm64-unsigned.hap"
    signing=unsigned
    ;;
  *) echo "::error::Unknown target $target" >&2; exit 2 ;;
esac
python tool/ci/package_provenance.py "$target" "$signing" "$destination"
