export const meta = {
  name: 'implement-wave',
  description:
    'Implement a feature as a wave: ready gate, scope, research, plan and stop for approval; then build with escalation, review, verify, fix, security recheck, QA, critic, the done loop and a consolidation pass. Small changes skip straight from Ready to one builder, QA and the critic',
  whenToUse:
    'Pass the request as a string, or {request, prd, design, done}. A full-size request returns "needs-approval" with the plan; run again with the same input plus {plan} once the human approves. Follows .agents/skills/implement. Returns status "not-ready", "exists", "needs-approval", "blocked" or "done". Leaves the working tree uncommitted; the main session commits and ships with pr-description.',
  phases: [
    {
      title: 'Ready',
      detail:
        'architect checks definition, design, API and done; stops on gaps; sizes it small or full',
    },
    {title: 'Scope', detail: 'four scouts in parallel, discovery only'},
    {
      title: 'Research',
      detail: 'researcher decides: exists, open questions, backend gaps',
    },
    {
      title: 'Plan',
      detail:
        'architect: slices on disjoint files, hard flags, done checks; returned for approval',
    },
    {
      title: 'Build',
      detail: 'builder per slice; retry, architect advice, then BLOCKED',
    },
    {
      title: 'Review',
      detail: 'bug-hunter, conventions, dx, simplicity, plus the lenses the plan names',
    },
    {title: 'Verify', detail: 'skeptic per blocker/major, default refuted'},
    {
      title: 'Fix',
      detail: 'builder applies confirmed findings, at most 2 review rounds',
    },
    {
      title: 'Recheck',
      detail:
        'security-reviewer confirms each fixed security finding is closed; one more fix, then BLOCKED',
    },
    {
      title: 'QA',
      detail: 'one check per done criterion, plus build, SwiftLint, tests',
    },
    {
      title: 'Critic',
      detail: 'assume it is broken; blockers go through a skeptic, then fix',
    },
    {
      title: 'Done',
      detail:
        'fix and re-QA until every done check passes; same failure twice gets architect advice, then BLOCKED; 5 rounds max',
    },
    {
      title: 'Consolidate',
      detail:
        'simplicity-reviewer over the whole change, skeptic per cut, builder applies, done loop again',
    },
  ],
};

const input = typeof args === 'string' ? {request: args} : args || {};
const request = input.request;
if (!request)
  throw new Error(
    'implement-wave needs a request: a string or {request, prd, design, done}',
  );
const context = [
  `Request: ${request}`,
  input.prd && `Approved PRD:\n${input.prd}`,
  input.design && `Design: ${input.design}`,
  input.done && `Done (from the request):\n${[].concat(input.done).join('\n')}`,
]
  .filter(Boolean)
  .join('\n\n');

const MAX_ROUNDS = 5;
const OPUS = 'claude-opus-5-5';

const GROUND_RULES = `Ground rules:
- Touch only the files named in your brief. Edit with Read/Edit/Write, not scripts.
- No git add/commit/stash/reset/checkout; the main session commits.
- Never print secrets.
- No narration comments (code-comments); a surviving why is a // NOTE:.
- Backend gaps are raised, never worked around (AGENTS.md).
- New user-facing strings go in Matcha/Localizable.xcstrings (localization).
- Run xcodebuild -project Matcha.xcodeproj -scheme Matcha -destination 'platform=iOS Simulator,name=iPhone 17' build -quiet and swiftlint lint --strict --quiet on the files you touched; list every check still failing in "failing".`;

