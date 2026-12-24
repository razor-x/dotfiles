---
name: deps-upgrade
description: Use when the user asks to upgrade a dependency, assess compatibility with a new release, or migrate existing usage to a newer version.
---

# Upgrade a dependency

Find the version the project actually resolves and where it controls that version.
If the user didn't specify a target,
use the latest stable release allowed by the project's upgrade policy.

Read upstream release notes and migration guides for all releases after the
current version through the target.
Check runtime and peer requirements against the project's supported environments.
Trace changed APIs, defaults, and options to their uses in code, scripts, and CI.
For an assessment only, report required changes and compatibility risks and stop.

Run the affected checks before upgrading to identify existing failures.
Use the project's upgrade command or package manager.
Check the manifest and lockfile diffs for unrelated updates.
Adapt affected callers, configuration, tests, and documentation.
Where defaults changed, preserve behavior unless the user asked otherwise.

Confirm the project resolves the target version and rerun the checks.
Exercise changed behavior directly if the suite doesn't cover it.
Report the old and new versions and link the relevant release notes.
Summarize what changed and what remains unverified.
