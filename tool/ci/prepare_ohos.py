"""Generate machine-dependent OHOS configuration on a hosted runner only."""
import json
import os
import pathlib
import re

if os.environ.get("GITHUB_ACTIONS") != "true" or os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
    raise SystemExit("OHOS preparation requires a GitHub-hosted runner")
root = pathlib.Path("ohos")
profile_path = root / "build-profile.json5"
# The tracked profile uses JSON with trailing commas; keep all SDK/identity fields.
profile = json.loads(re.sub(r",\s*([}\]])", r"\1", profile_path.read_text(encoding="utf-8-sig")))
profile["app"].pop("signingConfigs", None)
for product in profile["app"]["products"]:
    product.pop("signingConfig", None)
profile_path.write_text(json.dumps(profile, indent=2) + "\n", encoding="utf-8")
plugin = pathlib.Path(os.environ["FLUTTER_ROOT"]) / "packages/flutter_tools/hvigor"
(root / "package.json").write_text(json.dumps({"dependencies": {"flutter-hvigor-plugin": "file:" + str(plugin)}}, indent=2) + "\n", encoding="utf-8")
rawfile = root / "entry/src/main/resources/rawfile"
rawfile.mkdir(parents=True, exist_ok=True)
(rawfile / "buildinfo.json5").write_text(json.dumps({"string": [{"name": "enable_impeller", "value": "true"}]}), encoding="utf-8")
print("Generated unsigned OHOS configuration; tracked SDK minimum and app identity preserved")
