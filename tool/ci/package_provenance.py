"""Write immutable source/toolchain facts beside cloud artifacts."""
import hashlib
import json
import os
import pathlib
import platform
import sys

if os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
    raise SystemExit("Provenance is created only on GitHub-hosted runners")
target, signing, output = sys.argv[1:]
destination = pathlib.Path(output)
packages = sorted(path for path in destination.iterdir() if path.is_file())
if not packages:
    raise SystemExit("No package was staged")
checksums = {path.name: hashlib.sha256(path.read_bytes()).hexdigest() for path in packages}
facts = {
    "repository": os.environ["GITHUB_REPOSITORY"],
    "source_commit": os.environ["GITHUB_SHA"],
    "source_ref": os.environ["GITHUB_REF"],
    "run_id": os.environ["GITHUB_RUN_ID"],
    "run_attempt": os.environ["GITHUB_RUN_ATTEMPT"],
    "target": target,
    "runner_architecture": platform.machine(),
    "flutter_version": os.environ["CI_FLUTTER_VERSION"],
    "flutter_commit": os.environ["CI_FLUTTER_COMMIT"],
    "signing": signing,
    "resolved_lock_sha256": hashlib.sha256(pathlib.Path("pubspec.lock").read_bytes()).hexdigest(),
    "packages": checksums,
}
if target == "ohos":
    facts["ohos_tools_version"] = os.environ["OHOS_TOOLS_VERSION"]
    facts["ohos_tools_source"] = "ErBWs/ohos-sdk third-party redistribution"
if target == "web":
    facts["coverage"] = "Compilation only; existing dart:io persistence has no web implementation"
(destination / "BUILD_INFO.json").write_text(json.dumps(facts, indent=2) + "\n", encoding="utf-8")
(destination / "SHA256SUMS.txt").write_text("".join(f"{digest}  {name}\n" for name, digest in checksums.items()), encoding="utf-8")
