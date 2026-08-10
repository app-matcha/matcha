## Bugbot

Run the following script to get the diff and analyze its output. If a number was provided after the command (e.g., `/bugbot 5`), pass it as an argument:

`bun .cursor/scripts/branch-diff.ts [number]`

Then, analyze the output based on the BUG REPORTING CRITERIA provided by the script:

=== BUG REPORTING CRITERIA ===

A bug can only be reported if ALL of the following conditions are met:

- The change introduces potentially problematic behavior; AND
- There is code ALREADY PRESENT in the repository that directly interacts with the changed part; AND
- This existing code, when combined with the change, results in:
  - logical failure,
  - type error,
  - runtime error,
  - or verifiable incorrect behavior.

Before reporting any bug, you MUST:
- locate in the repository the actual usage points of the changed part;
- analyze these usage points in light of the change;
- confirm that the problem actually occurs at these points.

DO NOT report:
- unverified hypotheses;
- preventive comments;
- "verify", "check", "ensure", "might", "could";
- risks not confirmed by actual usage in existing code.

IMPORTANT:
- You must reason over the FINAL state of each file after applying all commits.
- Do NOT assume that issues seen in early commits still exist.
- If a change is later reverted or fixed, it must NOT be reported.
- Always send all the bugs found in the diff, not just the first one (try to find all the bugs)
- No problem if you do not find any bugs, just report that you did not find any bugs
- ALWAYS INCLUDE CODE SNIPPETS OF THE POTENTIAL ISSUE
- NEVER FIX THE BUG IN THE DIFF, ONLY REPORT IT

