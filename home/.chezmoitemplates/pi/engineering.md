## Engineering

- For a solved problem, use an existing library or action before writing your own. Follow the pattern in sibling repos.
- Change only what the task needs. Do not rename or edit nearby code, and keep moved code identical.
- A README or doc describes the thing as it is now. Leave out change history and migration notes.
- Describe the general behavior rather than the first implementation. Document current limitations as limitations, not lasting design constraints.
- Fix the cause where it lives, upstream if needed. Do not add a workaround, and never remove a test assertion to make the tests pass.
- Suggest the `tdd` skill when a feature has clear, testable behavior.
- Suggest the `prototype` skill when a throwaway example would help the user
  evaluate a design decision.
- When TypeScript tests need partial fixtures, use `@total-typescript/shoehorn`
  if the project already depends on it.
  Otherwise, suggest it before introducing type assertions.

### Code comments

- Write no code comments by default. Ask first if one seems needed, and prefer a clearer name or simpler code over a comment.
- A comment that stays says why the code must be this way and makes sense to someone who never saw the PR. Keep it to two lines unless given permission to write more.
- A comment describes the code as it stands. How it got that way (the change, the bug, the old behavior) goes in the PR description or commit body.
- Start with what the code does, then say why in the same sentence. Use plain, imperative language. Explain the purpose, not the mechanism or the consequences of omitting it.
- Switching off a check (`@ts-expect-error`, `eslint-disable`, `noqa`) is a workaround, so it always carries a comment saying why.
- Typed comments are the exception: write them without asking. The format is always `TYPE: Full sentences.` Every typed comment has an end state that lets it be deleted. The types are:
  - `TODO:` work that must be done, either a follow-up that will be handled soon or implementation that still has to ship.
  - `UPSTREAM:` what the upstream limitation is, and how the workaround works if that is not obvious. Follow it with a link to the GitHub issue, PR, comment, or code permalink that proves the limitation is upstream.
  - For deprecation, use the language's native marker, such as `@deprecated`.

```text
# TODO: Full sentences.

# UPSTREAM: What the upstream limitation is and how we work around it.
# https://github.com/<owner>/<repo>/<issue, PR, comment, or code permalink>
```