const SEVERITY = {type: 'string', enum: ['blocker', 'major', 'minor']};
const STRINGS = {type: 'array', items: {type: 'string'}};
const BACKEND_GAPS = {
  type: 'array',
  items: {
    type: 'object',
    properties: {
      endpoint: {type: 'string'},
      contract: {type: 'string', description: 'the contract the FE needs'},
      why: {type: 'string'},
      blocks: {
        type: 'boolean',
        description: 'true when the request cannot be built without it',
      },
    },
    required: ['endpoint', 'contract', 'why', 'blocks'],
  },
};
const READY = {
  type: 'object',
  properties: {
    ready: {type: 'boolean'},
    missing: {
      ...STRINGS,
      description:
        'each missing piece, with the draft (PRD draft, "needs a design for X", done checks) the human should approve',
    },
    backendGaps: BACKEND_GAPS,
    size: {
      type: 'string',
      enum: ['small', 'full'],
      description:
        'small: one builder can finish it on at most 3 files named now, with no new screen, view model, service or API call, and nothing touching auth, permissions, redirects or user data',
    },
    files: {...STRINGS, description: 'small only: the files to change'},
    done: {
      ...STRINGS,
      description:
        'small only: checkable outcomes, each with how it is verified; never notes or known effects',
    },
    notes: {
      ...STRINGS,
      description:
        'observations that are not checks (known side effects, risks); reported, not verified',
    },
  },
  required: [
    'ready',
    'missing',
    'backendGaps',
    'size',
    'files',
    'done',
    'notes',
  ],
};
const DECISION = {
  type: 'object',
  properties: {
    exists: {
      type: 'boolean',
      description: 'true when the request is already implemented',
    },
    evidence: {
      type: 'string',
      description: 'file:line facts for what exists and what is missing',
    },
    questions: {
      ...STRINGS,
      description: 'open questions the plan must answer',
    },
    backendGaps: BACKEND_GAPS,
  },
  required: ['exists', 'evidence', 'questions', 'backendGaps'],
};
const PLAN = {
  type: 'object',
  properties: {
    slices: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          name: {type: 'string'},
          files: STRINGS,
          contract: {
            type: 'string',
            description: 'what this slice exposes to or needs from the others',
          },
          done: {type: 'string'},
          dependsOn: {
            type: 'array',
            items: {type: 'integer'},
            description: '1-based numbers of the slices this one builds on; empty when none',
          },
          hard: {
            type: 'boolean',
            description:
              'true when the slice needs the strongest builder (tricky state, concurrency, security)',
          },
        },
        required: ['name', 'files', 'contract', 'done', 'hard', 'dependsOn'],
      },
    },
    reviewers: {
      type: 'array',
      items: {
        type: 'string',
        enum: ['auth-flow-reviewer', 'library-reviewer'],
      },
    },
    touchesSecurity: {type: 'boolean'},
    done: {
      ...STRINGS,
      description:
        'checkable outcomes, each with how it is verified (command, unit test, simulator screen)',
    },
    backendGaps: BACKEND_GAPS,
  },
  required: ['slices', 'reviewers', 'touchesSecurity', 'done', 'backendGaps'],
};
const BUILD = {
  type: 'object',
  properties: {
    changedFiles: STRINGS,
    ran: STRINGS,
    failing: {
      ...STRINGS,
      description:
        'checks still failing, each with its first error (file:line); empty when all pass',
    },
    unfixed: {
      ...STRINGS,
      description: 'findings you were given but did not fix, with why',
    },
  },
  required: ['changedFiles', 'ran', 'failing', 'unfixed'],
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
const RECHECK = {
  type: 'object',
  properties: {
    open: {
      ...STRINGS,
      description:
        'findings still open, each with file:line evidence; empty when all are closed',
    },
  },
  required: ['open'],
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
          done: {
            type: 'number',
            description:
              'index of the done criterion this verifies, or -1 for build/lint/tests/other',
          },
          mode: {type: 'string'},
          pass: {type: 'boolean'},
          detail: {type: 'string'},
        },
        required: ['check', 'done', 'mode', 'pass', 'detail'],
      },
    },
  },
  required: ['checks'],
};
const CRITIQUE = {
  type: 'object',
  properties: {
    issues: {
      type: 'array',
      description: 'worst first; empty only after a real attempt',
      items: {
        type: 'object',
        properties: {
          severity: SEVERITY,
          where: {type: 'string', description: 'file:line'},
          failure: {
            type: 'string',
            description: 'inputs/steps -> the wrong result',
          },
          fix: {type: 'string'},
        },
        required: ['severity', 'where', 'failure', 'fix'],
      },
    },
  },
  required: ['issues'],
};

