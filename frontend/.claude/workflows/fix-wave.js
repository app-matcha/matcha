export const meta = {
  name: 'fix-wave',
  description:
    'Fix a bug: ready check, reproduce and root cause, fix at the shared point, bug-hunter review with a skeptic, then prove the repro is gone and loop until every done check passes',
  whenToUse:
    'Pass the bug report as a string (report, issue link, Sentry issue or repro steps). Follows .agents/skills/fix. Returns status "not-ready", "backend-gap", "blocked" or "done". Leaves the working tree uncommitted; the main session commits and ships with pr-description.',
  phases: [
    {
      title: 'Diagnose',
      detail:
        'debugger: ready check, reproduce, root cause, every caller; no edits',
    },
    {
      title: 'Fix',
      detail: 'debugger fixes at the shared point, test only if the bar is met',
    },
    {title: 'Review', detail: 'bug-hunter, skeptic per blocker/major, fix'},
    {
      title: 'Prove',
      detail:
        'qa: repro gone, build, SwiftLint, tests; fix and re-prove, 3 rounds max',
    },
  ],
};

const report = typeof args === 'string' ? args : args && args.request;
if (!report)
  throw new Error('fix-wave needs the bug report, repro steps or issue link');

const MAX_ROUNDS = 3;

const GROUND_RULES = `Ground rules:
- Edit with Read/Edit/Write, not scripts. Touch nothing unrelated.
- No git add/commit/stash/reset/checkout; the main session commits.
- Never edit Matcha.xcodeproj/project.pbxproj by hand unless the fix needs it.
- Never print secrets.
- No narration comments (code-comments); a surviving why is a // NOTE:.
- Backend gaps are raised, never patched on the client (AGENTS.md).`;

const STRINGS = {type: 'array', items: {type: 'string'}};
const SEVERITY = {type: 'string', enum: ['blocker', 'major', 'minor']};
const DIAGNOSIS = {
  type: 'object',
  properties: {
    ready: {type: 'boolean'},
    missing: {
      ...STRINGS,
      description: 'report fields missing that you could not find yourself',
    },
    reproduced: {type: 'boolean'},
    repro: {
      type: 'string',
      description:
        'steps, observed vs expected, and the path used; or what you tried',
    },
    rootCause: {type: 'string', description: 'one sentence, with file:line'},
    callers: {
      ...STRINGS,
      description: 'every caller of the code to change, file:line',
    },
    backendGap: {
      type: 'string',
      description:
        'when the backend is the cause: endpoint, contract needed, why; else empty',
    },
    files: {...STRINGS, description: 'files the fix changes'},
    done: {
      ...STRINGS,
      description:
        '"the repro no longer reproduces" and each check that proves it (unit test, or a simulator screen QA checks)',
    },
  },
  required: [
    'ready',
    'missing',
    'reproduced',
    'repro',
    'rootCause',
    'callers',
    'backendGap',
    'files',
    'done',
  ],
};
const BUILD = {
  type: 'object',
  properties: {
    changedFiles: STRINGS,
    ran: STRINGS,
    failing: {
      ...STRINGS,
      description: 'checks still failing, each with its first error',
    },
    test: {
      type: 'string',
      description:
        'the regression test added and the AGENTS.md Tests case it meets, or why none was added',
    },
  },
  required: ['changedFiles', 'ran', 'failing', 'test'],
};
const FINDINGS = {
  type: 'object',
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          file: {type: 'string'},
          line: {type: 'number'},
          severity: SEVERITY,
          problem: {type: 'string'},
          fix: {type: 'string'},
        },
        required: ['file', 'line', 'severity', 'problem', 'fix'],
      },
    },
  },
  required: ['findings'],
};
const VERDICT = {
  type: 'object',
  properties: {refuted: {type: 'boolean'}, reason: {type: 'string'}},
  required: ['refuted', 'reason'],
};
const QA = {
  type: 'object',
  properties: {
    checks: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          check: {type: 'string'},
          pass: {type: 'boolean'},
          detail: {type: 'string'},
        },
        required: ['check', 'pass', 'detail'],
      },
    },
  },
  required: ['checks'],
};

const fmt = f => `${f.file}:${f.line} [${f.severity}] ${f.problem} -> ${f.fix}`;
const changed = new Set();
const followUps = [];
let test = '';
const absorb = b => {
  if (!b) return;
  b.changedFiles.forEach(f => changed.add(f));
  if (b.test) test = b.test;
};

