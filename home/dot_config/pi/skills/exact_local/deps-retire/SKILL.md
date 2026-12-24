---
name: deps-retire
description: Use when the user asks whether a dependency is still needed or wants to remove it and clean up its remaining references.
license: MIT
metadata:
  source: https://github.com/SocketDev/sauce/blob/da849f50160484348230af60cd78579e6d278603/skills/socket-dep-cleanup/SKILL.md
---

# Retire a dependency

Identify the package, the workspaces that declare it, and the package manager that owns the lockfile.
Inspect the dependency graph to distinguish direct, peer, and transitive requirements.

Search for the package's actual import names, aliases, subpaths, binaries, and plugin names.
Check dynamic loading, type declarations, build configuration, scripts, tests, CI, deployment files, and documentation.
If the user only asked whether the dependency is needed, report the evidence and stop.

For removal, establish which behavior must remain.
If an active use would break and the intended replacement is unclear, explain the consequence and ask before removing it.
Run the relevant checks first to identify existing failures.

Update callers and remove only configuration, wrappers, and companion packages that no longer serve a purpose.
Use the project's package manager in the owning workspace and review the manifest and lockfile changes for unrelated churn.
Keep entries still required by other dependencies.

Repeat the usage search and check why any remaining references exist.
Verify with a clean install in an isolated environment when possible so stale packages can't hide missing dependencies.
Run the affected build, tests, and any scripts that used the package.
Report what was removed, what still depends on it, and any checks you couldn't run.