const fmt = f => `${f.file}:${f.line} [${f.severity}] ${f.problem} -> ${f.fix}`;
const fmtIssue = c => `${c.where} [${c.severity}] ${c.failure} -> ${c.fix}`;
const fmtGap = g =>
  `${g.endpoint}: needs ${g.contract} (${g.why})${g.blocks ? ' [blocks]' : ''}`;
const changed = new Set();
const followUps = [];
let findingsFixed = 0;
let rounds = 0;

const absorb = b => {
  if (!b) return;
  b.changedFiles.forEach(f => changed.add(f));
  followUps.push(...b.unfixed);
};
const spendRound = what => {
  if (rounds >= MAX_ROUNDS) {
    log(`Round ceiling (${MAX_ROUNDS}) reached; cannot run ${what}.`);
    return false;
  }
  rounds++;
  return true;
};
const skeptic = (claim, label, phaseName) =>
  agent(
    `Try to refute this finding. Default refuted=true when uncertain.\n${claim}`,
    {agentType: 'skeptic', schema: VERDICT, label, phase: phaseName},
  );
const fix = (items, label, phaseName = 'Fix') =>
  agent(
    `${GROUND_RULES}\n\n${context}\n\nApply these. Your files: the ones they name, plus ${[...changed].join(', ')}\n${items.join('\n')}`,
    {agentType: 'builder', schema: BUILD, label, phase: phaseName},
  );
// A fixed security finding counts as closed only once a fresh reviewer confirms it; one more fix, then BLOCKED.
const recheck = async findings => {
  const ask = label =>
    agent(
      `Recheck mode: these confirmed security findings were just fixed. For each, read the current working tree and decide whether it is closed. List only the ones still open, each with file:line evidence.\n${findings.map(fmt).join('\n')}`,
      {
        agentType: 'security-reviewer',
        schema: RECHECK,
        label,
        phase: 'Recheck',
      },
    );
  const first = await ask('security recheck');
  if (!first) return ['security recheck returned no result'];
  if (!first.open.length) return [];
  absorb(await fix(first.open, 'fix security', 'Recheck'));
  const second = await ask('security recheck 2');
  return second ? second.open : ['security recheck returned no result'];
};

phase('Ready');
const ready = await agent(
  `Ready-check mode: do not plan yet. Decide whether this request is buildable.\nA feature needs: definition (who, behaviour, every state, copy), design (a Pencil frame node ID in "Match Prototype.pen" or a named existing pattern), API (endpoints and their request/response shapes, checked against the FastAPI backend in ../../backend), and done (checkable outcomes, each with its verification). A small change (copy fix, a prop) skips PRD and design but still needs done. A bug needs repro steps, where, evidence and done.\nFor each missing piece, draft it for the human to approve; never invent UI, data or contract. List every backend gap and whether it blocks.\nSize it: small when one builder can finish it on at most 3 files you can name now, with no new screen, view model, service or API call, and nothing touching auth, permissions, redirects or user data; then list those files and the done checks. Otherwise full, with files and done empty (the plan writes them). Done holds only checks that editing code can make pass; put side effects and risks in notes.\n\n${context}`,
  {agentType: 'architect', schema: READY, label: 'ready check'},
);
if (!ready) throw new Error('ready check failed');
if (!ready.ready || ready.backendGaps.some(g => g.blocks)) {
  log(
    `Not ready. Missing: ${ready.missing.join(' | ') || 'none'}. Backend gaps: ${ready.backendGaps.map(fmtGap).join(' | ') || 'none'}`,
  );
  return {
    status: 'not-ready',
    missing: ready.missing,
    backendGaps: ready.backendGaps,
  };
}

