---
name: refactor
description: Restructures Matcha iOS app code while keeping behaviour identical to develop, step by step from a recorded baseline through planned slices, a behaviour-drift review and QA against that baseline, to a pull request. Use when asked to refactor, restructure, clean up, move, split, rename, extract, consolidate or migrate code to a new pattern or API without changing what users see. Not for bug fixes or new features, which change behaviour on purpose.
disable-model-invocation: true
argument-hint: '[what to refactor and why]'
---

# Refactor

The procedure for changing structure without changing behaviour.

**In Claude Code, run this skill by calling the Workflow tool with `name: "refactor-wave"` and the request as `args`.** Loading this skill is the human's opt-in to that workflow. Don't drive the phases yourself with the Agent tool; the workflow runs each phase with its role from `.claude/agents/`. When the refactor is more than a mechanical move, the workflow returns `needs-approval` with the plan: show it to the human, and once they approve, run it again with `{request, plan}`. The session you talk to coordinates the runs. Cursor and Codex follow the phases below by hand.

**Contract: behaviour identical to develop.** Refactors keep UX identical; incidental improvements are reported, regressions reverted. Read [AGENTS.md](../../../AGENTS.md) first: the target structure (feature folders, one type per file, logic in view models and services) comes from there.

## Ground rules

- Edit with Read/Edit/Write, not scripts or codemods run blind.
- Subagents never change git state (`add/commit/stash/reset/checkout`); the main session commits, and only when the human asks.
- Only `qa` boots or drives a simulator. Never print secrets.
- No narration comments (code-comments). Load the rule skill for each area you touch (`localization`, `code-comments`).
- No new tests to prove the move; the baseline proves it.
- Done is the goal: keep fixing until the baseline passes again (see the done loop in phase 4).

## Checklist

Copy this and tick it off as you go.

```
- [ ] 0 Scope and baseline recorded; plan approved if non-trivial
- [ ] 1 Slices planned on disjoint files
- [ ] 2 Slices built, build and SwiftLint clean per slice
- [ ] 3 Drift review done, blockers/majors put to the skeptic
- [ ] 4 Drift reverted, kept improvements listed
- [ ] 5 QA matches the baseline
- [ ] 6 Comments stripped, shipped with pr-description
```

## 0. Scope and baseline

Role: `scout` (many in parallel, discovery only), then `researcher` to decide from what they found.

- Find what the target code does today and every caller of what will move (grep the type and member names, not just the file).
- Check for an existing view, view model, service or extension that already does the job; reuse beats a new abstraction.
- **Record the baseline** — the evidence that proves behaviour before you touch anything:
  - the unit tests covering the touched code (`xcodebuild … test -only-testing:MatchaTests/<Suite>`, run now, note pass/fail),
  - `swiftlint lint --strict --quiet <touched files>`, run now,
  - the screens and states to compare later (screen, data, empty/loading/error, iPhone 17e and iPhone 17 Pro Max, light and dark), with simulator screenshots.
- State done: "same baseline passes, same screens, structure now X".

Anything beyond a mechanical move gets a short plan approved by the human before building.

## 1. Plan

Role: `architect`.

Split the work into slices on **disjoint named files**, so builders never touch the same file. For each slice: the files, the contract other slices rely on (type names, method signatures), and its done check. Order slices so the project builds after each one.

## 2. Build

Role: `builder`, one per slice, in parallel when files are disjoint.

Each builder changes only its named files, then runs the build command from `AGENTS.md` and `swiftlint lint --strict --quiet <touched files>`, and reports what changed and what it ran.

## 3. Review for drift

Role: `bug-hunter-reviewer`, `conventions-reviewer`, `dx-reviewer`, `simplicity-reviewer` in parallel; add `auth-flow-reviewer`, `security-reviewer` or `library-reviewer` when the touched paths call for them (table in the [review skill](../review/SKILL.md)).

Every reviewer gets one extra lens: **behaviour drift against develop**. Compare old and new side by side (`git diff origin/develop...HEAD`) and flag anything a user could notice: copy, order, focus, animation and timing, loading/empty/error states, navigation paths, persisted state and `@AppStorage` keys, localization keys, accessibility labels, styling.

Role: `skeptic`, once per blocker and major; default refuted when the code doesn't confirm it.

## 4. Revert drift, keep improvements

Role: `builder`.

- Unintended drift that makes things worse is reverted, no discussion.
- Drift that is a clear improvement (a fixed bug, better accessibility, a correct state that was missing) may stay; list each one in one line for the PR.
- Majors and minors left after the drift review go in the PR as follow-ups; blockers and failing baseline checks are fixed.

Failing checks go through the [done loop](../implement/SKILL.md#8-the-done-loop), with the baseline as the done checks.

## 5. QA against the baseline

Role: `qa`.

Rerun exactly the baseline: the build, the same tests, SwiftLint on the touched files. On the simulator, compare the recorded screens on the same devices, light and dark. Report pass/fail per check against the baseline; a check that passed before and fails now is a regression to revert, and goes back through the done loop.

## 6. Ship

Role: main session.

1. Strip narration comments across the branch ([code-comments](../code-comments/SKILL.md)).
2. Commit only when the human asks; on an open PR (check `gh pr view --json state`), add follow-up commits, never amend.
3. Write the PR body with [pr-description](../pr-description/SKILL.md). Include the baseline you compared, the QA results, and the kept improvements, one line each.
