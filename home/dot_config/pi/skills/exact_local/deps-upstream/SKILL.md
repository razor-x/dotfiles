---
name: deps-upstream
description: Use when a dependency appears to cause a bug or the user wants to reproduce, report, or fix it upstream.
license: MIT
metadata:
  source: https://github.com/zoonk/zoonk/blob/4b43213f807039459c96ade2619504347480fad5/.agents/skills/zoonk-upstream-issue/SKILL.md
---

# Investigate a dependency bug

Check the resolved version, the documented behavior for that version, and how the project calls the dependency.
Rule out unsupported usage and local configuration before attributing the bug to upstream.

Reproduce the failure outside the project in a temporary directory using the smallest relevant input and exact versions.
Use synthetic data and omit secrets, internal paths, and identifying information.
Record the command, expected result, actual output, and relevant environment details.
For intermittent failures, report how often the unmodified dependency failed.

Try the same case on the latest supported release in isolation.
Check release notes, open and closed issues, discussions, and pending fixes.
Use `repo-scout` to inspect upstream code when needed.
If a fix exists, link it and distinguish a released fix from a pending change.
If you can't reproduce the bug, say what remains unverified.

Read the project's contribution rules and reporting policy, including any restrictions on AI assistance.
For a matching issue, draft only the new evidence worth adding.
Otherwise, follow the issue template and lead with the observable failure and minimal reproduction.
For a requested patch, work in a separate writable checkout and verify a regression test fails before the fix and passes afterward.

Return the draft or patch for review.
Get explicit approval before posting, pushing, or publishing a reproduction.
Recheck for duplicates before posting and verify any published link.