// Scouts, research, a plan and a review panel don't earn their cost on a small change:
// it goes to one builder, then QA, the critic and the done loop gate it as usual.
const small = !input.plan && ready.size === 'small' && ready.files.length > 0;
followUps.push(...ready.notes);
let plan;
let backendGaps = ready.backendGaps;
if (small) {
  log(
    `Small change on ${ready.files.join(', ')}; skipping scope, research, plan and review.`,
  );
  plan = {
    slices: [
      {
        name: 'change',
        files: ready.files,
        contract: 'none',
        done: ready.done.join('; '),
        hard: false,
      },
    ],
    reviewers: [],
    touchesSecurity: false,
    done: ready.done,
    backendGaps: [],
  };
} else if (input.plan) {
  log('Building the plan the human approved.');
  plan = input.plan;
} else {
  phase('Scope');
  const SCOUT_AREAS = [
    'views: existing SwiftUI views and screens under Matcha/<Feature>/ and Matcha/Shared/ this touches or could reuse',
    'state: existing @Observable view models, services and SwiftData models for this data',
    'API: the network or API client code and models for the endpoints this needs, and the matching FastAPI routes in ../../backend',
    'tests: existing Swift Testing suites in MatchaTests/ covering this area',
  ];
  const scouts = await parallel(
    SCOUT_AREAS.map(
      (area, i) => () =>
        agent(
          `${context}\n\nDiscovery only, for ${area}. Return paths, line numbers and short excerpts. No conclusions or recommendations.`,
          {agentType: 'scout', label: `scout ${i + 1}`},
        ),
    ),
  );
  scouts.forEach((s, i) => {
    if (!s)
      log(`Scout ${i + 1} failed; the researcher reads that area itself.`);
  });

  phase('Research');
  const decision = await agent(
    `${context}\n\nScout findings:\n${scouts.map((s, i) => `[${SCOUT_AREAS[i]}]\n${s || 'scout failed: look yourself'}`).join('\n---\n')}\n\nDecide from these, reading files to confirm: is this already implemented (implement skill, step 0)? What questions does the plan still need answered? What backend gaps exist? Answer each question you can with file:line.`,
    {agentType: 'researcher', schema: DECISION, label: 'research'},
  );
  if (!decision) throw new Error('research agent failed');
  if (decision.exists) {
    log(`Already implemented; stopping. ${decision.evidence}`);
    return {status: 'exists', evidence: decision.evidence};
  }

  phase('Plan');
  plan = await agent(
    `${context}\n\nResearch: ${decision.evidence}\nOpen questions: ${decision.questions.join(' | ') || 'none'}\nBackend gaps found: ${decision.backendGaps.map(fmtGap).join(' | ') || 'none'}\n\nPlan slices on DISJOINT files (builders share one working tree). Set dependsOn to the slices each one builds on; slices with no unmet dependencies build in parallel, the rest wait. Mark a slice hard when it needs the strongest builder. Name which conditional reviewers apply by touched paths (auth-flow-reviewer for auth, session, onboarding gating or deep-link callbacks; library-reviewer when a Swift package is added or bumped or a non-Apple module is imported), and set touchesSecurity when data, auth, permissions, deep links, Keychain, credentials or user input change. Done: keep every done item from the request verbatim and add any the plan needs, each with how it is verified. List backend gaps; build the rest against the real contract, never a workaround.`,
    {agentType: 'architect', schema: PLAN, label: 'architect'},
  );
  if (!plan) throw new Error('architect failed');
  if (!input.prd) log('No PRD passed; the architect plan stands in for it.');
  backendGaps = [...decision.backendGaps, ...plan.backendGaps];
  if (plan.backendGaps.some(g => g.blocks)) {
    log(
      `Plan found a blocking backend gap: ${plan.backendGaps
        .filter(g => g.blocks)
        .map(fmtGap)
        .join(' | ')}`,
    );
    return {status: 'not-ready', missing: [], backendGaps};
  }
  log('Returning the plan for the human to approve before building.');
  return {
    status: 'needs-approval',
    plan,
    research: decision.evidence,
    questions: decision.questions,
    backendGaps,
    followUps,
  };
}

const blocked = reasons => {
  log(`Blocked: ${reasons.join(' | ')}`);
  return {
    status: 'blocked',
    reasons,
    plan,
    changedFiles: [...changed],
    followUps: [...new Set(followUps)],
    backendGaps,
  };
};
if (!plan.done.length) return blocked(['plan has no done checks']);

phase('Build');
spendRound('build');
const owners = new Map();
plan.slices.forEach(s =>
  s.files.forEach(f => owners.set(f, (owners.get(f) || 0) + 1)),
);
const overlap = [...owners].filter(([, n]) => n > 1).map(([f]) => f);
const failure = b => (b ? b.failing : ['builder returned no result']);

