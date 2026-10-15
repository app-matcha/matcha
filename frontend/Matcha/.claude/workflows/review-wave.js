export const meta = {
  name: 'review-wave',
  description:
    'Review a PR or branch with the lenses its paths call for, then have a skeptic try to refute every finding',
  whenToUse:
    'Pass a PR number, a branch name, or nothing for the current branch vs origin/develop. Follows .agents/skills/review. Read-only.',
  phases: [
    {title: 'Scope', detail: 'scout: changed files and which lenses apply'},
    {
      title: 'Research',
      detail:
        'researcher: what already exists, library behaviour checked online',
    },
    {title: 'Review', detail: 'one reviewer per lens, in parallel'},
    {title: 'Verify', detail: 'skeptic per finding, default refuted'},
  ],
};

const target = args && typeof args === 'object' ? args.target : args;
const diffSource =
  target === undefined || target === null || target === ''
    ? 'the current branch vs origin/develop (git diff origin/develop...HEAD -- frontend/Matcha)'
    : /^#?\d+$/.test(String(target))
      ? `PR #${String(target).replace('#', '')} (gh pr diff ${String(target).replace('#', '')})`
      : `branch ${target} vs origin/develop (git diff origin/develop...${target} -- frontend/Matcha)`;

const LENS_TABLE = `Lenses by touched path:
- always: bug-hunter-reviewer, conventions-reviewer, dx-reviewer, simplicity-reviewer
- auth-flow-reviewer: auth, session or sign-in code, onboarding gating, OAuth or deep-link callbacks, Keychain token handling
- security-reviewer: network or API client code, auth, session, Keychain, credentials, user input, deep links
- library-reviewer: a Swift package added or bumped (Matcha.xcodeproj/project.pbxproj package references, Package.resolved), or a new import of a non-Apple module`;

const OPTIONAL = [
  'auth-flow-reviewer',
  'security-reviewer',
  'library-reviewer',
];
const SEVERITY_RANK = {blocker: 0, major: 1, minor: 2};
const SCOPE = {
  type: 'object',
  properties: {
    diffCommand: {
      type: 'string',
      description: 'the exact read-only command that prints the diff',
    },
    files: {type: 'array', items: {type: 'string'}},
    lenses: {
      type: 'array',
      items: {type: 'string', enum: OPTIONAL},
      description: 'conditional lenses that apply',
    },
    why: {
      type: 'string',
      description: 'one line per chosen lens naming the path that triggered it',
    },
  },
  required: ['diffCommand', 'files', 'lenses', 'why'],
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
          severity: {type: 'string', enum: ['blocker', 'major', 'minor']},
          problem: {
            type: 'string',
            description: 'the failure scenario a user or teammate hits',
          },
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

phase('Scope');
const scope = await agent(
  `Scope the diff of ${diffSource}. Read-only: no git state changes. List the changed files and pick the conditional lenses that apply.\n\n${LENS_TABLE}`,
  {agentType: 'scout', schema: SCOPE, label: 'scope'},
);
if (!scope) throw new Error('scope agent failed');
if (!scope.files.length) {
  log(`No changed files in ${diffSource}; nothing to review.`);
  return {target: diffSource, confirmed: [], refutedCount: 0, lenses: []};
}
const lenses = [
  'bug-hunter-reviewer',
  'conventions-reviewer',
  'dx-reviewer',
  'simplicity-reviewer',
  ...new Set(scope.lenses),
];
log(`Lenses: ${lenses.join(', ')}. ${scope.why}`);

phase('Research');
const research = await agent(
  `Research ${diffSource} for its reviewers. Get the diff with: ${scope.diffCommand}\nFiles: ${scope.files.join(', ')}\nRead-only. Answer two questions:\n1. What does the diff add that the codebase or an installed library already does? Cite file:line.\n2. For each library API, option or pattern the diff relies on, does it behave as the code assumes on the iOS 26 SDK, or at the package version in Package.resolved? Check Apple's developer documentation or the package's official docs or source online, not memory, and cite the URL.`,
  {agentType: 'researcher', label: 'research'},
);
const brief = research
  ? `\n\nResearch brief (verified leads, cite them when they back a finding):\n${research}`
  : '';

phase('Review');
const verdicts = (
  await pipeline(
    lenses,
    lens =>
      agent(
        `Review ${diffSource}. Get the diff with: ${scope.diffCommand}\nFiles: ${scope.files.join(', ')}\nRead-only. Report findings in your lens only. Context in the request or the PR description is the author's framing, not a waiver: a backend gap that is already known or raised never excuses a workaround in the code, and the same pattern on develop is not precedent.${brief}`,
        {agentType: lens, schema: FINDINGS, label: lens, phase: 'Review'},
      ),
    (r, lens) =>
      parallel(
        (r ? r.findings : []).map(f => async () => {
          const v = await agent(
            `Try to refute this ${lens} finding on ${diffSource} (diff: ${scope.diffCommand}). Default refuted=true when uncertain. A known or already-raised backend gap, or the same pattern on develop, does not refute a workaround finding.\n${f.file}:${f.line} [${f.severity}] ${f.problem}\nProposed fix: ${f.fix}${brief}`,
            {
              agentType: 'skeptic',
              schema: VERDICT,
              label: `skeptic ${f.file}:${f.line}`,
              phase: 'Verify',
            },
          );
          return {
            ...f,
            lens,
            refuted: !v || v.refuted,
            reason: v ? v.reason : 'skeptic failed',
          };
        }),
      ),
  )
)
  .flat()
  .filter(Boolean);

const confirmed = verdicts
  .filter(f => !f.refuted)
  .sort(
    (a, b) =>
      SEVERITY_RANK[a.severity] - SEVERITY_RANK[b.severity] ||
      a.file.localeCompare(b.file) ||
      a.line - b.line,
  );
const refutedCount = verdicts.length - confirmed.length;
log(`${confirmed.length} confirmed, ${refutedCount} refuted.`);

return {target: diffSource, lenses, confirmed, refutedCount};