phase('Diagnose');
const d = await agent(
  `${GROUND_RULES}\n\nDiagnose only; do not edit source files. Follow the fix skill, steps 0 to 2:\n0. Ready: the report needs steps to reproduce, expected vs observed behaviour, and the screen or flow affected. Find what you can yourself; list what you can't.\n1. Reproduce through the cheapest real path (a Swift Testing test on the view model or service, or the app on the iOS Simulator). If you can't, say what you tried.\n2. Trace the symptom to the code that is actually wrong and grep every caller of what you would change. If the backend is the cause, describe the gap instead of a client fix.\nWrite done as "the repro no longer reproduces" plus the checks that prove it.\n\nReport:\n${report}`,
  {agentType: 'debugger', schema: DIAGNOSIS, label: 'diagnose'},
);
if (!d) throw new Error('diagnosis failed');
if (!d.ready) {
  log(`Not ready. Missing: ${d.missing.join(' | ')}`);
  return {status: 'not-ready', missing: d.missing};
}
if (d.backendGap) {
  log(`Backend is the cause: ${d.backendGap}`);
  return {
    status: 'backend-gap',
    rootCause: d.rootCause,
    backendGap: d.backendGap,
  };
}
if (!d.reproduced) {
  log(`Could not reproduce. ${d.repro}`);
  return {status: 'blocked', reasons: ['not reproduced'], repro: d.repro};
}

const diagnosis = `Report:\n${report}\n\nRepro: ${d.repro}\nRoot cause: ${d.rootCause}\nCallers: ${d.callers.join(', ')}\nDone:\n${d.done.map((c, n) => `${n}. ${c}`).join('\n')}`;

phase('Fix');
absorb(
  await agent(
    `${GROUND_RULES}\n\n${diagnosis}\n\nFix the root cause at the shared point every caller routes through, smallest diff, in: ${d.files.join(', ')}. Add a Swift Testing regression test in MatchaTests/ when the fix is in a view model or service (AGENTS.md Testing); say which or why not. Run xcodebuild -project Matcha.xcodeproj -scheme Matcha -destination 'platform=iOS Simulator,name=iPhone 17' build -quiet and swiftlint lint --strict --quiet on what you touched. Don't run the app on the simulator; QA proves screens.`,
    {agentType: 'builder', schema: BUILD, label: 'fix', phase: 'Fix'},
  ),
);

phase('Review');
const review = await agent(
  `Review the uncommitted working-tree fix for this bug. Files: ${[...changed].join(', ')} (git diff -- <file>; read new files whole). Report findings in your lens only.\n\n${diagnosis}`,
  {agentType: 'bug-hunter-reviewer', schema: FINDINGS, label: 'bug-hunter'},
);
const findings = review ? review.findings : [];
followUps.push(...findings.filter(f => f.severity === 'minor').map(fmt));
const confirmed = (
  await parallel(
    findings
      .filter(f => f.severity !== 'minor')
      .map(f => async () => {
        const v = await agent(
          `Try to refute this finding on the uncommitted working-tree fix. Default refuted=true when uncertain.\n${fmt(f)}`,
          {
            agentType: 'skeptic',
            schema: VERDICT,
            label: `skeptic ${f.file}:${f.line}`,
            phase: 'Review',
          },
        );
        return v && !v.refuted ? f : null;
      }),
  )
).filter(Boolean);
log(`Review: ${confirmed.length} confirmed blocker/major findings`);
if (confirmed.length)
  absorb(
    await agent(
      `${GROUND_RULES}\n\n${diagnosis}\n\nApply these confirmed review findings to your fix. Files: ${[...changed].join(', ')}, plus any they name.\n${confirmed.map(fmt).join('\n')}`,
      {
        agentType: 'builder',
        schema: BUILD,
        label: 'fix findings',
        phase: 'Review',
      },
    ),
  );

phase('Prove');
const prove = label =>
  agent(
    `Prove this fix. Changed files: ${[...changed].join(', ')}\n\n${diagnosis}\n\nVerify each done check (the repro must no longer reproduce), then run xcodebuild build and test (-project Matcha.xcodeproj -scheme Matcha -destination 'platform=iOS Simulator,name=iPhone 17' -quiet) and swiftlint lint --strict --quiet on the changed files. A check that does not apply passes with detail starting "n/a:". A screen you can't reach without a real email, a live backend or a device passes with detail starting "manual:" saying what a human must check; never fail a check only because it was skipped. Files modified before this run are not part of this fix.`,
    {agentType: 'qa', schema: QA, label, phase: 'Prove'},
  );
const failuresOf = qa =>
  qa
    ? qa.checks.filter(c => !c.pass).map(c => `${c.check}: ${c.detail}`)
    : ['QA agent returned no result'];

let qa = await prove('prove');
for (let round = 1; failuresOf(qa).length; round++) {
  const failing = failuresOf(qa);
  if (round > MAX_ROUNDS) {
    log(`Blocked: ${failing.join(' | ')}`);
    return {
      status: 'blocked',
      reasons: [...failing, `round ceiling (${MAX_ROUNDS})`],
      rootCause: d.rootCause,
      changedFiles: [...changed],
      followUps,
    };
  }
  absorb(
    await agent(
      `${GROUND_RULES}\n\n${diagnosis}\n\nThese checks fail after your fix; fix them. Files: ${[...changed].join(', ')}\n${failing.join('\n')}`,
      {
        agentType: 'builder',
        schema: BUILD,
        label: `fix r${round}`,
        phase: 'Prove',
      },
    ),
  );
  qa = await prove(`prove r${round}`);
}

return {
  status: 'done',
  rootCause: d.rootCause,
  callers: d.callers,
  done: d.done,
  changedFiles: [...changed],
  test,
  followUps,
  qa,
};