// Returns null when the slice passes, or the BLOCKED reason.
const buildSlice = async (s, i) => {
  const brief = `${GROUND_RULES}\n\n${context}\n\nSlice "${s.name}". Your files, and only these: ${s.files.join(', ')}\nContract: ${s.contract}\nDone: ${s.done}\nOther slices (not yours): ${
    plan.slices
      .filter(o => o !== s)
      .map(o => `${o.name}: ${o.contract}`)
      .join(' | ') || 'none'
  }`;
  const opts = {
    agentType: 'builder',
    schema: BUILD,
    phase: 'Build',
    ...(s.hard ? {model: OPUS} : {}),
  };
  const errors = [];
  for (let attempt = 1; attempt <= 3; attempt++) {
    let prompt = brief;
    if (attempt === 2)
      prompt += `\n\nThe previous attempt left these checks failing; fix them:\n${errors[0]}`;
    if (attempt === 3) {
      log(`Slice "${s.name}" failed twice; asking the architect for advice.`);
      const advice = await agent(
        `Advisor mode: a builder is stuck. Return a concrete fix plan for the next builder.\n\nSlice: ${s.name}\nFiles: ${s.files.join(', ')}\nContract: ${s.contract}\nDone: ${s.done}\nLatest error: ${errors[1]}\nAttempts:\n${errors.map((e, n) => `${n + 1}. ${e}`).join('\n')}`,
        {agentType: 'architect', label: `advise ${s.name}`, phase: 'Build'},
      );
      if (!advice) log(`Architect advice for "${s.name}" failed.`);
      prompt += `\n\nTwo earlier attempts failed:\n${errors.join('\n')}\n\nArchitect's fix plan:\n${advice || 'none available'}`;
    }
    const b = await agent(prompt, {
      ...opts,
      label: `build ${i + 1}: ${s.name}${attempt > 1 ? ` (attempt ${attempt})` : ''}`,
    });
    absorb(b);
    const err = failure(b);
    if (!err.length) return null;
    errors.push(err.join('; '));
    if (attempt === 1)
      log(`Slice "${s.name}" failing: ${errors[0]}; retrying once.`);
  }
  return `Slice "${s.name}" BLOCKED after architect advice: ${errors[2]}`;
};

if (overlap.length)
  log(`Slices overlap on ${overlap.join(', ')}; building each wave sequentially.`);
// Each wave builds every slice whose dependencies have passed, so a slice never
// compiles against files another slice is still writing.
const sliceBlocks = [];
const built = new Set();
let pending = plan.slices.map((s, i) => i);
while (pending.length) {
  const wave = pending.filter(i =>
    (plan.slices[i].dependsOn || []).every(d => built.has(d - 1)),
  );
  if (!wave.length) {
    sliceBlocks.push(
      `Slices ${pending.map(i => i + 1).join(', ')} wait on slices that never passed or form a cycle.`,
    );
    break;
  }
  const results = overlap.length
    ? await wave.reduce(
        async (acc, i) => [...(await acc), await buildSlice(plan.slices[i], i)],
        [],
      )
    : await parallel(wave.map(i => () => buildSlice(plan.slices[i], i)));
  results.forEach((r, k) => (r ? sliceBlocks.push(r) : built.add(wave[k])));
  if (results.some(Boolean)) break;
  pending = pending.filter(i => !wave.includes(i));
}
const blockedSlices = sliceBlocks.filter(Boolean);
if (blockedSlices.length) return blocked(blockedSlices);

const lenses = small
  ? []
  : [
      ...new Set([
        'bug-hunter-reviewer',
        'conventions-reviewer',
        'dx-reviewer',
        'simplicity-reviewer',
        ...plan.reviewers,
        ...(plan.touchesSecurity ? ['security-reviewer'] : []),
      ]),
    ];

