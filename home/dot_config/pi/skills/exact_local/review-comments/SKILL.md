---
name: review-comments
description: Address local review feedback in REVIEW: comments or context sent from Neovim. Use when asked to address review comments or finish a local review.
---

# Review comments

Treat `REVIEW:` comments as temporary reviewer feedback beside the relevant code or prose.
Feedback sent from Neovim carries file and line context and belongs to the same review.

If the user is still reviewing or asks you to wait, acknowledge feedback without editing until they say to proceed.

1. Identify the review scope from the user's request and supplied context.
   Inspect the working-tree diff and search scoped files for `REVIEW:` comments, including untracked files.
   Distinguish actual feedback from examples, strings, and documentation of the convention.
2. Read each comment with its surrounding code and consider any feedback sent separately from Neovim.
   Treat feedback as an issue to resolve, not a requirement to implement a suggested fix literally.
   Preserve the user's other edits.
   Ask about unclear or conflicting feedback and leave the corresponding comment intact.
3. Address actionable feedback and run the relevant checks.
   Remove each resolved review comment, including its delimiters when the whole comment was temporary.
   Preserve any permanent comment text beside it.
4. Recheck the diff and remaining `REVIEW:` comments within scope.
   Report what was addressed, what checks ran, and any unresolved feedback with file and line references.
   Leave unresolved comments in place and keep commits and pushes explicit user actions.
