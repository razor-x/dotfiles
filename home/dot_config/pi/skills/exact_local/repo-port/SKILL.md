---
name: repo-port
description: Use when the user asks to port a feature or fix from another repository, branch, or commit, or to backport a change to an older release.
license: MIT
metadata:
  source: https://github.com/namedtoaster/The-Last-Mile/blob/f1621e7851bad3b926b2187da70e0b6b3c81186a/plugin/skills/port-feature/SKILL.md
---

# Port a feature or fix

Identify the source revision, the target, and the behavior the user wants to bring over.
If the source or target is ambiguous, ask before choosing one.
For a backport, confirm the target release branch and check which prerequisites from the newer version it lacks.
Preserve the older release's compatibility guarantees and verify the change against its supported versions.
Keep the source read-only.
Inspect another branch with `git show` and `git diff` without switching the target checkout.
Use `repo-scout` for another GitHub repository.

Trace the behavior from its entry point through the code and tests that explain it.
For a fix, identify the failing case and check whether the target has the same cause.
If the target already handles it, show the evidence and stop.
Check the source license and attribution requirements before reusing code or assets.

Map the behavior onto the target's existing interfaces, dependencies, and conventions.
Check version compatibility and identify any required configuration or data migration.
Leave behind unrelated changes, source-specific workarounds, credentials, and private data.
For a larger port, agree on the scope and any behavior differences before editing.

Adapt the implementation and relevant tests in the target.
For a fix, demonstrate the failure before the change and rerun the same case afterward.
Exercise the main path and run the target's checks.
Report what works, any intentional differences, and what still needs verification or setup.