for (let round = 1; lenses.length && round <= 2; round++) {
  const files = [...changed];
  const confirmed = (
    await pipeline(
      lenses,
      lens =>
        agent(
          `Review the uncommitted working-tree changes for: ${request}\nFiles: ${files.join(', ')} (git diff -- <file>; read new files whole). Report findings in your lens only.`,
          {
            agentType: lens,
            schema: FINDINGS,
            label: `${lens} r${round}`,
            phase: 'Review',
          },
        ),
      (r, lens) =>
        parallel(
          (r ? r.findings : []).map(f => async () => {
            if (f.severity === 'minor') {
              followUps.push(fmt(f));
              return null;
            }
            const v = await skeptic(
              fmt(f),
              `skeptic ${f.file}:${f.line}`,
              'Verify',
            );
            return v && !v.refuted ? {...f, lens} : null;
          }),
        ),
    )
  )
    .flat()
    .filter(Boolean);
  log(
    `Review round ${round}: ${confirmed.length} confirmed blocker/major findings`,
  );
  if (!confirmed.length) break;
  if (!spendRound(`review fix r${round}`))
    return blocked([...confirmed.map(fmt), `round ceiling (${MAX_ROUNDS})`]);
  const fixed = await fix(confirmed.map(fmt), `fix r${round}`);
  if (!fixed) {
    followUps.push(...confirmed.map(fmt));
    continue;
  }
  absorb(fixed);
  findingsFixed += confirmed.length - fixed.unfixed.length;
  const security = confirmed.filter(f => f.lens === 'security-reviewer');
  if (security.length) {
    const open = await recheck(security);
    if (open.length) return blocked(open);
  }
  if (round === 2)
    log(
      'Review/fix cap (2 rounds) reached; round-2 fixes are not re-reviewed, QA, critic and the done loop cover them.',
    );
}

const runQA = label =>
  agent(
    `Verify the result for: ${request}\nChanged files: ${[...changed].join(', ')}\nDone criteria (verify each, set "done" to its index):\n${plan.done.map((d, n) => `${n}. ${d}`).join('\n')}\nAlso run xcodebuild build and test (-project Matcha.xcodeproj -scheme Matcha -destination 'platform=iOS Simulator,name=iPhone 17' -quiet) and swiftlint lint --strict --quiet on the changed files (done = -1). Check screens on the iOS Simulator on iPhone 17e and iPhone 17 Pro Max, light and dark, and at a large Dynamic Type size.\nA check that does not apply (no test covering a changed view, a screen or state no done criterion asks for) is not a failure: pass true, detail starting "n/a:". A done criterion you could not verify is pass false. Files already modified before this run are not part of this change.`,
    {agentType: 'qa', schema: QA, label},
  );
// A done criterion with no QA check counts as failing: unverified is not done.
const failuresOf = qa => {
  if (!qa) return ['QA agent returned no result'];
  const failing = qa.checks
    .filter(c => !c.pass)
    .map(c => `${c.check} (${c.mode}): ${c.detail}`);
  const unverified = plan.done
    .filter((_, n) => !qa.checks.some(c => c.done === n))
    .map(d => `done check not verified: ${d}`);
  return [...failing, ...unverified];
};

phase('QA');
let qa = await runQA('qa');
let qaStale = false;

phase('Critic');
const critique = await agent(
  `Assume this is broken. Find how it fails. One line per issue, worst first: severity, file:line, the concrete failure (inputs/steps -> wrong result). "No failure found" (an empty list) is allowed only after a real attempt.\nCheck the done criteria, every state (loading, empty, error, no permission, small iPhone, large Dynamic Type, dark mode), copy in Localizable.xcstrings, and any client-side workaround of a backend gap.\n\n${context}\nDone: ${plan.done.join('; ')}\nChanged files: ${[...changed].join(', ')}\nFailing QA checks: ${failuresOf(qa).join(' | ') || 'none'}`,
  {agentType: 'critic', schema: CRITIQUE, label: 'critic'},
);
if (!critique) log('Critic failed; the done loop still gates the result.');
const issues = critique ? critique.issues : [];
followUps.push(...issues.filter(c => c.severity !== 'blocker').map(fmtIssue));
const criticBlockers = (
  await parallel(
    issues
      .filter(c => c.severity === 'blocker')
      .map(c => async () => {
        const v = await skeptic(fmtIssue(c), `skeptic ${c.where}`, 'Critic');
        return v && !v.refuted ? fmtIssue(c) : null;
      }),
  )
).filter(Boolean);
log(`Critic: ${criticBlockers.length} confirmed blockers`);
if (criticBlockers.length) {
  if (!spendRound('critic fix'))
    return blocked([...criticBlockers, `round ceiling (${MAX_ROUNDS})`]);
  const fixed = await fix(criticBlockers, 'fix critic blockers');
  absorb(fixed);
  if (fixed) findingsFixed += criticBlockers.length - fixed.unfixed.length;
  else followUps.push(...criticBlockers);
  qaStale = true;
}

