---
name: pr-description
description: Writes the pull request description for the current branch from its diff against origin/develop, following the repo's .github/PULL_REQUEST_TEMPLATE.md. Use when asked for a PR description or PR body, or when opening or updating a pull request.
---

1. Run `git fetch origin develop`, then read `git log origin/develop..HEAD --no-merges` and `git diff origin/develop...HEAD`.
2. Fill the sections of `.github/PULL_REQUEST_TEMPLATE.md` at the repo root (`git rev-parse --show-toplevel`) in order. Keep its HTML comments and leave the checklist and Related Issues unticked and unfilled.
3. Write for a reviewer who knows the codebase but not this change: open with the purpose in one or two sentences, then what changed and how to test it. Keep it short and plain: no title heading, no emojis.
4. Print the body, or pass it to `gh pr create --base develop --body-file` / `gh pr edit --body-file` from a scratch file. Never write it into the repo.
