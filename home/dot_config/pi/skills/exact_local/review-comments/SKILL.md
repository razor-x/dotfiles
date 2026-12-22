---
name: review-comments
description: Address local review feedback in REVIEW comments or context sent from Neovim. Use when asked to address review comments or finish a local review.
---

# Review comments

Treat review comments as temporary reviewer feedback beside the relevant code or prose.
Each comment selects its own mode:

| Marker | Action |
| --- | --- |
| `REVIEW:` | Fix the issue and remove the comment when resolved. |
| `REVIEW?:` | Reply inline beneath the comment using `REPLY:` and the file's comment syntax. Leave both comments and keep the work unchanged. |
| `REVIEW!:` | Discuss this comment in the session and wait for the user's response before editing or moving to the next comment. |

Feedback sent from Neovim carries file and line context and belongs to the same review.
Follow the user's requested mode for that feedback; ask if it is unclear.
If the user is still reviewing or asks you to wait, acknowledge feedback without editing until they say to proceed.

1. Identify the review scope from the user's request and supplied context.
   Inspect the working-tree diff and search scoped files for `REVIEW` comments, including untracked files.
   Distinguish actual feedback from examples, strings, and documentation of the convention.
2. Read each comment with its surrounding code and consider any feedback sent separately from Neovim.
   Process comments in file and line order unless the user specifies an order.
   Treat feedback as an issue to resolve, not a requirement to implement a suggested fix literally.
   Preserve the user's other edits.
3. Follow each comment's mode.
   For fixes, run relevant checks before removing resolved comments and preserve any permanent comment text beside them.
   For inline replies, update an existing reply rather than adding duplicates; leave the review comment for the user to resolve.
   For discussions, handle one comment at a time and wait for agreement on the next action.
   Ask about unclear feedback or a missing mode marker and leave that comment intact.
4. Recheck the diff and remaining review comments within scope.
   Report what was fixed, replied to, or left for discussion, with file and line references and the checks run.
   Leave unresolved comments in place and keep commits and pushes explicit user actions.
