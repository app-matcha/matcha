export const meta = {
  name: 'refactor-wave',
  description:
    'Refactor with behaviour identical to develop: scope and record a baseline, plan slices, stop for approval unless mechanical, build, drift review with a skeptic, revert drift, then QA against the baseline until it passes again',
  whenToUse:
    'Pass the request as a string, or {request, plan} to build a plan the human approved from an earlier "needs-approval" run. Follows .agents/skills/refactor. Returns status "needs-approval", "blocked" or "done". Leaves the working tree uncommitted; the main session commits and ships with pr-description.',
  phases: [
    {
      title: 'Baseline',
      detail: 'researcher scopes callers and reuse; qa records the baseline',
    },
    {
      title: 'Plan',
      detail:
        'architect: slices on disjoint files; stops for approval unless mechanical',
    },
    {title: 'Build', detail: 'builder per slice; one retry, then BLOCKED'},
    {
      title: 'Drift',
      detail: 'lenses plus behaviour drift vs develop, skeptic per blocker/major',
    },
    {
      title: 'Revert',
      detail: 'builder reverts drift and fixes blockers; improvements listed',
    },
    {
      title: 'QA',
      detail: 'rerun the baseline; fix regressions, 3 rounds max',
    },
  ],
};

const input = typeof args === 'string' ? {request: args} : args || {};
const request = input.request;
if (!request)
  throw new Error('refactor-wave needs a request: a string or {request, plan}');

const MAX_ROUNDS = 3;
const OPUS = 'claude-opus-5-5';

const GROUND_RULES = `Ground rules:
- Contract: behaviour identical to develop. Users must not notice any change.
- Touch only the files named in your brief. Edit with Read/Edit/Write, not scripts or codemods.
- No git add/commit/stash/reset/checkout; the main session commits.
- Never print secrets.
- No narration comments (code-comments). No new tests to prove the move; the baseline proves it.
- Run xcodebuild -project Matcha.xcodeproj -scheme Matcha -destination 'platform=iOS Simulator,name=iPhone 17' build -quiet and swiftlint lint --strict --quiet on the files you touched; list every check still failing in "failing".`;

