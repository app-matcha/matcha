---
name: implement
description: Runs the procedure for building a feature or change in the Matcha iOS app, from a Ready check on the request through discovery, plan, build on disjoint files, review, QA and a critic pass, looping until every done check passes or the work is blocked. Refuses to invent UI, data or contracts and raises backend gaps instead of working around them. Use when asked to implement, build, add or change a screen, flow, view, view model, service or feature under Matcha/, or to run an implementation wave.
disable-model-invocation: true
argument-hint: <what to build, an issue link or a PRD>
---

This is the order of work. The rules themselves live in `AGENTS.md` and the rule skills (`localization`, `code-comments`, `pr-description`, `supabase`). Read the one a step touches; don't work from memory.

**In Claude Code, run this skill by calling the Workflow tool with `name: "implement-wave"` and the request as `args`.** Loading this skill is the human's opt-in to that workflow. Don't drive the phases yourself with the Agent tool; the workflow already runs each phase with its role from `.claude/agents/`. A full-size request comes back `needs-approval` with the plan: show it to the human, and once they approve, run the workflow again with the same input plus `{plan}`. The session you talk to coordinates the runs. Cursor and Codex follow the phases below by hand.

## Checklist

Copy this and tick it off:

```
- [ ] 0. Ready: request carries every field below, or the gap is drafted and handed back
- [ ] 1. Discover: scouts list what exists; researcher decides
- [ ] 2. Plan: slices on disjoint files, contracts, hard slices marked, reviewers; approved by the human
- [ ] 3. Build: each slice on its own files, build and SwiftLint clean
- [ ] 4. Review: lenses run, blockers/majors verified by a skeptic
- [ ] 5. Fix; fixed security findings rechecked
- [ ] 6. QA: build, tests, SwiftLint, screens
- [ ] 7. Critic: blockers through the skeptic, then fixed
- [ ] 8. Done loop: every done check passes, or BLOCKED
- [ ] 9. Consolidate: same results, less code, done loop again
- [ ] 10. Ship: narration comments stripped, PR via pr-description
```

## 0. Ready (main session)

A request is buildable when it carries four things:

- **Definition**: problem, who, behaviour, every state (loading, empty, error, success), copy, out of scope.
- **Design**: a frame node ID in `Match Prototype.pen`, read with the Pencil MCP, or a named existing pattern ("follow `<file or screen>`"). Without the Pencil MCP, say so and ask for the frame as an image; don't guess.
- **API**: the backend endpoints and response shapes (`../../backend`), or a stated backend gap.
- **Done**: checkable outcomes, each with its verification (a command, a unit test, a screen on the simulator).

Anything missing: draft it (a PRD draft, "needs a design for X", a backend gap) and **stop for the human**. Never invent UI, data or a contract. The approved PRD carries the done list; nothing is built before it.

Small changes skip the PRD and design but still need done. Small means one builder can finish it on at most 3 files named now, with no new screen, service or network call, and nothing touching auth, permissions, location or user data. Skip phases 1, 2, 4 and 5: build it, then run phases 6 to 8 and ship. `/implement-wave` sizes the request at Ready and takes this path itself.

## 1. Discover (`scout` in parallel, then `researcher`)

Agents keep rebuilding things the repo has. Before deciding anything, fan out scouts, one narrow question each, over:

- Views and shared components: `Matcha/Shared/`, the feature's folder under `Matcha/<Feature>/`.
- View models and services: `@Observable` classes in the feature folder and `Matcha/Shared/`.
- App wiring: `Matcha/App/` (entry point, tabs, environment).
- Assets and colors: `Matcha/Assets.xcassets`.
- Tests: `MatchaTests/`.

Scouts return paths, line numbers and excerpts, no conclusions. The researcher reads what matters and decides: what already does the job, which endpoint and shape apply, what is missing. Skip this phase when Ready already answered everything.

## 2. Plan (`architect`)

Turn request and research into slices. Each slice names its files, and no two slices share a file. State the contract between slices (view model API, service method signature, model types), the done checks per slice, which slices are hard, and which reviewers apply. Where code goes:

