---
name: whats-next
description: Say whether it's safe to close this session and list any unfinished work.
disable-model-invocation: true
---

Review the current conversation for missed requests, deferred decisions, unfinished work, and missing verification.
Use the user's latest decisions to rule out anything superseded or declined.

Check the working tree, staged changes, and recent commits against those requests.
Use `gh` to check the current branch's PR and any PRs discussed, including relevant reviews and checks.
Treat unrelated changes as out of scope.
If you can't verify something, distinguish that gap from work you know is unfinished.

Start by saying whether the requested work is complete and whether it's safe to close this session.
Check for running tasks that would stop or unsaved work that would be lost on exit.
If closing would interrupt work or you can't tell, explain why and what to check or save first.
Work that can resume later doesn't require keeping this session open.

After the status, include a brief recap if the session was long or complicated.
Explain the goal, what changed, and any decision or discovery that explains where things stand.
Skip the play-by-play.

If anything remains, list concrete next steps in priority order, one numbered line each, with blockers first.
Use read-only inspection only and stop before starting any step.
