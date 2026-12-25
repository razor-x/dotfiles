---
name: resolve-merge-conflicts
description: Resolve conflicts in the current Git merge or rebase and finish it.
disable-model-invocation: true
---

# Resolve merge conflicts

Check `git status` for a merge or rebase in progress.
If neither is in progress, report what you found and stop.

For each conflict, compare both changes with their common base.
Read the commits and tests to understand what each side intended.
Preserve both changes where compatible.
If the intent is unclear or the changes require a decision, ask before choosing.

Stage only the resolutions.
Review the staged diff for leftover conflict markers and unrelated work.
Run the relevant project checks before continuing the merge or rebase.
If the rebase stops at another conflict, repeat the process.
Stop if continuing would include unrelated work or a check fails.

Report the final Git status, any trade-offs, and the checks you ran.
Leave pushing to the user.