const STRINGS = {type: 'array', items: {type: 'string'}};
const SEVERITY = {type: 'string', enum: ['blocker', 'major', 'minor']};
const SCOPE = {
  type: 'object',
  properties: {
    today: {
      type: 'string',
      description: 'what the target code does today, with file:line',
    },
    callers: {
      ...STRINGS,
      description: 'every caller of what will move, file:line',
    },
    reuse: {
      ...STRINGS,
      description:
        'existing views, view models, services or helpers that already do the job',
    },
    baseline: {
      ...STRINGS,
      description:
        'checks to record: MatchaTests suites covering touched code, and simulator screens/states (screen, data, empty/loading/error, small and large iPhone)',
    },
    mechanical: {
      type: 'boolean',
      description:
        'true only for a pure move or rename with no logic, API or structure decisions',
    },
  },
  required: ['today', 'callers', 'reuse', 'baseline', 'mechanical'],
};
const CHECKS = {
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
            description: 'exported names and signatures other slices rely on',
          },
          done: {type: 'string'},
          dependsOn: {
            type: 'array',
            items: {type: 'integer'},
            description: '1-based numbers of the slices this one builds on; empty when none',
          },
          hard: {type: 'boolean'},
        },
        required: ['name', 'files', 'contract', 'done', 'hard', 'dependsOn'],
      },
    },
    reviewers: {
      type: 'array',
      items: {
        type: 'string',
        enum: ['auth-flow-reviewer', 'security-reviewer'],
      },
    },
    structure: {
      type: 'string',
      description: 'the target structure, one sentence',
    },
  },
  required: ['slices', 'reviewers', 'structure'],
};
const BUILD = {
  type: 'object',
  properties: {
    changedFiles: STRINGS,
    ran: STRINGS,
    failing: STRINGS,
    improvements: {
      ...STRINGS,
      description:
        'drift kept because it is a clear improvement, one line each',
    },
  },
  required: ['changedFiles', 'ran', 'failing', 'improvements'],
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

const fmt = f => `${f.file}:${f.line} [${f.severity}] ${f.problem} -> ${f.fix}`;
const fmtCheck = c => `${c.check}: ${c.pass ? 'pass' : 'FAIL'} (${c.detail})`;
const changed = new Set();
const improvements = [];
const followUps = [];
const absorb = b => {
  if (!b) return;
  b.changedFiles.forEach(f => changed.add(f));
  improvements.push(...b.improvements);
};
const builder = (prompt, label, phaseName, hard = false) =>
  agent(`${GROUND_RULES}\n\nRefactor: ${request}\n\n${prompt}`, {
    agentType: 'builder',
    schema: BUILD,
    label,
    phase: phaseName,
    ...(hard ? {model: OPUS} : {}),
  });

phase('Baseline');
const scope = await agent(
  `Refactor request: ${request}\n\nScope it (refactor skill, step 0): what the target code does today, every caller of what will move (grep the export names, not just the file), what already does the job, and the baseline checks that prove behaviour today. Say whether it is a mechanical move.`,
  {agentType: 'researcher', schema: SCOPE, label: 'scope'},
);
if (!scope) throw new Error('scope failed');
const recordBaseline = (label, phaseName, checks = scope.baseline) =>
  agent(
    `Run these checks on the working tree and report pass/fail for each, using each line below verbatim as the check name. Unit tests with xcodebuild test -project Matcha.xcodeproj -scheme Matcha -destination 'platform=iOS Simulator,name=iPhone 17' -quiet (-only-testing:MatchaTests/<Suite> to narrow), plus the build and swiftlint lint --strict --quiet. Screens on the iOS Simulator on iPhone 17e and iPhone 17 Pro Max, light and dark, and at a large Dynamic Type size; describe what each shows.\n${checks.join('\n')}`,
    {agentType: 'qa', schema: CHECKS, label, phase: phaseName},
  );
const baseline = await recordBaseline('record baseline', 'Baseline');
if (!baseline) throw new Error('baseline recording failed');
const baselineText = baseline.checks.map(fmtCheck).join('\n');

phase('Plan');
const plan =
  input.plan ||
  (await agent(
    `Refactor: ${request}\n\nToday: ${scope.today}\nCallers: ${scope.callers.join(', ')}\nReuse: ${scope.reuse.join(', ') || 'none'}\n\nPlan slices on DISJOINT files (builders share one working tree), ordered so the tree compiles after each. Set dependsOn to the slices each one builds on; slices with no unmet dependencies build in parallel, the rest wait. Give each slice its contract and done check; mark hard slices. Name the conditional reviewers by touched paths. Target structure from AGENTS.md.`,
    {agentType: 'architect', schema: PLAN, label: 'architect'},
  ));
if (!plan) throw new Error('architect failed');
if (!input.plan && !scope.mechanical) {
  log('Not a mechanical move: returning the plan for the human to approve.');
  return {status: 'needs-approval', plan, scope, baseline: baseline.checks};
}

phase('Build');
const buildSlice = async (s, i) => {
  const brief = `Slice "${s.name}". Your files, and only these: ${s.files.join(', ')}\nContract: ${s.contract}\nDone: ${s.done}\nTarget structure: ${plan.structure}`;
  const first = await builder(
    brief,
    `build ${i + 1}: ${s.name}`,
    'Build',
    s.hard,
  );
  absorb(first);
  if (first && !first.failing.length) return null;
  const err = first ? first.failing.join('; ') : 'builder returned no result';
  const second = await builder(
    `${brief}\n\nThe previous attempt left these failing; fix them:\n${err}`,
    `build ${i + 1}: ${s.name} (retry)`,
    'Build',
    true,
  );
  absorb(second);
  if (second && !second.failing.length) return null;
  return `Slice "${s.name}" BLOCKED: ${second ? second.failing.join('; ') : err}`;
};
const owners = plan.slices.flatMap(s => s.files);
const overlap = owners.length !== new Set(owners).size;
if (overlap) log('Slices overlap on a file; building each wave sequentially.');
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
  const results = overlap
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
const blocked = reasons => {
  log(`Blocked: ${reasons.join(' | ')}`);
  return {
    status: 'blocked',
    reasons,
    plan,
    baseline: baseline.checks,
    changedFiles: [...changed],
    improvements,
    followUps,
  };
};
if (blockedSlices.length) return blocked(blockedSlices);

phase('Drift');
const lenses = [
  ...new Set([
    'bug-hunter-reviewer',
    'conventions-reviewer',
    'dx-reviewer',
    'simplicity-reviewer',
    ...plan.reviewers,
  ]),
];
const confirmed = (
  await pipeline(
    lenses,
    lens =>
      agent(
        `Review the uncommitted working-tree refactor: ${request}\nFiles: ${[...changed].join(', ')} (git diff -- <file>; read new files whole). Report findings in your lens only, plus one extra lens: behaviour drift against develop. Flag anything a user could notice: copy, order, focus, timing, animations, loading/empty/error states, data refresh behaviour, navigation paths and deep links, persisted state, analytics events, styling.`,
        {agentType: lens, schema: FINDINGS, label: lens, phase: 'Drift'},
      ),
    r =>
      parallel(
        (r ? r.findings : []).map(f => async () => {
          if (f.severity === 'minor') {
            followUps.push(fmt(f));
            return null;
          }
          const v = await agent(
            `Try to refute this finding on the uncommitted working-tree refactor. Default refuted=true when uncertain.\n${fmt(f)}`,
            {
              agentType: 'skeptic',
              schema: VERDICT,
              label: `skeptic ${f.file}:${f.line}`,
              phase: 'Drift',
            },
          );
          return v && !v.refuted ? f : null;
        }),
      ),
  )
)
  .flat()
  .filter(Boolean);
log(`Drift review: ${confirmed.length} confirmed blocker/major findings`);

if (confirmed.length) {
  phase('Revert');
  absorb(
    await builder(
      `Apply these confirmed findings. Revert drift that makes things worse. Drift that is a clear improvement (a fixed bug, better a11y, a missing state now correct) may stay: list each in "improvements". Blockers must be fixed. Your files: ${[...changed].join(', ')}, plus any they name.\n${confirmed.map(fmt).join('\n')}`,
      'revert drift',
      'Revert',
    ),
  );
}

phase('QA');
const regressions = after =>
  after
    ? baseline.checks
        .filter(b => b.pass)
        .filter(b => !after.checks.some(c => c.check === b.check && c.pass))
        .map(b => {
          const now = after.checks.find(c => c.check === b.check);
          return `${b.check}: passed before, now ${now ? now.detail : 'not run'}`;
        })
    : ['QA agent returned no result'];
const baselineNames = baseline.checks.map(c => c.check);
let qa = await recordBaseline('qa', 'QA', baselineNames);
for (let round = 1; regressions(qa).length; round++) {
  const failing = regressions(qa);
  if (round > MAX_ROUNDS)
    return blocked([...failing, `round ceiling (${MAX_ROUNDS})`]);
  log(`Regressions against the baseline: ${failing.join(' | ')}`);
  absorb(
    await builder(
      `These baseline checks passed before the refactor and fail now; fix them without changing behaviour. Your files: ${[...changed].join(', ')}\nBaseline:\n${baselineText}\n\nFailing:\n${failing.join('\n')}`,
      `fix r${round}`,
      'QA',
    ),
  );
  qa = await recordBaseline(`qa r${round}`, 'QA', baselineNames);
}

return {
  status: 'done',
  plan,
  baseline: baseline.checks,
  qa: qa.checks,
  changedFiles: [...changed],
  improvements: [...new Set(improvements)],
  followUps: [...new Set(followUps)],
};