- Feature code in `Matcha/<Feature>/` from the start; `Matcha/Shared/` only for code two features use. One type per file.
- Views stay thin; logic lives in a `@MainActor @Observable` view model so it can be tested. Subviews are new `View` structs, not computed properties.
- Business logic and network calls in a service, not the view or view model.
- Navigation with `NavigationStack` and `navigationDestination(for:)`; tabs with the `Tab` API.
- Every user-facing string localized in `Matcha/Localizable.xcstrings` with a translator comment (`localization`).
- A Swift Testing test in `MatchaTests/` for each new or changed view model and service.
- No third-party package without asking the human first.

The plan goes to the human before anything is built; build only the plan they approved.

## 3. Build (`builder`, one per slice)

Builders run on Sonnet; a slice the architect marks hard gets Opus. Each builder edits only its slice's files, with Read/Edit/Write (no scripts), and adds no narration comments. Run the build and `swiftlint lint --strict --quiet <touched files>` until clean. Report files changed and commands run.

`Matcha/` and `MatchaTests/` are synced folders, so a new Swift file needs no `project.pbxproj` edit.

## Backend gaps: raise, never work around

Raise a backend gap and never work around it, in any phase: no client-side paging, filtering or joining the server should do, no hard-coded data standing in for a missing field, no guessing a shape the API doesn't document.

## 4. Review (reviewers in parallel)

Always: `bug-hunter-reviewer`, `conventions-reviewer`, `dx-reviewer`, `simplicity-reviewer`. By touched paths: `auth-flow-reviewer` (sign-in, session, onboarding gating, deep links). Add `security-reviewer` when data, auth, permissions, location, credentials or user input are touched, and `library-reviewer` when a Swift package is added or bumped or the change leans on an Apple framework API.

Send every blocker and major to a `skeptic` before acting on it. Default to refuted when uncertain.

## 5. Fix (`builder`)

Fix the verified findings, then re-run only the reviewers whose findings were fixed.

A fixed security finding is closed only when a fresh `security-reviewer` rechecks it on the working tree and finds it closed. Still open: one more fix, then recheck; still open after that is BLOCKED.

## 6. QA (`qa`)

Once per mode:

- the build command from `AGENTS.md`
- the same command with `test`
- `swiftlint lint --strict --quiet <changed files>`

Then check each screen in the done list on the simulator (install, launch, navigate with the `axe` skill, `xcrun simctl io booted screenshot`) on iPhone 17e and iPhone 17 Pro Max, light and dark (`xcrun simctl ui booted appearance dark`), and at a large Dynamic Type size (`xcrun simctl ui booted content_size accessibility-extra-large`).

## 7. Critic (`critic`)

"Assume this is broken. Find how it fails. One line per issue, worst first." Each line: severity, `file:line`, the concrete failure (inputs or steps leading to the wrong result). It checks the done list, every state, copy missing from `Localizable.xcstrings`, and client-side workarounds for backend gaps. "No failure found" is allowed after a real attempt. Each critic blocker goes through one `skeptic` check before it is fixed.

## 8. The done loop

Done is the goal, not a phase count. Keep building, fixing and re-checking until every done check passes.

- The same failure twice: the `architect` gets the slice, the error and the attempts, and returns a concrete fix plan. A fresh builder tries that plan once.
- Still failing: **stop as BLOCKED** with the failing check and the reason.
- At most 5 build/fix rounds in total; hitting the ceiling is BLOCKED, not done.
- Never report done or ship with a failing done check unless the human explicitly accepts it.

## 9. Consolidate (`simplicity-reviewer`, then `builder`)

Once every done check passes, one pass over the whole change: same results, less code. Duplicated code, helpers with one caller, unused options, code the repo or SwiftUI already has, and narration comments go. Each cut goes through a `skeptic`, the builder applies the ones that survive, and the done loop runs again. Small changes skip this.

## 10. Ship (main session)

Strip narration comments ([code-comments](../code-comments/SKILL.md)). Commit only when the human asks (only the main session commits, split per feature as `AGENTS.md` says), then open the PR against `develop` with `pr-description`. On an open PR, add follow-up commits after checking it is still open. The handoff reports the change, not the run: first what is different for the user (before → after) and the files, then each done check with its result, then backend gaps, what needs a human decision, and follow-ups. No phases, agents or rounds unless asked; a blocked run gets one line on why.

## Ground rules for every phase

- Work only in the files and commands the phase names; done checks come from Ready.
- Never print secrets. Only `qa` and `debugger` boot or drive a simulator.
- Subagents never `git add`, `commit`, `stash` or `reset`.