// Which checks fail, by done index (QA rewords check names and details every run).
const failKey = qa =>
  qa
    ? [
        ...new Set([
          ...qa.checks
            .filter(c => !c.pass)
            .map(c => (c.done >= 0 ? `d${c.done}` : 'static')),
          ...plan.done
            .map((_, n) => n)
            .filter(n => !qa.checks.some(c => c.done === n))
            .map(n => `d${n}`),
        ]),
      ]
        .sort()
        .join('|')
    : 'no-qa';

// Returns null once every done check passes, or the BLOCKED result.
// Same failures twice: the architect advises once; the same again is BLOCKED, not another round.
const reachDone = async () => {
  let lastKey = '';
  let advised = false;
  for (;;) {
    if (qaStale) {
      qa = await runQA(`qa r${rounds}`);
      qaStale = false;
    }
    const failing = failuresOf(qa);
    if (!failing.length) return null;
    log(`Done checks failing: ${failing.join(' | ')}`);
    const key = failKey(qa);
    let advice = null;
    if (key === lastKey) {
      if (advised)
        return blocked([...failing, 'no progress after architect advice']);
      advised = true;
      advice = await agent(
        `Advisor mode: these done checks failed twice in a row with no progress. Return a concrete fix plan for the next builder, or say plainly that a check cannot be met by editing code.\nFailing:\n${failing.join('\n')}\nChanged files: ${[...changed].join(', ')}`,
        {agentType: 'architect', label: 'advise done', phase: 'Done'},
      );
    }
    lastKey = key;
    if (!spendRound('done fix'))
      return blocked([...failing, `round ceiling (${MAX_ROUNDS})`]);
    absorb(
      await fix(
        advice ? [...failing, `Architect's fix plan: ${advice}`] : failing,
        `fix done r${rounds}`,
        'Done',
      ),
    );
    qaStale = true;
  }
};

phase('Done');
const stuck = await reachDone();
if (stuck) return stuck;

// One pass over the whole working change: same results, less code. The done loop proves it again.
if (!small) {
  phase('Consolidate');
  const review = await agent(
    `Consolidation pass over the whole uncommitted change for: ${request}\nFiles: ${[...changed].join(', ')} (git diff -- <file>; read new files whole). It works and every done check passes. Find what can go with the same results: duplicated code, helpers with one caller, options nobody uses, code the repo or an installed library already has, narration comments.`,
    {agentType: 'simplicity-reviewer', schema: FINDINGS, label: 'consolidate'},
  );
  const cuts = (
    await parallel(
      (review ? review.findings : []).map(f => async () => {
        const v = await skeptic(
          fmt(f),
          `skeptic ${f.file}:${f.line}`,
          'Consolidate',
        );
        return v && !v.refuted ? fmt(f) : null;
      }),
    )
  ).filter(Boolean);
  log(`Consolidate: ${cuts.length} confirmed cuts`);
  if (cuts.length) {
    absorb(
      await fix(
        [
          ...cuts,
          'Keep behaviour and every done check exactly as they are; strip narration comments in the changed files.',
        ],
        'consolidate',
        'Consolidate',
      ),
    );
    qaStale = true;
    const after = await reachDone();
    if (after) return after;
  }
}

return {
  status: 'done',
  plan,
  changedFiles: [...changed],
  findingsFixed,
  rounds,
  followUps: [...new Set(followUps)],
  backendGaps,
  qa,
};
