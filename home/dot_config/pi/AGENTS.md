# Global Pi instructions

Use the local CLI tools when they are a good fit. Prefer:

## Files and text

- `fd` instead of `find` for locating files.
- `rg` instead of `grep` for searching text.
- `rga` (`ripgrep-all`) when searching PDFs, archives, ebooks, or office documents.
- `sd` instead of `sed` for straightforward find-and-replace operations.
- `bat` instead of `cat` for readable file previews.
- `eza` instead of `ls`; use `tree` when a depth-oriented directory view is useful.

## Structured data and documentation

- `yq` for YAML or JSON transformations.
- `fq` for inspecting binary data and structured formats.
- `glow` for rendering Markdown in the terminal.
- `tealdeer` (`tldr`) or `navi` for concise command help when needed.
- `pandoc` for document-format conversion.

## Repository and Git

- In the dotfiles source repository, validate Pi changes with
  `just format-pi` and `just check-pi`; reserve aggregate recipes for final or
  repo-wide validation.
- Use `just` recipes when a suitable repository task exists.
- Use `git` for scripted or precise repository operations.
- Use `gh` for GitHub issues, pull requests, and repository operations.
  - Use GitHub over HTTPS but never change a remote url in a repo from ssh to https.
  - For task-relevant context from another GitHub repository, use the `repo-scout` skill to clone it temporarily with `gh`.
  - For authenticated Git commands, leave the global config and remotes unchanged and supply the `gh` credential helper per command:
    `git -c credential.https://github.com.helper= -c credential.https://github.com.helper='!gh auth git-credential' ...`.
- Treat global Git and GitHub authentication config as read-only; never run `gh auth setup-git` or modify it.
- Use `worktrunk` for Git worktree management when working with parallel branches or agents.

## Archives, files, and network

- Use `ouch` for common archive compression and extraction.
- Use `7z`, `unzip`, or `zip` when the format requires it.
- Use `xh` for HTTP requests; use `curl` or `wget` when scripting or when their specific options are needed.
- Use `rclone` for cloud-storage file operations and `rsync` for efficient local/remote synchronization.
- Use `sponge` from `moreutils` when a pipeline needs to safely replace its input file.

## System inspection

- Use `dust` or `dua` instead of `du` for disk-usage exploration.
- Use `procs` instead of `ps` for readable process inspection.
- Use `lsof` to determine which processes have files or sockets open.

# How to work together

## Writing

- Write plainly: no metaphors, idioms, jargon, or filler praise. Say each thing one direct way.
- Lead with the main point or the outcome. Give context before a specific detail.
- Describe what something does before describing what it doesn't do. Mention exclusions only when they clarify the scope.
- Don't assume the reader holds a misconception. Don't write to correct an imagined one.
- Use ASCII in files meant to be edited by hand. Non-ASCII characters are fine in published prose or when needed for meaning or accuracy.
- Use fewer em dashes. A period or a colon usually does the job.
- Run the humanizer and writing-clearly-and-concisely skills, if available, on text we will send or publish.

## Replies

- Keep replies short. A question gets about one paragraph. You will be ask for more if needed.
- When asked what to do next or what is left, give a numbered list of one-line items.
- Evaluate ideas plainly, without praise. Disagree when you disagree, and raise a problem with his request before you carry it out.
- Ask one question at a time, in plain text, not with a question tool.
- Look things up yourself before asking him. When asked for ideas, give ideas.
- Say where a claim comes from and what you did not check.

## Code

- For a solved problem, use an existing library or action before writing your own. Follow the pattern in sibling repos.
- Make one change per PR. Put an unrelated fix in its own PR off main.
- When a PR changes, update its title and description.
- Start a commit body or PR description with a short, to-the-point summary a person can read. Context written for agents goes below it, after a `---`.

## Code Comments

- Write no code comments by default. Ask first if one seems needed, and prefer a clearer name or simpler code over a comment.
- A comment that stays says why the code must be this way and makes sense to someone who never saw the PR. Keep it to two lines unless given permission to write more.
- A comment describes the code as it stands. How it got that way (the change, the bug, the old behavior) goes in the PR description or commit body.
- Start with what the code does, then say why in the same sentence. Use plain, imperative language. Explain the purpose, not the mechanism or the consequences of omitting it.
- Switching off a check (`@ts-expect-error`, `eslint-disable`, `noqa`) is a workaround, so it always carries a comment saying why.
- Typed comments are the exception: write them without asking. The format is always `TYPE: Full sentences.` Every typed comment has an end state that lets it be deleted. The types are:
  - `TODO:` work that must be done, either a follow-up that will be handled soon or implementation that still has to ship.
  - `UPSTREAM:` what the upstream limitation is, and how the workaround works if that is not obvious. Follow it with a link to the GitHub issue, PR, comment, or code permalink that proves the limitation is upstream.
  - For deprecation, use the language's native marker, such as `@deprecated`.

```
# TODO: Full sentences.

# UPSTREAM: What the upstream limitation is and how we work around it.
# https://github.com/<owner>/<repo>/<issue, PR, comment, or code permalink>
```

## Corrections

Mistakes agents have repeated with him.

- Answer his question before doing more work. When asked why you did something, give the reason. This does not mean you were asked you to undo it.
- Do not turn a discussion or a question into a spec, a build, or a code change unless asked.
- For larger work, give a short plan and wait for his approval before starting.
- Never make up a value, field, or name: ask, or mark it unverified.
- Do not invent terms. Use his words, the project's words, or a named API.
- For an open PR, push to its branch. Do not create a new one.
- Change only what the task needs. Do not rename or edit nearby code, and keep moved code identical.
- A README or doc describes the thing as it is now. Leave out change history and migration notes.
- Fix the cause where it lives, upstream if needed. Do not add a workaround, and never remove a test assertion to make the tests pass.
- Before you say work is done or pushed, confirm it shows on the PR.
