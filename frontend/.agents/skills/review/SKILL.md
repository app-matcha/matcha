---
name: review
description: Reviews a pull request or branch diff in the Matcha iOS app through several focused lenses (correctness, conventions, developer experience, simplicity, plus auth flow, security and library usage when the touched paths call for them), has a skeptic try to refute every serious finding, and returns one ranked report with file:line, severity, failure scenario and fix. Use when asked to review, audit or critique a PR, a branch, a diff or "my changes", or to check a change before merging. Read-only unless the human asks to apply the findings.
disable-model-invocation: true
argument-hint: '[PR number or branch, default current branch vs origin/develop]'
---

# Review

The procedure for reviewing a change.

**In Claude Code, run this skill by calling the Workflow tool with `name: "review-wave"` and the PR number or branch as `args`.** Loading this skill is the human's opt-in to that workflow. Don't run the lenses yourself with the Agent tool; the workflow already runs each one with its role from `.claude/agents/`. The session you talk to coordinates the run. Cursor and Codex run the lenses below by hand, one at a time.

Read [AGENTS.md](../../../AGENTS.md) first: its conventions and testing rules are what the lenses judge against. Don't restate them in findings, cite them.

## Ground rules

- **Read-only.** No edits, no `git add/commit/stash/reset/checkout`. Apply findings only when the human asks (see Apply).
- Never boot or drive a simulator; review reads code. Never print secrets or tokens.
- Judge only lines the diff touched, unless the diff made an old bug reachable.
- A finding without a concrete failure scenario (inputs or user steps leading to the wrong result) is dropped.
- Never propose code a SwiftLint rule in `.swiftlint.yml` or a rule in `AGENTS.md` forbids.

## Checklist

Copy this and tick it off as you go.

```
- [ ] 1 Scope: target resolved, diff and file list in hand, PR intent read
- [ ] 2 Lenses chosen from the table
- [ ] 3 Research brief in hand: what already exists, API behaviour checked in Apple's docs
- [ ] 4 Each lens run with the brief, findings collected
- [ ] 5 Every blocker/major put to the skeptic
- [ ] 6 Ranked report delivered
```

## 1. Scope

Role: main session resolves the target; a `scout` gathers the diff, the file list and the PR intent.

Resolve the target:

- **PR number** — `gh pr view <n> --json title,body,baseRefName,headRefName,state` then `gh pr diff <n>`.
- **Branch** — `git fetch origin develop` then `git diff origin/develop...<branch>`.
- **Nothing given** — the current branch: `git diff origin/develop...HEAD`.

List the touched files (`--name-only`) and read the PR body or commit messages so you know what the change is meant to do. An intended behaviour change is not a bug.

## 2. Choose lenses

| Lens (`.claude/agents/`) | Runs when                                                                                     |
| ------------------------ | --------------------------------------------------------------------------------------------- |
| `bug-hunter-reviewer`    | always                                                                                        |
| `conventions-reviewer`   | always                                                                                        |
| `dx-reviewer`            | always                                                                                        |
| `simplicity-reviewer`    | always                                                                                        |
| `auth-flow-reviewer`     | sign-in, session handling, onboarding gating, deep links or URL handling                      |
| `security-reviewer`      | data access, permissions, location, credentials, keychain, user input reaching a URL or request |
| `library-reviewer`       | a Swift package added or bumped, or code built on an Apple framework API new to the codebase  |

When unsure whether a conditional lens applies, run it.

## 3. Research

Role: `researcher`, one run.

Answer two questions about the diff, each claim cited by file:line or URL:

- What does it add that the codebase, SwiftUI or Foundation already does?
- For each framework API, modifier or pattern it relies on, does that behave as the code assumes on iOS 26 and Swift 6.2? Check Apple's documentation or the package's docs online, not memory.

The brief goes to every lens and every skeptic.

## 4. Run the lenses

Role: one subagent per lens, all in parallel. Give each the diff command, the file list, the PR intent and the research brief.

Alone, run them one after another: open each agent file and follow its brief as your only focus for that pass. Load the rule skill for the area a lens touches (`localization`, `code-comments`).

Every lens also flags a **client-side workaround for a backend gap** (client-side paging, filtering or joining the server should do, hard-coded data for a missing field, a guessed API shape). `conventions-reviewer` rates it a blocker; the fix is a backend gap raised in the PR, not a better workaround.

Each finding carries: `file:line`, severity (`blocker` breaks users or data, `major` a real bug or rule break that should land before merge, `minor` worth fixing, low impact), the defect in one sentence, the failure scenario, and the fix.

## 5. Refute

Role: `skeptic`, one run per blocker and major.

The skeptic reads the code and tries to prove the finding wrong: the guard exists upstream, the value can't be nil there, the behaviour is intended, the rule doesn't say that, Apple's docs say otherwise. **Default is refuted** — if the finding can't be confirmed from the code, it is dropped or downgraded to `minor` with "unconfirmed". Minors skip this step.

## 6. Report

Role: main session. Merge duplicates across lenses (keep the clearest wording, note every lens that found it). Rank by severity, then by how many users hit it.

```
## Review: <PR #n or branch>

<one line verdict: ready / ready after blockers / needs rework>

### Blockers
1. `path/File.swift:42` — <defect>. Scenario: <steps>. Fix: <change>. (lens)

### Major
### Minor
### Nits

Refuted: <n findings dropped by the skeptic, one line each>
Lenses run: <list>
```

Empty sections say "None". Keep each finding to two or three lines.

## Apply (only when asked)

When the human says to apply some or all findings:

1. Check the PR is still open (`gh pr view <n> --json state`). If it merged, branch off `origin/develop` instead.
2. Fix with Read/Edit/Write, blockers first. Follow the rule skill for each area.
3. Run the build command from `AGENTS.md`, the same with `test`, and `swiftlint lint --strict --quiet <touched files>`.
4. Keep going until every applied finding is fixed and its checks pass, under the [done loop](../implement/SKILL.md#8-the-done-loop).
5. Never rerun the whole review; re-run only the lenses whose findings were fixed.
6. Strip narration comments ([code-comments](../code-comments/SKILL.md)), then add follow-up commits to the open PR; never amend.
