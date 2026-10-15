#!/usr/bin/env node

/**
 * PreToolUse guard for team rules that git hooks can't catch in time, for Claude Code
 * (.claude/settings.json) and Codex (.codex/hooks.json). Both send {tool_name, tool_input,
 * cwd}. Exit 2 blocks the tool call and shows stderr to the agent.
 *
 * - .env files are never read or printed (secrets)
 * - git commit/push never skips the git hooks (--no-verify, commit -n)
 * - no push to a branch whose PR is already merged
 */

import {execFileSync} from 'node:child_process';
import {readFileSync} from 'node:fs';
import path from 'node:path';

const ENV_FILE = /(^|\/)\.env(\.[\w.-]+)?$/;

const {
  tool_name: tool,
  tool_input: input = {},
  cwd = process.cwd(),
} = JSON.parse(readFileSync(0, 'utf8'));

function block(message) {
  process.stderr.write(`Blocked: ${message}\n`);
  process.exit(2);
}

const isSecret = file => ENV_FILE.test(file) && !file.endsWith('.example');

function mergedPr(dir) {
  try {
    return (
      execFileSync('gh', ['pr', 'view', '--json', 'state', '-q', '.state'], {
        cwd: dir,
        encoding: 'utf8',
        stdio: ['ignore', 'pipe', 'ignore'],
        timeout: 10_000,
      }).trim() === 'MERGED'
    );
  } catch {
    return false; // no PR, no gh, or offline: let the push through
  }
}

function checkCommand(command) {
  const parts = command.split(/&&|\|\||;|\|/);
  // ponytail: regex over the raw command; a commit message containing " -n" is a false positive.
  if (
    parts.some(
      part =>
        (/\bgit\b.*\b(commit|push)\b/.test(part) &&
          /\s--no-verify\b/.test(part)) ||
        (/\bgit\b.*\bcommit\b/.test(part) &&
          /\s-[a-zA-Z]*n[a-zA-Z]*\b/.test(part)),
    )
  )
    block('this skips the git hooks. Fix what the hook reports and commit normally.');

  if (
    parts.some(
      part =>
        /\b(cat|head|tail|less|more|bat|grep|rg|awk|sed|strings|xxd|base64|source)\b/.test(
          part,
        ) &&
        part.split(/\s+/).some(word => isSecret(word.replaceAll(/['"]/g, ''))),
    )
  )
    block(
      '.env files hold secrets; never print them. Ask the human for the value you need.',
    );

  if (parts.some(part => /\bgit\b.*\bpush\b/.test(part))) {
    // ponytail: checks the current branch's PR, in the dir the command cd's into first.
    const cd = command.match(/^\s*cd\s+(['"]?)([^'"&;]+?)\1\s*&&/);
    if (mergedPr(cd ? path.resolve(cwd, cd[2]) : cwd))
      block(
        "this branch's PR is already merged, so new commits would be stranded. Cut a fresh branch off origin/develop.",
      );
  }
}

if (tool === 'Bash') checkCommand(input.command ?? '');
else {
  const file = (input.file_path ?? input.path ?? '').replaceAll('\\', '/');
  if (isSecret(file))
    block(`${file} holds secrets; never read it. Ask the human for the value you need.`);
}
