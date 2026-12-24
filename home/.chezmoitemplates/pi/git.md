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
