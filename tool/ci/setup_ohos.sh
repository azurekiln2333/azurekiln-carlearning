#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/cloud_guard.sh"
test "$OHOS_TOOLS_VERSION" = 26.0.0.821
root="$RUNNER_TEMP/carlearning-ohos-sdk"
mkdir -p "$root"
cd "$root"
gh release download "$OHOS_TOOLS_VERSION" --repo ErBWs/ohos-sdk \
  --pattern 'ohos-sdk-linux-amd64.tar.gz.*'
cat > parts.sha256 <<'SUMS'
4321eb328558169e9531594139910a42b1c88057fb09f852be85ff2487e6adbc  ohos-sdk-linux-amd64.tar.gz.aa
26e9ae251e761fbc9ec4e7ad780b5b291130e7824af2324167530941e11ad592  ohos-sdk-linux-amd64.tar.gz.ab
5fe2778499e5b6d34c18d19e33c7a9752cc7644ba02de92c2ec2b81ddd95f818  ohos-sdk-linux-amd64.tar.gz.sha256
SUMS
sha256sum --check parts.sha256
cat ohos-sdk-linux-amd64.tar.gz.aa ohos-sdk-linux-amd64.tar.gz.ab > ohos-sdk-linux-amd64.tar.gz
sha256sum --check ohos-sdk-linux-amd64.tar.gz.sha256
tar -xzf ohos-sdk-linux-amd64.tar.gz
sdk="$root/command-line-tools/sdk"
test "$(jq -r '.data.apiVersion' "$sdk/default/sdk-pkg.json")" = 26
{
  echo "HOS_SDK_HOME=$sdk"
  echo "DEVECO_SDK_HOME=$sdk"
  echo "OHOS_NDK_HOME=$sdk/default/openharmony"
} >> "$GITHUB_ENV"
echo "$root/command-line-tools/bin" >> "$GITHUB_PATH"
echo "$root/command-line-tools/tool/node/bin" >> "$GITHUB_PATH"
