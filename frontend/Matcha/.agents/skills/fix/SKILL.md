---
name: fix
description: Runs the procedure for fixing a bug in the Matcha iOS app - check the report is Ready, reproduce it, find the root cause by checking every caller of the code that would change, fix it at the shared point, prove the repro is gone, get a correctness review and ship a PR, or stop as BLOCKED. Raises a backend gap instead of patching the client when the backend is the cause. Use when asked to fix a bug, a regression, a broken screen, a crash or anything that "doesn't work", rather than to build something new.
disable-model-invocation: true
argument-hint: <bug report, issue link, crash log or repro steps>
---

**In Claude Code, run this skill by calling the Workflow tool with `name: "fix-wave"` and the bug report as `args`.** Loading this skill is the human's opt-in to that workflow. Don't drive the phases yourself with the Agent tool; the workflow runs them with the `debugger`, `bug-hunter-reviewer`, `skeptic` and `qa` roles from `.claude/agents/`. The session you talk to coordinates the run. Cursor and Codex follow the phases below by hand.

The codebase rules live in `AGENTS.md` and the rule skills (`localization`, `code-comments`); read the one the fix touches.

If the fix turns out to need a new screen, flow or contract change, stop and switch to the `implement` skill.

## Checklist

Copy this and tick it off:

```
- [ ] 0. Ready: report carries the fields below, done written
- [ ] 1. Reproduce: steps and observed vs expected written down
- [ ] 2. Root cause: every caller of the code to change found
- [ ] 3. Fix: at the shared point all callers route through
- [ ] 4. Prove: repro gone; build, tests, SwiftLint clean
- [ ] 5. Review: bug-hunter pass, verified findings fixed
- [ ] 6. Regression test: when the fix is in a view model or service
- [ ] 7. Ship: narration comments stripped, PR via pr-description
```

## 0. Ready

The report needs: what happened, what should happen, steps, which screen and device, evidence (screenshot, crash log, console output), since when, and done. Done is "the repro no longer reproduces" plus the check that proves it (a unit test, a screen on the simulator). Missing steps or evidence you can't find yourself: ask for them and stop, don't guess.

## 1. Reproduce

Write the steps, what happens and what should happen. Reproduce through the cheapest real path: a Swift Testing test on the view model or service, or the running app on the simulator (build with `-derivedDataPath <scratchpad>/DerivedData`, `xcrun simctl install booted <scratchpad>/DerivedData/Build/Products/Debug-iphonesimulator/Matcha.app`, `xcrun simctl launch booted Matcha.Matcha`, the steps driven with the `axe` skill, `xcrun simctl io booted screenshot <path>`). Use scouts to find the code paths when the area is wide. If you cannot reproduce it, say so and list what you tried before guessing at a fix.

## 2. Root cause

The report names a symptom. Trace it to the code that is actually wrong, then grep every caller of the type, method or view you would change. The bug usually lives in the shared piece, and the other callers are broken too.

If the backend (`../../backend`, FastAPI + Supabase) is the real source (a missing field, a wrong shape, a status it shouldn't return), the fix is a backend gap, not a client patch: raise it, don't work around it.

## 3. Fix

Change the shared point every caller routes through, not the one path the ticket names. Smallest diff that fixes the cause. Edit with Read/Edit/Write, add no narration comments, touch nothing unrelated.

## 4. Prove

The repro from step 1 no longer reproduces, shown by the check named in done. Then run:

- the build command from `AGENTS.md`
- the same command with `test`
- `swiftlint lint --strict --quiet <changed files>`

Keep going until all of it passes, under the [done loop](../implement/SKILL.md#8-the-done-loop).

## 5. Review

Run a `bug-hunter-reviewer` pass on the diff. Fix findings you can confirm, then prove again; the done loop above applies.

## 6. Regression test

`AGENTS.md` asks for unit tests on view models and services. When the fix lands in one, write the smallest Swift Testing test in `MatchaTests/` that fails without the fix. A fix that lives only in view code gets none; say in the handoff why no test was added.

## 7. Ship

Strip narration comments ([code-comments](../code-comments/SKILL.md)), commit only when the human asks, and open the PR against `develop` with `pr-description`. On an open PR, add a follow-up commit after checking it is still open. The handoff states the root cause in one sentence, the callers checked, the done check and its result, files changed, commands run, backend gaps and follow-ups.
