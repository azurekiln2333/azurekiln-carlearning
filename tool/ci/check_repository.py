"""Cloud gate for portable source tracking and the private signing contract."""
import json
import os
import pathlib
import re
import subprocess

if os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
    raise SystemExit("Repository checks run only on GitHub-hosted runners")
tracked = subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")
for name in tracked:
    if re.search(r"(^|/)(build|node_modules|oh_modules|\.dart_tool|\.runtime|__pycache__)/", name):
        raise SystemExit("Generated directory tracked: " + name)
    if re.search(r"\.(apk|aab|hap|har|ipa|p12|pfx|jks|keystore|pyc|log)$", name):
        raise SystemExit("Generated artifact or signing material tracked: " + name)
required = [".trellis/.developer", ".trellis/.version", ".claude/settings.json", ".github/workflows/app-installers.yml"]
for name in required:
    if name not in tracked:
        raise SystemExit("Required project metadata not tracked: " + name)
for directory in (".codex/", ".pi/"):
    if not any(name.startswith(directory) for name in tracked):
        raise SystemExit("Missing portable agent integration: " + directory)
if pathlib.Path(".trellis/.version").read_text().strip() != "0.6.17":
    raise SystemExit("Expected Trellis 0.6.17")
manifest = json.loads(pathlib.Path(".github/release-artifacts.json").read_text())
expected = {"workflow": "app-installers.yml", "artifact": "carlearning-android-debug-apk", "files": ["*.apk"], "applicationId": "com.example.carlearning"}
if manifest.get("schema") != 1 or manifest.get("branch") != "main" or manifest.get("android") != expected:
    raise SystemExit("Private signing acquisition contract differs from emitted Android artifact")
print("PASS portable tracked source, Trellis integrations and signing artifact contract")
