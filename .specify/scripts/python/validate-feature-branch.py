"""Validate a Spec Kit feature branch and locate its spec directories."""

import os
from pathlib import Path
import re
import subprocess
import sys


PROJECT_ROOT = Path(__file__).resolve().parents[3]
TIMESTAMP_PREFIX = re.compile(r"^([0-9]{8}-[0-9]{6})-")
SEQUENTIAL_PREFIX = re.compile(r"^([0-9]{3,})-")


def current_branch():
    try:
        result = subprocess.run(
            ["git", "branch", "--show-current"],
            cwd=PROJECT_ROOT,
            env={**os.environ, "LC_ALL": "C"},
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )
    except FileNotFoundError:
        return os.environ.get("SPECIFY_FEATURE") or None

    if result.returncode == 0:
        return result.stdout.strip()
    if "not a git repository" in result.stderr:
        return os.environ.get("SPECIFY_FEATURE") or None
    detail = result.stderr.strip() or f"Git exited with {result.returncode}"
    raise RuntimeError(detail)


def main():
    branch = current_branch()
    if branch is None:
        print(
            "[specify] Warning: no Git repository or SPECIFY_FEATURE; "
            "skipped branch validation"
        )
        return 0
    if not branch:
        print("Not on a feature branch: HEAD is detached.")
        return 1

    match = TIMESTAMP_PREFIX.match(branch) or SEQUENTIAL_PREFIX.match(branch)
    if not match:
        print(f"Not on a feature branch. Current branch: {branch}")
        print(
            "Feature branches should be named like 001-feature-name "
            "or 20260319-143022-feature-name."
        )
        return 1

    prefix = match[1]
    specs = PROJECT_ROOT / "specs"
    print(f"On feature branch: {branch}")
    try:
        paths = sorted(
            entry.name
            for entry in specs.iterdir()
            if entry.name.startswith(f"{prefix}-") and entry.is_dir()
        )
    except FileNotFoundError:
        paths = []
    for path in paths:
        print(f"Spec directory found: specs/{path}")
    if not paths:
        print(f"Warning: no spec directory found for prefix {prefix}")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, RuntimeError) as error:
        print(f"Branch validation failed: {error}", file=sys.stderr)
        sys.exit(2)
