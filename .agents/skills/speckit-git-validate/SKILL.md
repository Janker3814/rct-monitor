---
name: speckit-git-validate
description: Check a Spec Kit feature branch name and locate the matching spec directory.
metadata:
  author: spec-kit-core
  source: extension:git
---

# Validate Feature Branch

From the project checkout root, run the validator with Python 3.

```text
python3 .specify/scripts/python/validate-feature-branch.py
```

On Windows, use `py -3 .specify/scripts/python/validate-feature-branch.py` if Python is available through the Windows launcher. From a subdirectory, use the path to the script in the intended checkout. The script resolves the project root relative to its own location.

Report the script's result. Exit code 0 covers a valid branch or a skipped check when Git and `SPECIFY_FEATURE` provide no branch name. A valid name with no matching spec folder produces a warning. Exit code 1 means the name is invalid or HEAD is detached. Exit code 2 means validation could not finish because Git or the filesystem returned an unexpected error.
