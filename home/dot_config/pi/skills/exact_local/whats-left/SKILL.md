---
name: whats-left
description: List what remains unfinished in the agreed scope.
disable-model-invocation: true
---

Use the scope the user names, or infer it from the current conversation.
When working one item at a time, check the entire agreed list unless the user explicitly narrows the scope.
If you can't recover the list or your place in it, ask for the missing context before declaring the work complete.

Compare the relevant plan, checklist, or requests with the user's latest decisions and the work already done.
Use read-only inspection to check relevant working tree changes, staged changes, and recent commits.
Use `gh` to check relevant PRs, reviews, and checks.
Distinguish what you couldn't verify from work you know is unfinished.
Include open decisions, blocked items, and unfinished verification that belong to the agreed scope.
Omit completed, dropped, and superseded items.

If anything remains or completion is uncertain, give the count if known and list the outstanding items.
Preserve the original order and numbering, one line per item.
Otherwise, say nothing remains in the requested scope.

Assess whether it's safe to close the whole session, even if the user asked about a narrower scope.
Verify that closing won't interrupt a running task or lose unsaved work.
Verify that this session finished its work or that someone intentionally documented the remaining work for handoff outside this conversation.
For a handoff, check that the record covers progress, decisions, corrections, open questions, and what each dependent session is waiting for.

If both checks pass, say it's safe to close and point to any handoff.
Otherwise, say it's not safe to close and list what to finish, save, verify, or record first.
