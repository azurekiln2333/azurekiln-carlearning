"""Archive a cloud-built directory, preserving its relative paths."""
import os
import pathlib
import sys
import zipfile

if os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
    raise SystemExit("Archives are created only on GitHub-hosted runners")
source, destination = map(pathlib.Path, sys.argv[1:])
with zipfile.ZipFile(destination, "w", zipfile.ZIP_DEFLATED) as archive:
    for path in sorted(source.rglob("*")):
        if path.is_file():
            archive.write(path, path.relative_to(source))
