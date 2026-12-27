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
Stop there.

Only when you've confirmed nothing remains, check whether closing the session would interrupt a task or lose unsaved work.
If not, say nothing remains and it's safe to close the session.
Otherwise, explain what to check or save first.
